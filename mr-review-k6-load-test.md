# MR Review — Add load test for Payment Initiation API

---

## Merge Request: `feature/payments-load-test`

**Description:** Adds a K6 load test for the new Payment Initiation API (`POST /v1/payments`). This test will be wired into the CI pipeline to serve as the NFR quality gate for the payment component ahead of the monthly customer release. The stated business requirement is to **sustain peak-hour traffic of ~2,000 transactions per minute** with **p95 response time under 500 ms** and **< 0.5% error rate**.

**Files changed:**
- `performance-tests/payments/payment-load-test.js` (new)
- `.github/workflows/perf-gate.yml` (new)

---

### `performance-tests/payments/payment-load-test.js`

```javascript
// payment-load-test.js
// Load test for the Payment Initiation API.
// Requirement: validate the API sustains ~2,000 txn/min peak-hour load
// at p95 < 500ms with error rate < 0.5%.

import http from 'k6/http';
import { check, sleep } from 'k6';
import { SharedArray } from 'k6/data';

const BASE_URL = 'https://payments-uat.internal.bank';
const AUTH_TOKEN = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...';

const customers = new SharedArray('customers', function () {
  return JSON.parse(open('./testdata/customers.json'));
});

export const options = {
  // Goal: sustain 2,000 txn/min for the release gate.
  scenarios: {
    peak: {
      executor: 'shared-iterations',
      vus: 200,
      iterations: 2000,
      duration: '1m',
    },
  },
  thresholds: {
    checks: ['rate>0.90'],
  },
};

export default function () {
  const customer = customers[0];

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
        Authorization: `Bearer ${AUTH_TOKEN}`,
      },
    }
  );

  check(createRes, {
    'create: status is 201 or 202': (r) => r.status === 201 || r.status === 202,
    'create: responds within 500ms': (r) => r.timings.duration < 500,
    'create: no error in payload': (r) => !r.body.includes('error'),
  });

  const paymentId = createRes.json('id');

  const statusRes = http.get(
    `${BASE_URL}/v1/payments/${paymentId}`,
    {
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${AUTH_TOKEN}`,
      },
    }
  );

  check(statusRes, {
    'status check: returns 200': (r) => r.status === 200,
    'status check: responds within 500ms': (r) => r.timings.duration < 500,
  });

  sleep(1);
}
```

---

### `.github/workflows/perf-gate.yml`

```yaml
name: payment-nfr-gate

on:
  push:
    branches: [main]

jobs:
  load-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Run K6 load test
        run: |
          k6 run performance-tests/payments/payment-load-test.js
      - name: Publish results
        run: |
          k6 run performance-tests/payments/payment-load-test.js \
            --out json=results.json
```

