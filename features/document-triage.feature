@003
Feature: Safe document triage
  @003-US1-AS1 @003-FR-004
  Scenario Outline: Confidence determines who routes a claim form
    Given a synthetic claim form classified at <confidence>
    When document triage runs
    Then the document queue is "<queue>"

| Link | What you found |
| --- | --- |
| Intent | Brief prompt: "Classify each document with a confidence score; auto-route confident ones, send the rest to people." |
| Requirement | 003-FR-004: auto-route only non-Other documents at or above their type's threshold; the rest go to human review with a reason |
| Scenario | 003-US1-AS1: claim forms at 0.96 and 0.72 against a 0.90 threshold |
| Feature | features/document-triage.feature, "Confidence determines who routes a claim form" (0.96, 0.90 and 0.72) |
| Code | src/document-triage.js, triageDocument: confidence < threshold sends the document to human-review |
| Evidence | npm run test:bdd -- --tags @003-US1-AS1: 3 scenarios (3 passed) |
| Not proven by the evidence | That a document sent to human review carries a reason, and that Operations can change a type's threshold (003-FR-005) |

  @003-US2-AS3 @003-FR-009
  Scenario: Conflicting identifiers prevent attachment
    Given a synthetic claim form classified at 0.96
    And the identifiers point to different members
    When document triage runs
    Then the document queue is "privacy-hold"
    And the document remains unattached

  @003-US5-AS2 @003-FR-006
  Scenario: Excess misroutes pause automatic routing
    Given a synthetic claim form classified at 0.96
    And its weekly misroute rate is 0.024
    When document triage runs
    Then the document queue is "human-review"
    And automatic routing is paused

  @003-US4-AS3 @003-FR-014
  Scenario: An expedited weekend appeal keeps its original clock
    Given an expedited appeal received at "2026-11-21T23:40:00Z"
    When document triage runs
    Then its deadline clock starts at "2026-11-21T23:40:00Z"
