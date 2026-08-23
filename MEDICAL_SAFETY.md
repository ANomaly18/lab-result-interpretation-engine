# Medical safety boundary

This package supports traceable education and preliminary interpretation. It is not a diagnosis, medical device clearance, treatment plan, or replacement for a qualified professional.

- One point-of-care result or one blood-pressure reading must not be presented as a definitive diagnosis.
- Pregnancy is outside the ruleset scope.
- Age fallbacks are explicit in the result and raise the minimum action level to repeat/confirm.
- Urgent action takes priority over routine food guidance.
- Never recommend starting or stopping medicines, iron supplements, salt loading, potassium salt, or another therapy from this output alone.
- Severe symptoms override a reassuring numeric category. Integrators must provide an emergency pathway appropriate to their locale.
- Store the raw value, canonical value, input unit, ruleset version, interpretation result, source IDs, and recommendation snapshot together.

The bundled source documents identify review status and known limitations. A clinical reviewer remains responsible for approving cut-offs, wording, intended population, escalation behavior, and update cadence before real-world release.
