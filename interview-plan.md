# Interview Plan — Senior / Principal NFR Testing Lead

**Domain:** Transaction Services, Commercial & Institutional Banking
**Format:** Single technical interview, 60–75 min (behavioral is separate)
**Bar:** Principal-level — programme management, stakeholder engagement, owns engineering quality, future-ready in an Agentic AI world

---

## 1. Role Context & What the Candidate Must Deliver

- Drive **adoption of non-functional testing practices** across the whole domain (not just run tests).
- Enable **daily deployments** and **monthly customer releases**.
- Support the move to **independent component deployment** with all **quality criteria baked into the pipeline** and **release automation**.
- **Left-shift** NFR work: accelerate delivery without compromising quality.
- Champion **feature toggles** as a core continuous-delivery mechanism.
- Strong, hands-on command of **modern performance tooling (K6)** and core concepts.
- **Future-ready:** hands-on with **Agentic AI tools** and clear thinking on how agents reshape the NFR discipline.

### Non-negotiable technical surface (the candidate's stack)
Multiple channels · API layer · Messaging (Kafka) · Databases (Postgres, Oracle) · Object store · Container orchestration (K8s) · SPA front-end.

---

## 2. Format & Time Budget

| # | Segment | Time | Signal tested |
|---|---------|------|---------------|
| 1 | Intro / context setting | 5 min | Candidate self-framing, ownership language |
| 2 | **S1 — Adoption & NFR governance strategy** | 18 min | Strategy, shift-left, toggles, quality gates, leadership |
| 3 | **S2 — Progressive toggle rollout (incl. SPA/API probe)** | 10 min | Toggle mastery, workload patterns, SPA load-model thinking |
| 4 | **S3 — Incident / ownership under failure** | 8 min | Async/Kafka depth, resilience, capacity, leadership |
| 5 | **S4 — Leadership & programme (adoption under resistance)** | 8 min | Stakeholder management, org change, defending gates |
| 6 | **Hands-on — MR review + mini-design** | 20 min | Real K6 depth, code review, quality governance |
| 7 | Close / candidate questions | 4 min | Culture fit, curiosity |

**Total: ~73 min** (S4 can flex ±3 min against S1/S3 depending on candidate strength)

---

## 3. Probing Areas (the "map")

Six threads. Toggle + CD is the centerpiece narrative; K6 and shift-left are deep-dive; banking stack is the *backdrop* (probed inside scenarios, never as standalone breadth questions); leadership and Agentic AI are assessed structurally.

### Thread A — Feature Toggles & Continuous Delivery (25% weight)
Probe both halves: **toggle mechanics** (release vs. business toggles, flag decay, kill-switch semantics) and **toggle-as-test-strategy** (NFR gate per rollout stage, canarying, monitoring toggled features). Plus **deployment strategies** — blue/green, rolling, canary — and the honesty to call them what they are: **near-zero**, not zero, downtime. NFR testing must *validate the deployment itself* (connection draining, graceful shutdown, readiness/liveness, in-flight request completion, DB schema compatibility across versions, cache warm-up on new pods, connection pool surge during cutover).

### Thread B — K6 & Performance Engineering Depth (20% weight)
Executors, load models, thresholds vs. checks, test data, correlation, distributed execution, results ingestion (Prometheus/InfluxDB), CI integration. Real depth, not vocabulary.

### Thread C — Workload Patterns: Sync / Async / Batch (15% weight)
For each pattern the candidate must name the failure modes and the strategy:
- **Sync (API):** retries + jitter/backoff, idempotency keys, circuit breakers, timeout budgets → test = latency SLOs + fault injection.
- **Async (Kafka):** poison messages / DLQ, offset management, consumer lag, backpressure (concurrency, `max.poll.records`, batching), replay & recovery, at-least-once vs. exactly-once → test = produce→consume latency, lag build-up/consumer-outage scenarios, data-loss/duplication checks.
- **Batch:** completion windows, chunking/partitioning, restart/resume, idempotent reruns → test = volume scaling + window verification.

### Thread D — Shift-Left NFR & Quality Gates / Release Automation (15% weight)
Quality criteria as **data** in the pipeline, gates per environment, cheapest-verification-that-bounds-risk, feedback loops into the dev team.

### Thread E — Principal Leadership (15% weight)
Programme management, stakeholder translation (business/risk/security/architecture/ops), driving adoption, engineering quality ownership, MR review culture, coaching. **Scenario guidance in S4.**

### Thread F — Agentic AI (10% weight)
Hands-on real workflows + trust/distrust judgment + future-readiness (agents as pipeline contributors, human owns intent & governance).

---

## 4. Scenario Question Banks

### S1 — Adoption & NFR Governance Strategy (~20 min) — centerpiece

**Prompt:**
> "You own NFR for Transaction Services. We're moving from big-bang monthly releases to independent component deploys, multiple times a day, each gated by quality criteria baked into the pipeline. Design the NFR governance and automation model for me."

**Probe ladder:**
1. How do you define "quality criteria baked in"? What is *measured* vs. *gated*?
2. Where does the NFR check live in the pipeline (per-PR, per-deploy, per-release-night)? How fast must each gate run to not kill daily deploys?
3. Which NFRs are verified per-deploy vs. per-monthly-release vs. only in prod (via canary/monitoring)? Justify the split.
4. How do feature toggles change what you test before vs. after release?
5. **Deployment-strategy probe:** "We claim zero-downtime deploys with blue/green, rolling, and canary. What does NFR testing actually need to verify *during* the deployment itself — and why is it near-zero, not zero?"
   - **Expected principal signal:** Names the near-zero reality — in-flight requests, connection draining, graceful shutdown, readiness/liveness probes, warm-up of new pods (caches, DB pools), and version-compat (blue/green schema coexistence, rolling mixed-version behavior). Specifies the NFRs to validate per strategy: blue/green = DB compatibility + dual-write/backout; rolling = readiness gating + partial-capacity behavior under load; canary = error-rate/p95 divergence between versions. Adds a load test that runs *through* a deployment (requested traffic while pods roll) and a post-deploy soak to catch warm-up regressions. Flags that the deployment is itself a performance event that must be load-tested, not assumed.
6. How do you drive **adoption** across teams — standards, shared frameworks, incentives, metrics? Who do you go to first when a team resists?
7. How do you report NFR status to programme stakeholders? One metric dashboard or narrative?

**Expected observations:**
- **Senior:** Correct answer — "automate perf tests in CI, gate on thresholds, share a framework." Answers the question asked.
- **Principal:** Reframes against delivery reality — *challenges* the request (e.g., "why gate this deploy on full-scale load when the change sits behind a 5% toggle?"), quantifies risk, picks the cheapest verification that bounds risk, and designs for the **org** (standards, adoption mechanics, stakeholder reporting). Names the gate feedback loop to the dev team. Treats the **deployment strategy itself as an NFR to validate** (see probe 5) — not as a given the platform "just handles."
- **Bonus (principal+):** Connects gates to business outcomes (SLAs, regulatory expectations, customer harm) and to the monthly customer-release cadence.

---

### S2 — Progressive Toggle Rollout (~12 min) — includes SPA/API probe

**Prompt:**
> "A new channel feature sits behind a feature toggle. Walk me through the non-functional criteria for the 1% → 50% → 100% rollout gates, and what breaks at each stage."

**Probe ladder:**
1. What differs between the 1% gate and the 50% gate, functionally and non-functionally?
2. Which NFRs do you watch at 1% (canary) that you don't at 100%?
3. What does a *kill-switch* need to be true to be effective (flag architecture, async drain, data backout)?
4. What are the data-consistency risks of a partial rollout in a bank (idempotency, dual data paths, reconciliation)?
5. **SPA/API probe:** "We use a SPA — rendering happens in the browser. How do you performance-test that?"
   - **Expected principal signal:** Splits testing into **API-layer load** (bulk, fast, scalable, thousands of VUs) vs. a **thin browser tier** (Playwright/K6-browser smoke) vs. **production RUM/synthetics**. Load model = action→API call graph with weights from real usage; load factors derived from business volume (peak-hour users × actions), not guesses. Still keeps a thin browser leg because API tests miss client-side NFRs (bundle size, TTI, memory leaks in long banking sessions). Maintains the mapping via contract tests or trace-correlation (APM trace-IDs).
   - **Lose points:** "browser tests only" (slow/flaky/unscalable) or "API only, browser is irrelevant" (misses SPA's real perf surface).
6. What happens to the rollout if an NFR gate fails at 50%? Who decides, what's the rollback, and what's the follow-up so it can't recur?
7. **Strategy-cross probe:** "How do you choose canary vs. blue/green vs. rolling for a given component — and how does that choice change what the NFR gate must verify?" (Expect: canary = version-diff divergence signals + gradual ramp; blue/green = DB schema coexistence + instant backout, but double-capacity cost; rolling = readiness-gated, partial-capacity behavior under live load. The toggle and the strategy must compose — e.g., canary with a toggle = lowest risk.)

**Expected observations:**
- **Senior:** Sound stage-wise plan, knows threshold values to watch.
- **Principal:** Names the *workload pattern per stage* (sync reads scale differently from async ingestion at 50%), specifies the observable telemetry per gate (consumer lag, p95, error rate, DB connection pool), and treats the toggle as a **data-path switch** with integrity checks — not just a traffic knob.

---

### S3 — Incident / Ownership Under Failure (~10 min)

**Prompt:**
> "A toggled feature caused Kafka consumer lag and Oracle degradation in prod last night. You've been called. Walk me through your diagnosis, and tell me what you'd change in the pipeline so it can't recur."

**Probe ladder:**
1. Order of investigation — where do you look first, and what telemetry do you demand exists?
2. What's the *recovery* (not just the fix)? Replay/offset reset, poison-message handling, data re-processing, backout?
3. "You've stopped the lag — how do you stop the Kafka cluster *itself* from being the bottleneck, and how do you size it?" (capacity + resilience)
4. What test should have caught this earlier, and why didn't the gate catch it? (self-criticism signal)
5. Whom do you bring in, and what do you say to the business? (stakeholder/leadership signal)

**Expected observations:**
- **Senior:** Good triage steps, mentions lag graphs, proposes a regression test.
- **Principal:** Puts async failure modes front and center (poison messages, backpressure, offset management, exactly-once vs. at-least-once), covers **capacity planning** (right-sizing consumers, autoscaling, headroom) and **resilience/chaos** (broker failover, DB switchover, circuit-breaker behavior), and — critically — treats the *gate gap* as a governance failure ("why didn't our quality criteria cover async degradation?"). Escalates with business-impact framing, not test jargon.

---

### S4 — Leadership & Programme: Adoption Under Resistance (~8 min)

**Prompt:**
> "NFR adoption is a programme, not a project. You're rolling out an NFR quality gate across five squads with different maturity. The flagship Transaction Services squad is fully on board. Two squads are skeptical. Two are actively hostile — they say the gate is slowing their delivery. What's your plan to land the programme, and how do you win the two hostile squads?"

**Probe ladder:**
1. Who are the stakeholders, and what does *each* of them need from you (business, risk, security, architecture, ops, delivery leads, the squads themselves)?
2. How do you sequence the rollout across the five squads — and why start where you start?
3. The hostile squads: coercion (mandate), persuasion (data), or enablement (make it easy)? What does your actual first move look like?
4. A squad bypasses the gate to hit their date. What happens? Who enforces it, and where does the enforcement actually live?
5. The business wants a customer release pulled forward by two weeks and the gate can't pass yet. What do you say and to whom?
6. What is your single adoption metric that tells you the programme is working — and what's the sign it's failing?

**Expected observations:**
- **Senior:** A competent process answer — communication, training, stakeholder matrix, a rollout plan. Sound but generic; treats it as a delivery exercise.
- **Principal:** Reframes it as **organizational change**, not delivery — pilots on the flagship squad to generate *evidence*, then makes compliance the **path of least resistance** (shared tooling, templates, support, the gate as a template the squads consume, not a hurdle). Uses data and peer champions (tech leads who become advocates), not authority — but *has* a credible escalation path and understands that **governance is enforced in the pipeline** (mandatory, non-bypassable gates) so it doesn't depend on anyone's goodwill. Defends gates in the pull-forward scenario with **business-risk language** (what a failed NFR costs in customers/regulatory, not "the test says no"). Names a leading metric (e.g., % of changes passing gates without intervention, time-to-NFR-signoff shrinking) and a failure signal (teams gaming thresholds to pass).
- **Bonus (principal+):** Treats hostile squads as a **design problem** — the friction that makes them hostile is a product defect in the framework (slow feedback, false failures, noise), and fixing the framework fixes the resistance.

---

## 5. Workload-Patterns Probe (woven through S1–S3)

Force the candidate to **declare the workload type first**, then tailor the strategy. Quick probes to sprinkle:
- "What's the NFR test pattern for a sync API vs. a Kafka consumer vs. a nightly batch job?" — expect: distinct latency/throughput/concurrency models and distinct failure modes.
- "How do you test retries/backoff and poison-message behavior deliberately?" — expect: fault injection, DLQ verification, replay idempotency.
- "How do you measure and enforce consumer lag in a quality gate?" — expect: lag profiles under load, consumer-outage scenarios, produce→consume latency SLOs.
- "A batch job must finish in a 2-hour window. How do you verify that at scale, and what breaks?" — expect: volume scaling, chunking, restart/resume, idempotent reruns.

**Principal signal:** names the failure mode *and* ties it to a testable strategy + a pipeline gate — never a generic "we test messaging."

---

## 6. Hands-On Segment: MR Review + Mini-Design (20–25 min)

### Part A — MR Review (10–12 min)

Present this realistic K6 change as an MR from a developer adding a load test for a new payment-initiation API (`POST /v1/payments`) to run in CI. Ask the candidate to review it as the NFR lead.

**Intentional flaws to embed:**
1. Latency assertions done with `check()` instead of `thresholds()` (and no `http_req_failed`/`p95` thresholds at all).
2. Wrong executor for the load model — `shared-iterations` with a fixed iteration count where the requirement is a **sustained arrival rate**; or `ramping-vus` used where a **ramping-arrival-rate** (RampArrivingVUs) model is needed.
3. No correlation — hard-coded session/token instead of extracting from the login response; no per-VU unique test data (same customer used by all VUs → DB contention is masked).
4. Unbounded/garbage test data — no `SharedArray`, data reused across iterations.
5. `discardResponseBodies` not set on `POST`/`GET` calls → memory blow-up under thousands of VUs; response captured on every request.
6. No `stages` for a soak leg — the CI job runs a 1-minute spike and calls it done; no soak/endurance verification for a banking API.
7. No graceful shutdown/`gracefulStop` thinking; no consideration of result ingestion (Prometheus) or distributed-execution limits of running in CI.
8. Test environment references hard-coded (no `-e` env vars) — the same script can't run against lower vs. pre-prod.
9. No `abortOnFail`/gate wiring — thresholds print warnings but don't fail the build, so the "quality gate" is decorative.

**Scoring the review:**
- **Senior:** catches 4–6, fixes them correctly, explains why.
- **Principal:** catches 7–9, *prioritizes* by risk (memory blow-up and decorative gates over style), asks about the environment/CI context before judging, and states the **gate semantics** (what happens to the deploy when a threshold fails).
- **Bonus:** treats it as they'd review any code — naming the MR for what it protects (the release) — and flags the *gate should be owned by the NFR standard, not the dev's goodwill*.

### Part B — Mini-Design (10–12 min)

**Prompt:**
> "A new component publishes to Kafka, reads from Postgres, and is consumed by a downstream channel; it deploys to K8s with autoscaling. Design the NFR quality gate for its first production release."

**Expected principal signals:**
- Names the **workload pattern** per path (sync API in → async out → batch-ish consumption).
- Specifies the **load model** (arrival rate, think-time, data) and **thresholds** (p95/p99, error rate, lag, backpressure).
- Specifies **async testing** (produce→consume latency, lag under consumer outage, poison/DLQ, replay) and **capacity** (right-sizing consumers, autoscaling KPIs, headroom) and **resilience** (Kafka broker failover, Postgres failover) touches.
- Picks the **deployment strategy** (canary/blue-green/rolling) for this component and states the NFRs that validate the deployment *itself* — mixed-version behavior, readiness-gated cutover, DB schema coexistence, in-flight request drain, and a load test run *through* the deployment (bonus: near-zero, not zero, downtime framing).
- Designs the **gate wiring** in the pipeline (which checks in CI vs. pre-prod vs. prod canary) — and the **toggle** that governs the cutover.
- Distinguishes what's verified pre-release vs. post-release in prod.

---

## 7. Agentic AI Probe (sprinkle + one focused question)

**Focus question (in S1 or the close):**
> "Walk me through a real NFR workflow where you used agentic AI tools. Where did you trust the output, where did you distrust it, and how do agents change how the NFR discipline runs in 12–24 months?"

**Expected observations:**
- **2–3:** "I use Copilot to write tests faster." Generic.
- **Senior:** A concrete workflow — AI generates K6 scripts / load models / chaos scenarios, human verifies; uses AI for result triage and anomaly detection; has guardrails (AI-generated thresholds can't ship unreviewed).
- **Principal:** Articulates the **org-model shift** — agents as first-class pipeline contributors (autonomous script generation, result triage, self-healing tests) with the human owning *intent* and *quality governance*; names the risk boundary (anything touching business SLAs stays human-gated) and how the tester's role becomes intent-definition + governance + data/model trust.
- **Bonus:** Reviews AI-generated changes (e.g., an AI-written K6 script in an MR) with the same rigor as human ones — links to the MR-review segment.

---

## 8. Scoring Sheet

### 8.1 Anchored scale (applies to every dimension)

| Score | Meaning |
|-------|---------|
| **5** | Exceptional — could credibly run NFR for the whole bank; programme-level, future-ready, org designer. |
| **4** | Principal — programme thinking, stakeholder management, owns engineering quality, hands-on depth, future-ready. |
| **3** | Strong senior — technically solid, delivers the day job, correct tooling and strategies, but no strategic/leadership reach. |
| **2** | Junior-to-mid — works only with heavy direction; shallow depth, generic answers. |
| **1** | Fundamentally unsuitable — gaps in core NFR/testing knowledge. |

### 8.2 Weighted dimensions

| Dimension | Weight | Score (1–5) | Weighted |
|-----------|--------|-------------|----------|
| Feature Toggles & Continuous Delivery | 25% | | |
| K6 & Performance Engineering Depth | 20% | | |
| Workload Patterns (sync / async / batch) | 15% | | |
| Shift-Left NFR & Quality Gates / Release Automation | 15% | | |
| Principal Leadership (programme, stakeholders, engineering quality) | 15% | | |
| Agentic AI (hands-on + future-readiness) | 10% | | |
| **Overall** | 100% | | |

### 8.3 Select rule

**HIRE** when:
- Weighted overall ≥ **3.5**, **AND**
- No single dimension scores **< 3**.

**Rationale:** A 3.5 weighted average means "stronger than a solid senior" — correct for a principal role. The <3 floor prevents a candidate brilliant on toggles but weak on async/Kafka patterns (a liability for this stack) from averaging through.

### 8.4 Notes / evidence capture
- Record **one concrete evidence quote per dimension** during the interview — verbatim where possible. Scores without evidence are not scores.
- Flag any dimension where the candidate had to be *coached* toward the right answer (reduce by 1 vs. unprompted).
