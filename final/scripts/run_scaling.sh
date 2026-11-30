#!/usr/bin/env bash
set -eu

# Project and runtime paths
export PROJECT_DIR="${PROJECT_DIR:-$HOME/csec759-advsoft}"
export A3_DIR="${A3_DIR:-$PROJECT_DIR/Assignment3_Tool}"
export FINAL_DIR="${FINAL_DIR:-$PROJECT_DIR/final}"
SQLIFUZZ_DIR="${SQLIFUZZ_DIR:-$HOME/SQLiFuzz-final}"

# Keep reproduction outputs separate from original results
export RAW_DIR="${RAW_DIR:-$FINAL_DIR/reproduction/scaling/raw}"

# Scaling configuration
export MAX_CONCURRENT_FUZZ=1
export TRIAL_TIMEOUT=900
ENDPOINT_COUNTS="${ENDPOINT_COUNTS:-1 5 10}"
SEEDS="${SEEDS:-1 2 3}"

cd "$SQLIFUZZ_DIR"

# Select the AND Boolean helper
cp "$A3_DIR/scripts/boolean_probe.py" sqlifuzz/boolean_probe.py

mkdir -p final_result/FR

# Scaling does not use the built-in DVWA security cases
unset DVWA_SECURITY_LEVEL

for n in $ENDPOINT_COUNTS; do
    pages=""

    # Construct comma-separated endpoint list
    for i in $(seq 1 "$n"); do
        if [ -n "$pages" ]; then
            pages+=","
        fi
        pages+="scale_ep${i}.php"
    done

    for seed in $SEEDS; do
        echo "Running scaling_${n}: baseline, seed $seed"

        bash "$FINAL_DIR/scripts/run_trial.sh" "$pages" "scaling_${n}" baseline "$seed" 0 1

        echo "Running scaling_${n}: prototype, seed $seed"

        bash "$FINAL_DIR/scripts/run_trial.sh" "$pages" "scaling_${n}" prototype "$seed" 1 1
    done
done

echo "Scaling experiments completed."
echo "Raw results saved to: $RAW_DIR"
