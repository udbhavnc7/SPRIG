# Sprig

**A place to grow ideas.**  
Product specification and Codex build guide · v1.0 · 24 December 2026  
Android and iOS · Desktop browsers on Windows and macOS · Option G

> Pause a lesson at a claim. Change one assumption. See what moved. Give someone else enough evidence to run it again.

[Start here](#1-start-here) · [Experience](#2-the-first-five-minutes) · [Design](#3-design-system) · [Screens](#4-screen-contracts) · [Experiments](#5-experiment-protocol) · [Architecture](#6-technology-and-architecture) · [Data](#7-records-and-api) · [Trust](#8-execution-privacy-and-permissions) · [Testing](#9-definition-of-done) · [Build sequence](#10-codex-build-sequence) · [Release](#11-release-and-operation)

## 1. Start here

Sprig is an interactive learning studio for engineering students. Its first audience is a student who can follow a lecture but struggles to reproduce the result, explain why it changed or carry the experiment into a project. An instructor authors a checkpoint. A student tests a claim. A second learner can independently rerun the resulting work.

**Design decision.** Keep the interface spare, precise and inviting. The pleasure comes from controlling a system and understanding its response. A student should be able to drag a prediction deadline, inspect a single data row, change a model input and watch the explanation update. Avoid mascots, coins, cartoon scenery, streak pressure, terminal decoration and market-style dashboards.

**First build.** Implement milestone M1 in section 10 first. The final section contains a prompt to start Codex. Treat this document as a specification, not a claim that any feature has shipped.

| Scope | Commitment |
|---|---|
| First complete engineering demonstration | One bike-demand lesson, one private branch, real model execution, an accessible comparison and a fresh rerun by a second account |
| First store release | Three curated lessons, guest exploration, private drafts, cross-device resume, instructor publishing through reviewed lesson files, invited review and revocable evidence links |
| Later | Visual authoring, public discovery, multiplayer workspaces, advanced code execution, optional AI, multilingual alignment and reusable 3D simulations |
| Success measure | Percentage of learners who make a defensible change, explain it and obtain an independent matching rerun within seven days |

### Product rules

1. Let a guest try an interaction before asking them to register or grant permissions.
2. Preserve the instructor's original. Every fork records its parent and its exact starting point.
3. Show the source, units and assumptions behind a result. Distinguish a preview, a local calculation, a hosted run and an independent match.
4. Reward reasoning. A worse metric can be the correct outcome.
5. Preserve edits through interruptions. Require confirmation before spending compute, sharing work or publishing.
6. Keep access to the underlying method one action away. Offer keyboard, tap and screen-reader equivalents for gestures.

## 2. The first five minutes

### The opening scene

The first screen reads **“Can you predict the next hour?”** A fine-line drawing shows a bicycle dock, a time ruler and a few moving riders. A small caption says **“Forecast due at 09:00 · Rentals from 09:00 to 10:00.”** The first action is **Try the forecast**. Returning students see **Resume** with their exact last checkpoint.

| Moment | What the student does | How Sprig responds |
|---|---|---|
| Observe | Open the lecture at 12:34 | Show the instructor's result with a visible Preview label. Link the caption to the selected model inputs. |
| Rewind | Slide the data clock from 10:00 back to 09:00 | Final rider counts become hatched and read “Available at 10:00”. Calendar fields remain solid. Keep the model selection intact. |
| Investigate | Tap either rider count | Open one dated example and show how casual + registered equals total rentals. Explain why a historical total is unavailable at prediction time. |
| Predict | Choose whether error will rise, fall or stay similar, optionally adding a reason | Save the prediction before revealing the variation. Offer Skip. Never grade an honest prediction as a failure. |
| Fork | Tap “Remove both late inputs” | Create a private branch. Show two removed fields, unchanged split and unchanged model. Offer Undo. |
| Run | Confirm “Run variation” | Pin the configuration, disclose quota use and show queued, running or failed status. A local fixture is labelled as such. |
| Compare | Scrub the same hour across both results | Lock both views to the same observation. Show actual, predictions and absolute errors. Summarise the measured difference in one sentence. |
| Explain | Complete “I would deploy this version because…” | Save the explanation and limitations. Offer a private review invitation. |
| Reproduce | A classmate accepts and runs the pinned version | Check access, start a clean job and compare declared outputs. Record a match, mismatch or blocker with its reason. |

**Two clocks, two meanings.** Lesson time 12:34 seeks the video. Observation time 09:00 reveals what the forecaster could know. Never bind these to the same slider. Moving the observation clock changes the illustration only. Changing the forecast contract requires a separate explicit edit.

### Signature interactions

- **Living paragraphs.** In “Using 5 neighbours changes this classification,” the 5 is a focusable numeric control. Drag, tap +/−, use arrow keys or type a value. Redraw the decision boundary locally. Show the valid range and reset control. Announce the settled value once.
- **Parallel experiments.** Link two views by sample ID. Press and hold Original to temporarily inspect it, or activate a persistent toggle. Releasing restores the exact previous view. On desktop, support side-by-side views with one shared cursor.
- **Trace a result.** Selecting a wrong prediction highlights the input row, relevant lesson sentence and corresponding code cell. When no mapping exists, say so. A student can always return to the selected sample.
- **Branch history.** A thin line splits only when a new version is saved. Selecting a junction reveals the parent, the change and the reason. Provide an ordered text list. A branch with no completed run has no score.
- **Personal garden.** A secondary view of real learning history. Use restrained botanical linework. A stem represents a subject, a junction a fork and a leaf a saved experiment. Selecting a leaf opens the work. Never shrink progress during inactivity. Ship the list first.

## 3. Design system

### Botanical Paper

Use warm paper, dark ink, generous space and one strong action per surface. Illustrations resemble technical field notes or carefully drawn textbook figures. Use motion to explain a change in state. The Sprig wordmark can use a single branching stroke. Avoid leaf icons on every control.

| Token | Light | Dark | Use |
|---|---|---|---|
| canvas | #FAF9F6 | #151A18 | Page |
| surface | #FFFFFF | #1E2622 | Raised inspector, sheet |
| ink | #242925 | #F1F5F1 | Primary text |
| muted | #525F57 | #BCCAC1 | Supporting text |
| action | #25483D | #B5DECC | Main action |
| onAction | #FFFFFF | #14271F | Action label |
| selection | #DFEAD8 | #2F453B | Active range |
| warning | #854522 | #FFC39C | Timing issue with icon and label |
| error | #972F38 | #FFB3BA | Failure with recovery action |
| divider | #DFE4DE | #39463F | Decorative separation only |

Subject colour is a small accent on the lesson illustration or chapter tab. ML uses sage, networks sky, AI lavender, programming apricot, mathematics butter and data science teal. Keep those tints out of primary text. Use line patterns, markers and explicit labels alongside colour.

- **Type.** Fraunces for the wordmark, Manrope for headings, Inter for reading and controls, JetBrains Mono for code and aligned numbers. Add Noto Sans Kannada when needed. Bundle only licensed weights. Body 16–18 logical pixels with 1.5 line height. Reading column 60–72 characters. Use tabular figures for moving values.
- **Layout.** Four-unit scale. Phone gutters 16, tablet 24, wide desktop 32. Use 12-unit corner radii on sheets and 8 on controls. Separate paragraphs with whitespace. Reserve borders and shadows for interactive boundaries.
- **Responsive behaviour.** Below 600 logical pixels, one task per surface with a bottom inspector. From 600 to 1023 use a collapsible rail. From 1024 use lesson and experiment panes. Add a third inspector only when both working panes retain readable widths. Never shrink a desktop notebook onto a phone.
- **Motion.** Local feedback 120–180 ms, layout changes 220–280 ms. A displaced branch should visibly originate from its parent. Scrubbing follows the finger directly. Stop rendering when idle or offscreen. Reduced motion uses instant state changes. Haptics are optional and limited to meaningful snaps.
- **Access.** Target WCAG 2.2 AA. Verify contrast in both themes. Provide 48-unit hit areas, visible focus, captions, logical reading order, 200% text scaling, alternatives to dragging and data tables for figures. Keep decorative art out of the accessibility tree. Announce job completion once.
- **Quality bar.** Every illustration must explain a concept, locate the learner or reveal a change. No fake charts, random metrics, always-moving backgrounds, generic dashboard grids or excessive gradients.

## 4. Screen contracts

| Surface | Primary content and action | Important secondary behaviour |
|---|---|---|
| Home | One resumable question, a small live illustration and Resume | Recent experiments below. Optional garden view. First launch opens the example directly. |
| Explore | Search by concept, task or course | Show prerequisites, estimated duration, offline availability and compute needs. Start with a curated catalogue. |
| Lesson | Captioned explanation, a manipulable figure and Try this moment | Expand code, transcript, formula or data source inline. Return to the same reading position. |
| Studio | Current branch, changed inputs, Run variation | Show a resettable diff, cost and pending work. On desktop, dock the source and timeline beside the result. |
| Compare | Matched observations, metric with units and a written explanation | Highlight split, data or model differences. Disable paired claims if row sets differ. |
| Library | Saved lessons, drafts, notes and projects | Filter by subject, availability and status. Local-only changes remain visible. |
| You | Private portfolio drafts, invitations and settings | Manage visibility, devices, export and account deletion. Public sharing starts off. |
| Review | Claim, requested task, permitted inputs and Reproduce | Explain missing access. Attach feedback to an immutable result or sample. |
| Evidence | Question, before/after, rationale, provenance and limits | Preview exactly what recipients see. Revoke access or issue a new version. |

**Mobile tabs:** Home · Explore · Studio · Library · You. Lesson and comparison are nested routes. Deep links restore only authorised resources. On web, support keyboard navigation, resizable panes and an accessible command menu. Keep Run shortcuts separate from publish actions.

| State | Interface response |
|---|---|
| Offline | “Draft saved on this device.” Keep cached lessons and supported local interactions usable. Disable remote execution and publication. |
| Cached | “Lesson preview. Run your version to compare.” Keep original timestamp and source visible. |
| Edited after running | “Inputs changed since this run.” Keep the old result under its original revision. |
| Cancelled or timed out | Preserve edits, explain the limit and offer a deliberate retry. Partial output cannot earn a match. |
| Unknown submission outcome | Look up the original request ID before enabling another submission. |
| Missing dataset permission | “You can view this summary. Rerunning requires dataset access.” Hide restricted rows and downloads. |
| Conflicting edits | Show both versions and offer to keep separate branches. Never silently overwrite work. |

## 5. Experiment protocol

### Three launch lessons

| Lesson | Manipulation | Lesson outcome |
|---|---|---|
| Bike demand | Remove same-hour counts, change split and inspect a row | Explain why information availability matters |
| Nearest neighbours | Change k, move a query point and inspect its neighbours | Explain how a classification changes with local evidence |
| Train/test contamination | Place duplicate sample IDs across partitions and repair the split | Identify overlap and explain why the original evaluation is unreliable |

Use small deterministic synthetic data for development. For the production bike lesson, pin a reviewed revision of the [UCI Bike Sharing dataset](https://archive.ics.uci.edu/dataset/275/bike%2Bsharing%2Bdataset). Record attribution, licence, changes and redistribution rights. Never present fixture scores as real-world results.

### Bike study

Forecast total rentals for an hour before that hour begins. Target is cnt. Exclude target and row identifiers from features. The intentionally flawed baseline includes casual and registered. Their sum equals cnt. Use calendar information as the safe starting set. Include weather only if a forecast issued before the deadline is actually available. A measured value for the completed hour is not automatically safe.

| Run | Features | Development split |
|---|---|---|
| A | Calendar plus both late counts | Seeded random |
| B | Calendar only | Same rows as A |
| C | Calendar plus both late counts | Chronological |
| D | Calendar only | Same rows as C |

Reserve the latest 15% of ordered hours before development. Within the remainder, use 80% training and 20% evaluation for each split strategy. Keep equal timestamps together. Persist row IDs and boundaries. Fit preprocessing on training rows only. Start with a fixed linear regression including an intercept. Use a fixed seed of 42 for the random split. Document rounding and ordering in the fixture.

Report mean absolute error in rentals per hour. Compare A with B and C with D using identical evaluation rows. Show the signed change as variation minus baseline. Lower MAE is better. Never invent a drop or divide by a near-zero baseline. A versus C changes evaluation examples, so avoid causal statements. After selecting a valid configuration, evaluate once against the reserved final period and keep that result separate.

### Reproducibility contract

A checkpoint contains immutable source revision, execution order, environment digest, dependency lock, authorised dataset revision, seed, feature availability, split row references and expected output schema. Replay approved steps from clean state. Never restore arbitrary uploaded runtime objects.

For the initial deterministic bike fixture, require the same declared inputs, output schema, row IDs and finite predictions. Compare each prediction and MAE with absolute tolerance 0.000001 rentals. Record the tolerance before running. Other lessons define their own equality rule. A different authorised account must request a fresh job in an empty environment for independent status. Cache hits and author reruns are labelled separately. A match confirms reproducibility within tolerance. It does not certify sound assumptions or generalisation.

The first two automated checks are late feature availability and overlapping training/evaluation sample IDs. Return the affected column or row, the rule, evidence and limitation. Mark unsupported operations unknown. Add preprocessing fit-scope detection later.

## 6. Technology and architecture

**Option G is final.** Flutter owns the mobile experience. React owns the desktop browser workspace. FastAPI is the initial application backend. Share contracts, lesson descriptors, design tokens and example records across clients. Each client renders controls appropriate to its platform.

| Layer | Selected tools | Responsibility |
|---|---|---|
| Mobile | Flutter, Dart, Riverpod, go_router, Drift/SQLite, Dio, Freezed | UI, local drafts, playback, sync and API models |
| Interaction | Flutter CustomPainter first, Rive for authored motion, Flame for simulation loops | Draw responsive diagrams. Add dependencies only when a scene uses them. |
| Web | React, TypeScript, Vite, TanStack Query, Zustand, IndexedDB | Browser studio, server state, transient UI and permitted caches |
| Web tools | CodeMirror 6, KaTeX, Motion, React Flow | Source inspection, maths, transitions and lineage. Use SVG for simple figures. |
| Application | Python, FastAPI, Pydantic, SQLAlchemy, Alembic | Modular API, validation, permissions and migrations |
| Managed services | Supabase PostgreSQL, Auth and private Storage | Durable records, user identity and scoped file access |
| Work queue | Celery and Redis | Trusted dispatcher, timeouts, retry policy and cancellation. PostgreSQL owns durable job status. |
| Experiment runtime | Pinned Python, NumPy, pandas, scikit-learn | Approved lesson functions in isolated disposable environments |
| Delivery | Docker Compose, GitHub Actions, OpenTelemetry, Sentry | Local development, CI, redacted diagnostics and release monitoring |

Start with HTTP polling for job status. Add WebSocket hints for live collaboration later. Re-fetch durable state after reconnect. Use FCM/APNs only for opt-in completion notifications. Defer Jupyter kernels, React Three Fiber, Rust/WASM, Go services and vector search until a specific workload justifies them. Do not add a second backend language for novelty.

### Repository layout

| Path | Contents |
|---|---|
| apps/mobile/ | Flutter app organised by feature, widget tests, integration tests |
| apps/web/ | React studio, public evidence renderer and browser tests |
| services/api/ | Identity, catalogue, branches, jobs, reviews, sharing and sync |
| services/dispatcher/ | Trusted queue consumer, sandbox lifecycle and output validation |
| runtimes/python/ | Pinned lesson implementations with no application credentials |
| packages/contracts/ | OpenAPI snapshot, lesson schema, generated clients and contract tests |
| packages/design/ | Semantic tokens and generated Dart and TypeScript values |
| lessons/ | Versioned instructor files, captions, provenance, fixtures and expected invariants |
| infra/ | Local compose, migrations, CI, deployment and rollback notes |
| docs/ | Decisions, threat model, pilot protocol and release checklist |

Keep one repository with independent builds. Pin compatible stable versions when scaffolding, commit lockfiles and record toolchains in the README. Provide .env.example with placeholders. Never commit credentials or learner data.

### Three execution paths

1. **Bundled local interaction.** Clock, row inspection, small kNN calculations and display changes run instantly on device. Use shared fixtures to test parity.
2. **Approved hosted lesson.** A client sends typed parameters. The server selects a reviewed implementation by immutable ID and queues execution. A phone never needs to install a Python runtime.
3. **Future programmable workspaces.** Store editable source separately from trusted lesson parameters. Enable execution only after dedicated isolation, abuse testing and platform review. Never pass student text to an interpreter inside the API or queue process.

## 7. Records and API

| Record | Minimum information |
|---|---|
| LessonRevision | Owner, version, title, rights, prerequisites, assets and ordered moments |
| Moment | Lesson revision, media offset, transcript range, cell, illustration and checkpoint |
| Checkpoint | Source, approved runner, environment, data, seed, execution order and output contract |
| BranchRevision | Owner, parent revisions, checkpoint, parameter patch, prediction and timestamp |
| Run | Actor, immutable branch revision, manifest, idempotency key, state, resource limits and outputs |
| Finding | Rule version, affected samples or columns, evidence, severity and correction |
| Reproduction | Reference run, fresh run, reviewer, comparison rule, differences and status |
| EvidenceRevision | Selected runs, claim, rationale, limitations, permitted assets, visibility and revocation |
| Annotation | Author, resource revision, optional sample, time or line anchor, text and visibility |
| SyncOperation | Actor, device, operation ID, base revision, schema version and durable outcome |

### Example lesson descriptor

The following is an illustrative authoring fixture. Resolve every reference before publishing. The descriptor selects bundled UI controls. It cannot supply scripts, arbitrary URLs or commands.

```json
{
  "schemaVersion": 1,
  "lessonRevision": "bike-demand-v1",
  "moment": {
    "id": "forecast",
    "mediaOffsetMs": 754000,
    "cellId": "fit-model",
    "checkpointId": "bike-cp-03",
    "interaction": "availability-clock"
  },
  "forecast": {
    "deadline": "09:00",
    "windowEnd": "10:00",
    "target": "cnt",
    "features": [
      {"id": "weekday", "available": "before-window"},
      {"id": "casual", "available": "window-end"},
      {"id": "registered", "available": "window-end"}
    ]
  },
  "allowedSplits": ["random", "chronological"],
  "metric": {"id": "mae", "unit": "rentals/hour", "absoluteTolerance": 0.000001}
}
```

### HTTP contract

Use /v1, generated Dart and TypeScript types, opaque identifiers and UTC timestamps. Preserve the teaching dataset's local time separately. Derive actor and membership from the authenticated session. Return structured error codes, a safe message, request ID and retryability.

| Method and route | Contract |
|---|---|
| GET /v1/lessons | Cursor-paginated authorised catalogue |
| GET /v1/lessons/{revision}/moments | Ordered moments and permitted previews |
| POST /v1/checkpoints/{id}/fork | Create private branch and initial revision, return 201 |
| POST /v1/branches/{id}/revisions | Validate base revision and typed changes, return 409 on conflict |
| POST /v1/branches/{id}/runs | Require exact revision and idempotency key, validate quota, return 202 and run ID |
| GET /v1/runs/{id} | Return status, permitted output, findings and limitations |
| POST /v1/runs/{id}/cancel | Cancel pending work or request termination. Preserve terminal results. |
| POST /v1/runs/{id}/verify | Create a fresh authorised rerun with the original comparison rule |
| POST /v1/evidence | Create a private immutable evidence revision |
| POST /v1/evidence/{id}/shares | Preview recipient scope, then issue a revocable grant on confirmation |
| DELETE /v1/shares/{id} | Revoke future access and invalidate associated previews |
| GET /v1/sync | Return permitted changes and deletion markers since a cursor |
| POST /v1/sync | Accept ordered draft operations and acknowledge each result |
| DELETE /v1/me | Initiate authenticated deletion with clear consequences and status |

Example fork revision with an unchanged random split.

```json
{
  "operationId": "op-4019",
  "baseRevision": 1,
  "checkpointId": "bike-cp-03",
  "patch": {
    "removeFeatures": ["casual", "registered"],
    "split": "random"
  },
  "prediction": "mae_increases"
}
```

### Reliability

- Save the local draft and pending operation atomically. Recheck membership on reconnect, pull remote changes, reconcile, send permitted operations and retain them until durable acknowledgement. Guest work merges only with confirmation.
- Scope idempotency to actor and action. Identical retries return the same outcome. A reused key with a different body returns 409. Store the run and its dispatch event in one database transaction. A relay sends the event to Celery. Duplicate delivery cannot create a second charged run.
- Run states are queued, running, succeeded, failed, cancelled and timed_out. A cancellation request can race with completion. Commit one terminal result and discard late output from abandoned attempts.
- Reproduction states are untested, pending, matched, mismatched and blocked. Never infer a match from a successful exit code.
- Disable durable caches on shared machines by default. Clear private local content on sign-out. Require an explicit online action to run, share or verify after reconnect.

## 8. Execution, privacy and permissions

- **Guest** can use public bundled samples locally. **Learner** owns private branches. **Instructor** manages approved course content and consented submissions. **Reviewer** sees only granted resources. **Link visitor** sees only the published projection. A review invitation alone does not grant dataset rights.
- Use Supabase Auth with PKCE where applicable, OS-protected token storage on mobile and a secure web session with CSRF protection. Validate token claims server-side. Apply object-level permission checks and database row policies. Never embed a service-role secret in clients.
- Keep assets private. Issue short-lived scoped URLs after permission checks. Recheck membership at dispatch, output access and publication. Test revoked users against search, sync, export and direct links.
- Run each approved job in a fresh isolated environment on a separate worker pool. Deny network access by default. Use a read-only base, scoped inputs and bounded temporary space. No application database, cloud credentials or host socket. Start by testing 1 vCPU, 1 GiB memory, 60 seconds and a 5 MiB result cap. Tune before rollout.
- Validate results against size, type and schema constraints. Reject executable outputs, unsafe serialised runtime state and arbitrary HTML. Terminate and clean up jobs after completion or timeout. Ordinary Docker Compose is a development environment, not the production isolation boundary.
- Publish only explicitly selected fields. Exclude raw private rows, identifying metadata, tokens and hidden annotations. Explain that already downloaded copies can persist. Offer export, link revocation and account deletion. Define and disclose retention and backup expiry before beta.
- Exclude source, raw rows and learner answers from analytics. Collect only necessary operational events. Keep recordings and external AI processing opt-in. Provide a manual alternative for every AI-assisted action.

## 9. Definition of done

| Test | Acceptance condition |
|---|---|
| First visit | A guest changes a meaningful input without login, permission requests or network access |
| Forecast clock | Both final counts are unavailable at 09:00 and visible at 10:00. Scrubbing never changes the submitted feature set. |
| Branch integrity | Forking and undo preserve the instructor revision. Prior results keep their original inputs. |
| Evaluation | A/B and C/D use their respective identical evaluation IDs. The reserved period is excluded. No score is hardcoded. |
| Reproduction | A second account can obtain a fresh match. A changed prediction beyond tolerance produces a visible mismatch. |
| Access | A restricted reviewer gets a permitted summary and a blocked verification. Revocation prevents new reads. |
| Offline and retry | Kill the app during a draft edit, reopen, reconnect twice and confirm one saved change. Retry a lost run response without a duplicate job. |
| Accessibility | Complete the lesson with keyboard alone, TalkBack and VoiceOver. Check reduced motion, large text, colour-independent cues and narrow screens. |
| Resource failure | Timeout, malformed output, cancellation and lost connectivity have distinct recoverable states |
| Handoff | A saved phone branch opens on desktop at the same lesson moment and revision |

**Proposed performance budgets.** Measure on a named mid-range Android phone, iPhone and laptop. Aim for 60 fps during active scrubbing on 60 Hz devices, local draft acknowledgement below 150 ms p95, cached reopening below one second p95 for 1,000 lightweight records and cross-device updates below three seconds p95 on a stable connection. Record sample sizes, cold and warm starts, network conditions, queue delay, compute duration and cost separately. These are targets.

**Research pilot.** Compare a conventional video plus runnable notebook with Sprig using equivalent material and time. Counterbalance task order. Score correct independent reproduction after seven days and assess explanations blind to the tool. Track time to first valid change and compute per completion. Evaluate the two checks against 20 held-out cases with valid and flawed examples. Report precision, recall, unsupported cases and limitations. Obtain consent before collecting student research data.

## 10. Codex build sequence

Build one complete user action at a time. Each milestone must remain runnable. Separate working functionality, fixtures and future work in every handoff.

| Milestone | Build | Exit condition |
|---|---|---|
| M1 · Offline lesson | Flutter app, tokens, synthetic fixture, clock, accessible feature controls, prediction and local comparison | A guest can reproduce the opening interaction in airplane mode. A real deterministic calculation supports every displayed metric. |
| M2 · Durable experiments | Drift, immutable revisions, undo, reopening, local evidence summary | Killing and reopening the app restores the exact branch and prediction |
| M3 · Hosted run | FastAPI, migrations, Auth, permissions, outbox, dispatcher, isolated approved bike runner | A real queued run completes once, survives retries and can be cancelled |
| M4 · Browser studio | React workspace, linked sample comparison, source inspection and sync | Continue a phone experiment in a desktop browser and explain the difference |
| M5 · Independent evidence | Review grants, clean reruns, tolerance checks, evidence preview and revocation | Two accounts demonstrate matched, mismatched and blocked outcomes |
| M6 · Course pilot | Add kNN and overlap lessons, reviewed authoring files, manual captions and private course access | One instructor and students can complete all three lessons |
| M7 · Store readiness | Privacy controls, real-device QA, accessibility, cost controls, review accounts and signed beta builds | Pass the release checklist before requesting production review |

### First fixture for M1

Use 70 synthetic days indexed i = 0 through 69. Each row covers 09:00–10:00. Weekend equals 1 when i modulo 7 is 5 or 6, otherwise 0. Casual equals 14 + 21 × weekend + ((13 × i) modulo 17). Registered equals 75 − 43 × weekend + ((7 × i) modulo 23). Total equals casual + registered. Train on the first 56 days and evaluate the remaining 14. Fit ordinary least squares with an intercept and weekend plus the selected counts. Use a tested numerical solver. The full-input training matrix is full rank. Never add total as an input.

This small offline exercise uses one fixed chronological split and no final holdout. Keep it separate from the production study in section 5. As regression checks, both counts give MAE approximately zero and weekend alone gives 5.857142857 rentals per hour. Calculate results at runtime. Test each of the four input combinations, including the two single-count variants.

### Paste this into Codex to begin

```text
Read SPRIG.md fully and inspect the repository and its existing instructions.
Implement M1 only. Preserve unrelated files. If the repository is empty,
create the Flutter project under apps/mobile and add the shared fixture,
design tokens and setup instructions needed for M1.

Open directly on the bike-demand question. Build a restrained, responsive
engineering lesson with a small technical illustration, a draggable data
clock, accessible step controls, feature timing, prediction, undo and a
matched-row comparison. Keep lesson time separate from observation time.
Use the exact synthetic fixture and compute every result locally.
Show the calculation, units and limitations. Label it synthetic and
unverified. Do not add sign-in, cloud infrastructure, mock network jobs,
fake navigation, hardcoded scores or decorative dashboard widgets.

Write unit tests for the data, timing rules and all four fits. Add widget
tests for interaction, keyboard access, reduced motion and large text.
Run formatting, static analysis and tests. Inspect the UI at 360, 390
and 768 logical pixels in both themes where tooling permits. Fix issues.
Report changed files, exact run commands, actual checks, untested devices
and remaining blockers. Stop after M1 and identify the next acceptance test.
```

### Working agreement for subsequent milestones

Read the current milestone, inspect existing code, add a failing behavioural test where feasible, implement the smallest complete flow and run relevant checks. Never replace a working system with placeholders. Regenerate contracts after schema changes. Include migration and rollback notes. Keep secrets outside the repository. Never silently deploy, publish, charge users or grant public access.

## 11. Release and operation

- [ ] Verify Sprig name availability, package identifiers, domains, branding rights, font licences and dataset attribution.
- [ ] Test the complete flow on real Android and iOS devices. Use a Mac or hosted macOS environment with Xcode for signed iOS builds. Check Windows and macOS desktop browsers.
- [ ] Recheck current SDK, target API, store testing and account-specific review requirements at submission. Run TestFlight and Google Play testing tracks. Provide reviewers with working access, sample data and instructions.
- [ ] Explain bundled simulations and hosted execution in review notes. Reassess downloadable code and educational exceptions before introducing editable execution.
- [ ] Publish a privacy policy, support page and web deletion route. Provide in-app account deletion. Complete App Privacy and Data safety disclosures including SDK behaviour.
- [ ] Confirm backup recovery, sandbox isolation, cost ceilings, rate limits, job cancellation, incident ownership and rollback. Test low bandwidth, offline reopening and interrupted uploads.
- [ ] Start with private cohorts. Before public user content, ship reporting, blocking, moderation and rights handling. Review store billing obligations before selling digital features.
- [ ] Keep individual practice free during pilot. Test paid instructor cohorts, private institutional libraries and transparent compute allowances only after measuring demand and cost.

### Later product extensions

Prioritise evidence from the pilot. Add mistake-based revision with consent, linked concepts across subjects, optional garden history and an interactive portfolio. Introduce instructor recording, a knowledge canvas and team projects when students need to coordinate multiple branches. Benchmark speech alignment against manual markers separately for English and Kannada-English. Keep the teaching flow usable when every AI feature is disabled.

### Implementation references

- [Flutter adaptive design](https://docs.flutter.dev/ui/adaptive-responsive) · [Flutter accessibility testing](https://docs.flutter.dev/ui/accessibility/accessibility-testing) · [Flutter web considerations](https://docs.flutter.dev/platform-integration/web/faq)
- [CodeMirror](https://codemirror.net/) · [WCAG 2.2](https://www.w3.org/TR/WCAG22/) · [Supabase row-level security](https://supabase.com/docs/guides/database/postgres/row-level-security)
- [UCI Bike Sharing](https://archive.ics.uci.edu/dataset/275/bike%2Bsharing%2Bdataset) · [Kishu notebook time travel](https://arxiv.org/abs/2406.13856) · [Data leakage in notebooks](https://arxiv.org/abs/2209.03345)
- [gVisor security model](https://gvisor.dev/docs/architecture_guide/security/) · [Apple App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) · [Apple submission requirements](https://developer.apple.com/support/upcoming-requirements/)
- [Google Play target API](https://developer.android.com/google/play/requirements/target-sdk) · [Google Play testing requirements](https://support.google.com/googleplay/android-developer/answer/14151465) · [TestFlight](https://developer.apple.com/testflight/)
