# Week-2 run eval-offline-500-d39

500 simulated students (bank), seed 7, plant rate 0.2, student slip 0.15, confidence mode informative (used: True), vague answer rate 0.15, interpreter oracle, budget 10 probes / 5 explanations.

| Decider | Exact profile match | Brier (lower is better) | Mean probes | Mean explanations | Ended DIAGNOSED | Confident but wrong | Errors |
|---|---|---|---|---|---|---|---|
| eig | 0.77 | 0.024 | 9.4 | 0.0 | 0.39 | 0.01 | none |
| eig_explain | 0.84 | 0.019 | 9.1 | 3.0 | 0.52 | 0.04 | none |

Per misconception (precision / recall):

| Misconception | eig | eig_explain | Support |
|---|---|---|---|
| A1_LINKED | 0.91 / 0.94 | 0.98 / 0.95 | 109 |
| A2_REVERSED | 0.97 / 0.93 | 0.99 / 0.97 | 105 |
| A3_COPY_ON_ASSIGN | 0.87 / 0.83 | 0.97 / 0.82 | 101 |
| F1_RETURN_IS_PRINT | 0.97 / 0.93 | 0.94 / 0.95 | 99 |
| F2_PARAM_LINKED | 0.94 / 0.86 | 0.97 / 0.90 | 107 |
| F3_DEF_RUNS_BODY | 0.98 / 0.88 | 0.96 / 0.92 | 102 |
| F4_LOCALS_OUTLIVE_CALL | 0.95 / 0.89 | 0.97 / 0.95 | 109 |
| F5_RUNS_AFTER_RETURN | 0.98 / 0.96 | 0.92 / 0.95 | 94 |
