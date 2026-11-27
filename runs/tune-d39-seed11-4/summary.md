# Week-2 run tune-s11-4

500 simulated students (bank), seed 11, plant rate 0.2, student slip 0.15, confidence mode informative (used: True), vague answer rate 0.15, interpreter oracle, budget 10 probes / 5 explanations.

| Decider | Exact profile match | Brier (lower is better) | Mean probes | Mean explanations | Ended DIAGNOSED | Confident but wrong | Errors |
|---|---|---|---|---|---|---|---|
| eig_explain | 0.86 | 0.016 | 9.7 | 3.1 | 0.28 | 0.01 | none |

Per misconception (precision / recall):

| Misconception | eig_explain | Support |
|---|---|---|
| A1_LINKED | 0.98 / 0.90 | 99 |
| A2_REVERSED | 1.00 / 0.97 | 99 |
| A3_COPY_ON_ASSIGN | 0.91 / 0.93 | 107 |
| F1_RETURN_IS_PRINT | 0.96 / 0.91 | 99 |
| F2_PARAM_LINKED | 0.97 / 0.92 | 103 |
| F3_DEF_RUNS_BODY | 0.97 / 0.99 | 98 |
| F4_LOCALS_OUTLIVE_CALL | 0.97 / 0.95 | 100 |
| F5_RUNS_AFTER_RETURN | 0.94 / 0.91 | 87 |
