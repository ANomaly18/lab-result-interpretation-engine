# Contributing

Changes to cut-offs, units, action levels, recommendation conflicts, safety messages, or source mappings require:

1. an updated traceability record and source ID;
2. lower-bound, exact-boundary, and upper-bound tests;
3. a ruleset or content-pack version decision;
4. clinical/editorial review status;
5. confirmation that fixtures contain synthetic data only.

After changing structured rules or recommendations, regenerate the JavaScript snapshot and cross-runtime fixtures from `packages/dart/tool`, then run both Dart and JavaScript tests.

Generated or contributed images require provenance, redistribution rights, neutral descriptions, and accessibility text.
