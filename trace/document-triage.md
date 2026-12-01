# Trace worksheet: inbound document triage

Follow one behavior from intent to evidence. Keep the headings and the labels in the first column: Mona reads them
to check your work.

## Trace 1

| Link | What you found |
| --- | --- |
| Intent | Brief prompt: "Classify each document with a confidence score; auto-route confident ones, send the rest to people." |
| Requirement | 003-FR-004: auto-route only non-Other documents at or above their type's threshold; the rest go to human review with a reason |
| Scenario | 003-US1-AS1: claim forms at 0.96 and 0.72 against a 0.90 threshold |
| Feature | features/document-triage.feature, "Confidence determines who routes a claim form" (0.96, 0.90 and 0.72) |
| Code | src/document-triage.js, triageDocument: confidence < threshold sends the document to human-review |
| Evidence | npm run test:bdd -- --tags @003-US1-AS1: 3 scenarios (3 passed) |
| Not proven by the evidence | That a document sent to human review carries a reason, and that Operations can change a type's threshold (003-FR-005) |

## Trace 2

| Link | What you found |
| --- | --- |
| Intent | Brief prompt: "Time prior-authorization requests and appeals; flag expedited ones; alert at half the window." |
| Requirement | 003-FR-016: alert the supervisor when half a window passes unassigned, and the on-call queue when expedited documents arrive outside business hours (the feature also tags @003-FR-014, which covers the clock starting at receipt) |
| Scenario | 003-US4-AS3: an expedited appeal received at 11:40 p.m. on a Saturday is classified; its clock starts at 11:40 p.m. and the on-call queue is notified |
| Feature | features/document-triage.feature, "An expedited weekend appeal keeps its original clock" (tags @003-US4-AS3 @003-FR-014; Then step checks the clock start) |
| Code | src/document-triage.js, triageDocument: for timed types (prior-authorization, appeal-or-grievance) sets clockStartsAt to receivedAt and priority to "expedited" when the document is expedited |
| Evidence | npm run test:bdd -- --tags @003-US4-AS3: 1 scenario (1 passed) |
| Not proven by the evidence | That the on-call queue is notified. The spec's THEN promises both the 11:40 p.m. clock start and an on-call notification, but the test only asserts clockStartsAt equals the receipt time and priority is "expedited"; nothing asserts or implements a notification |

## Gaps

- **Scenario with no automated evidence:** 003-US4-AS2 (THEN the queue supervisor is alerted)
- **Why it matters:** If nobody checks it, an unassigned expedited appeal could pass half its window with no supervisor alert and risk a missed deadline.
- **Unconfirmed capability:** Another system must actually deliver the alert requests, because the first slice only returns them and sends no messages.
- **Who could confirm it:** Engineering lead, Operations Platform
