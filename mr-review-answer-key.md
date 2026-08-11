# MR Review — Answer Key & Fixed Script

**Interviewer-only.** Companion to `mr-review-k6-load-test.md`. Do not show to the candidate.

---

## 1. Flaw Catalog

| # | Severity | Flaw | Location | Why it matters |
|---|----------|------|----------|----------------|
| 1 | Medium | Latency asserted with `check()` instead of thresholds | L70–74, L88–91 | p95 can't be computed from per-request checks; one slow outlier fails a check → noisy, meaningless signal. |
| 2 | High | Wrong executor for the load model — `shared-iterations` | L36–43 | Fires 2,000 iterations *total* then stops. Measures a burst, not sustained 2,000 txn/min. Needs `constant-arrival-rate` to hold the arrival rate. |
| 3 | High | No correlation — hard-coded `AUTH_TOKEN` | L28, L65 | Auth, token expiry, per-user rate limiting never exercised. Token must come from a login/consent response. |
| 4 | High | Test data not unique — `customers[0]` for all VUs | L50, L53 | All load hammers one customer → DB lock/contention masked. |
| 5 | High | No `discardResponseBodies` | L59–68, L78–86 | Response bodies kept on every request → memory blow-up at scale. |
| 6 | High | No soak/endurance leg | L34–47 | 1-minute run misses memory leaks, connection-pool growth, pod drift. |
| 7 | Medium | No `gracefulStop`, no results ingestion, no distribution thinking | L34–47 + workflow | In-flight requests dropped; no Prometheus/export output; single-instance limits ignored. |
| 8 | Medium | Hard-coded `BASE_URL` | L27 | Same script can't run against dev/UAT/pre-prod — defeats the purpose of a pipeline gate. |
| 9 | **Critical** | Gate is decorative — thresholds on `checks`, no real SLA metrics, build never fails | L44–46 + workflow | **The quality gate does not gate.** Build exits 0 even when latency/error SLAs are breached. |
| B1 | Medium | Load test runs twice in CI | workflow L113–119 | "Publish results" re-runs the test instead of adding `--out` → doubles time and load on UAT. |
| B2 | Medium | No k6 install, no `--env` wiring | workflow | Job can't run as written; environment not parameterized. |

---

## 2. Fixed Script

```javascript
// payment-load-test.js
// Load test for the Payment Initiation API.
// Requirement: sustain ~2,000 txn/min at p95 < 500ms with error rate < 0.5%.

import http from 'k6/http';
import { check, sleep } from 'k6';
import { SharedArray } from 'k6/data';

const BASE_URL = __ENV.BASE_URL; // FIX 8: env-parameterized, runnable in any environment

const CUSTOMERS = new SharedArray('customers', function () {
  return JSON.parse(open('./testdata/customers.json'));
});

export const options = {
  scenarios: {
    peak: {
      // FIX 2: arrival-rate executor holds a sustained rate (~2,000/min) instead
      // of a fixed burst. FIX 7: gracefulStop drains in-flight requests.
      executor: 'constant-arrival-rate',
      rate: 34, // ~34 req/s ≈ 2,000 txn/min
      duration: '1m',
      preAllocatedVUs: 200,
      maxVUs: 500,
    },
    soak: {
      // FIX 6: endurance leg catches leaks/pool growth/pod drift.
      executor: 'constant-arrival-rate',
      rate: 34,
      duration: '2h',
      preAllocatedVUs: 200,
      maxVUs: 500,
      startTime: '1m',
    },
  },
  thresholds: {
    // FIX 1 + FIX 9: real SLA metrics; on breach k6 exits non-zero, so the
    // gate actually blocks the build.
    http_req_duration: ['p(95)<500', 'p(99)<1000'],
    http_req_failed: ['rate<0.005'],
  },
  gracefulStop: '30s',
};

export default function () {
  // FIX 3: correlate — token comes from the auth response, not a constant.
  const authRes = http.post(
    `${BASE_URL}/v1/auth`,
    JSON.stringify({ apiKey: __ENV.API_KEY }),
    {
      headers: { 'Content-Type': 'application/json' },
      discardResponseBodies: true,
      tags: { name: 'auth' },
    }
  );
  const token = authRes.json('token');

  // FIX 4: unique, stable per-VU test data instead of customers[0].
  const customer = CUSTOMERS[__VU % CUSTOMERS.length];

  const createPayload = JSON.stringify({
    customerId: customer.id,
    amount: Math.floor(Math.random() * 10000) + 100,
    currency: 'GBP',
    method: 'FASTER_PAYMENTS',
  });

  const createRes = http.post(
    `${BASE_URL}/v1/payments`,
    createPayload,
    {
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${token}`,
      },
      tags: { name: 'create_payment' },
    }
  );

  check(createRes, {
    'create: status is 201 or 202': (r) => r.status === 201 || r.status === 202,
    'create: payment id returned': (r) => r.json('id') !== undefined,
  });

  const paymentId = createRes.json('id');

  // FIX 5: body not needed — discard it.
  const statusRes = http.get(
    `${BASE_URL}/v1/payments/${paymentId}`,
    {
      headers: { Authorization: `Bearer ${token}` },
      discardResponseBodies: true,
      tags: { name: 'get_payment_status' },
    }
  );

  check(statusRes, {
    'status check: returns 200': (r) => r.status === 200,
  });

  sleep(1);
}
```

---

## 3. Fixed Workflow

```yaml
name: payment-nfr-gate

on:
  pull_request:
  push:
    branches: [main]

jobs:
  load-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Install k6
        run: |
          curl -sL https://github.com/grafana/k6/releases/download/v0.49.0/k6-v0.49.0-linux-amd64.tar.gz | tar xz
          sudo mv k6-*/k6 /usr/local/bin/
      - name: Run K6 load test (gate)
        run: |
          # FIX B1: single run; FIX B2: env + secrets parameterized.
          # Threshold breach => exit code 99 => job fails => deploy blocked.
          k6 run performance-tests/payments/payment-load-test.js \
            --env BASE_URL=${{ vars.UAT_BASE_URL }} \
            --env API_KEY=${{ secrets.API_KEY }} \
            --out json=results.json
      - name: Upload results
        uses: actions/upload-artifact@v4
        with:
          name: k6-results
          path: results.json
```

---

## 4. Scoring Notes

- **Critical catch (#9):** the only must-find. If the candidate finds the gate is decorative (build can't fail), that's a strong principal signal regardless of what else is missed.
- **High catches (#2, #3, #4, #5, #6):** distinguish real practitioners — these come from having *run* load tests, not theory.
- **Bonus credit:** flags B1/B2 (double run, no install/env wiring) — attention to the pipeline, not just the script.
- **Prioritization signal:** principal candidate leads with risk (gate-doesn't-gate, memory blow-up) before style issues (hard-coding, missing tags).
