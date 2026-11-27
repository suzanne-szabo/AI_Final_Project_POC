#!/usr/bin/env bash
# HW-13 final evaluation (2026-11-27): the D39 support guard on the same seed-7 students as HW-12.
# Run from the repository root:
#
#     bash scripts/final_eval.sh
#
# Live runs go through scripts/paced_run.py (the $2/hour key cap): a session that hits the cap is
# discarded, the script waits 10 minutes, and the session is rerun from a fresh copy of the student.
# LLM students cannot be copied, so the C7 run is placed first, while the hourly budget is fresh.
# Expected total: about 3 hours. LangSmith is off. Protocol: docs/evaluation-protocol.md (2026-11-27 row).

set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LOG="$ROOT/runs/final-2026-11-27.log"
SEED=7
QWEN="Qwen3.8-Flash-Next"
GEMMA="Gemma-4-26B-A4B"

mkdir -p "$ROOT/runs"
log() { echo "[$(date '+%H:%M:%S')] $*" | tee -a "$LOG"; }

run() {  # run NAME ARGS...: one paced run of this repository's code
  local name="$1"; shift
  log "START $name"
  if (cd "$ROOT" && caffeinate -i uv run python scripts/paced_run.py --root "$ROOT" -- "$@" \
        --out "$ROOT/runs/$name") >>"$LOG" 2>&1; then
    log "DONE  $name"
  else
    log "FAILED $name (see the lines above in this log)"
  fi
}

log "git: $(git -C "$ROOT" rev-parse --short HEAD) (uncommitted files: $(git -C "$ROOT" status --short | wc -l | tr -d ' '))"

# --- offline (minutes): C2 and C6 with D39 ---------------------------------------------------------------
run "eval-offline-500-noconf-d39"  --deciders eig eig_explain --students 500 --seed $SEED --no-use-confidence
run "eval-offline-500-novague-d39" --deciders eig eig_explain --students 500 --seed $SEED --vague-answer-rate 0

# --- R6 unsupported input on the final code (seconds) -----------------------------------------------------
run "eval-unsupported-d39" --deciders interviewer --interviewer-model NoSuchModel --students 1 --seed $SEED

# --- C7 LLM students, the 12 faithful profiles (~15 min; first, while the budget is fresh) --------------
run "eval-llmstudents-faithful-d39" --deciders interviewer --interviewer-model $QWEN --interpreter llm \
    --student llm --student-model $GEMMA --student-style mixed --students 20 \
    --skip-planted A2_REVERSED F5_RUNS_AFTER_RETURN --seed $SEED

# --- C3: D39 with the live interpreter, same 100 students (~15 min) ---------------------------------------
run "eval-d39-eigexplain-llm-100" --deciders eig_explain --interpreter llm --students 100 --seed $SEED

# --- C4: full agent, Qwen interviewer, same 100 students (~2 h with budget waits) -------------------------
run "eval-d39-qwen-100" --deciders interviewer --interviewer-model $QWEN --interpreter llm --students 100 --seed $SEED

log "ALL DONE"
