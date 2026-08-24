# JavaScript package

ES module implementation for Node.js 22+ and modern browsers. It contains the same versioned rules, unit factors, structured recommendation groups, safety conflicts, object metadata, and bilingual image descriptions as the Dart package.

```js
import {
  DeterministicInterpretationEngine,
  MetricType,
  PhysiologicalSex,
} from './index.js';

const result = new DeterministicInterpretationEngine().evaluate({
  context: {
    metric: MetricType.GLUCOSE,
    subtype: 'fasting',
    sex: PhysiologicalSex.MALE,
    ageYears: 35,
    interpretedAtMs: 0,
  },
  measurement: { value1: 126 },
});
```

Run `npm test` locally. This package is educational and remains marked `clinical-review-required`; read the repository-level medical safety and traceability documents before integration.
