# Mental-Model Inference Agent: Project Overview (for the final presentation)

Suzanne Szabo · CS 4300 AI final project · proof of concept for the senior project

## 1. The problem

Students carry a mental picture of how code runs: a *notional machine*. If that picture is wrong, later
lessons build on a broken foundation. An adaptive tutor needs to know **which part is wrong before it
teaches**.

**Question:** can an agent infer a student's mental model of Python function calls from a few short
questions, accurately enough to act on?

## 2. The idea

- **A mental model is the correct machine with some rules swapped for buggy versions.** This follows
  BUGGY (Brown & Burton, 1978).
- **Five rules:** assignment binds a name; `def` doesn't run the body; a call makes a new frame; local
  variables vanish when the call ends; `return` ends the call without printing.
- **Eight documented misconceptions,** each a wrong version of one rule. A student's model is the subset
  they hold, so 2^8 = **256 possible profiles**.
- **Each profile predicts the student's exact answers,** and that is what makes inference possible.

## 3. How it works

| Part | Role |
|---|---|
| **Probes** | 15 tiny programs. The student predicts the output and rates their confidence from 1 to 5. |
| **Belief (the application owns it)** | An exact Bayesian probability over all 256 profiles, updated after every answer and explanation |
| **Probe choice** | The question expected to reduce uncertainty the most (information gain) |
| **LLM interviewer** | A ReAct loop in LangGraph. It chooses actions through 4 constrained tools and states a reason for every probe. |
| **LLM interpreter** | Reads the student's explanation and labels any misconception it shows |
| **Controller** | Validates every tool call; the LLM never touches the belief |
| **Output** | A probability for each misconception, ending as DIAGNOSED (certain), BUDGET (10 probes used) or ERROR |

Every step is recorded in a trace: action, student response, belief update, cost.

## 4. Setup

- **Models:** course-gateway LLMs. Qwen3.8-Flash-Next is the interviewer and interpreter; Gemma-4 was
  compared as interviewer and plays the LLM students.
- **Simulated students** (no real-student data yet), each with a hidden planted profile so accuracy can
  be scored:
  - **bank students:** answer from the answer keys, with 15% careless errors and 15% vague answers;
  - **LLM students:** Gemma role-plays a beginner, using wording from real Stack Overflow and Reddit
    questions.
- **Engineering:**
  - specs first, then about 190 offline tests;
  - a manifest per run, and a fixed seed so each simulated student is identical in every run;
  - prompt-cache discipline, with 80% or more of prompt tokens served from the cache;
  - a budget-aware runner for the course key's $2-per-hour cap.

## 5. Implementation timeline

| Week | Built |
|---|---|
| 1 | Catalog, probes, Bayesian belief, information-gain selection; code-only proof of concept |
| 2 | LLM interviewer and interpreter, confidence ratings, explanation bank, vague answers, tracing (HW-11 vertical slice) |
| 3 | Refinement (careless-error handling), LLM-student simulator, pre-registered evaluation protocol, full evaluation (HW-12) |

## 6. What was tested

The comparisons were fixed in advance in a written protocol. Each uses the same seeded students,
budget and scoring:

1. Adaptive questions vs. a fixed quiz (500 students)
2. With vs. without student confidence ratings (500)
3. The refinement, before vs. after, on the same students (100)
4. The full agent, before vs. after (100)
5. Qwen vs. Gemma as interviewer (100)
6. Robustness to vague answers (500)
7. LLM students answering in their own words (12)
8. Reproducibility: rerunning the same setup (20 and 33)

**Measures:**
- **exact profile match** (the main success measure);
- **certain-but-wrong diagnoses** (the most harmful failure);
- **Brier score** and **calibration** (are the probabilities honest?);
- **cost:** model calls and seconds per student.

## 7. Key results

| Result | Number |
|---|---|
| Adaptive vs. fixed quiz (exact match) | **80% vs. 57%** |
| Confidence ratings help | +4–6 points |
| Refinement, same 100 students | **85% → 91%**; 6 students improved, 0 got worse |
| Full agent (Qwen interviewer), 100 students | **89% exact**, 4% certain-but-wrong, 0 errors in 300 sessions |
| Calibration | When the agent said about 98%, the misconception was there 100% of the time |
| LLM students in their own words | **12/12** exact |
| Cost | About 18 model calls and 40 s of model time per student |
| Reproducibility | Reruns agree on about 19 of 20 students |

## 8. The story worth telling: a failure that taught us something

1. **Found:** the agent was certain about a misconception the student didn't have. In the trace, the
   student had said "I put the lines in the wrong order by mistake", and the interpreter ignored it.
2. **Fix 1:** count admitted careless errors as evidence. The mechanism improved, from 4 of 76 such
   explanations handled correctly to 65 of 66, **but certain-but-wrong errors doubled**.
3. **Failure analysis:** when a student *who holds* a misconception slips *away* from its answer and
   says "my mistake", the scoring counted that as proof they don't hold it.
4. **Fix 2:** that kind of admission no longer counts against anything. The result: **91% exact**, with
   fewer certain-but-wrong diagnoses than ever.

**Lesson:** measure before and after on the same students, because a fix can improve one number while
breaking another.

## 9. What we learned

- **The representation works:** probabilities over known misconceptions are accurate, honest
  (calibrated) and directly usable by a lesson.
- **The application should own the reasoning,** with the LLM as a constrained tool user. Every failure
  could be traced and fixed.
- **Interpreting explanations is the most sensitive part,** more than which model is used.
- **LLMs can't fully play confused students.** Gemma never acted out two well-documented misconceptions
  (A2 reversed assignment, F5 code runs after `return`). Real students are still needed.

## 10. Limits and next steps

- **Limits:**
  - simulated students only;
  - 8 misconceptions, 15 probes, one notional machine;
  - two students slipping the same way can still fool the agent.
- **Provisional recommendation:** use within a defined scope, as a research tool or a supervised pilot.
  It is not yet ready to drive real lessons.
- **Senior project:**
  - a catalog organized by rule, and generated answer keys;
  - new probes from the beginner research;
  - the RISC-V call stack;
  - a student interface and a real-student pilot with ethics review;
  - connecting the diagnosis to the adaptive lesson engine.
