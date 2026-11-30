# Final Project — Experimental Reproduction

## Prerequisites

Complete the environment setup and deploy the test cases described in the [Final Project README](../README.md).

Set the following environment variables:

```bash
export PROJECT_DIR="$HOME/csec759-advsoft"
export A3_DIR="$PROJECT_DIR/Assignment3_Tool"
export FINAL_DIR="$PROJECT_DIR/final"

export WUT_NAME=dvwa
export HOST_NAME="$(hostname)"
export DVWA_USER=admin
export DVWA_PASS=password
```

Ensure the DVWA and database-proxy containers are running and that port 8888 is available before starting a trial.

Activate the Python environment associated with the runtime checkout before executing experiments.

Use separate output directories for reproduction runs to preserve the original experimental evidence.

## Runtime Differences

The final evaluation reuses the Boolean detection mechanism developed during Assignment 3. Minor runtime changes include modifying DVWA's default security-level handling in `WUT/dvwa/security.php` and adjusting database-log path handling in `sqlifuzz/sql_analysis.py`.

The original Assignment 3 runtime patch and execution scripts are retained separately from the final versions to preserve the experimental procedures used at each stage.

| Component | Assignment 3 | Final Evaluation |
|---|---|---|
| Runtime checkout | `~/SQLiFuzz-a3` | `~/SQLiFuzz-final` |
| Runtime patch | [A3 runtime patch](../../Assignment3_Tool/patches/sqlifuzz-runtime.patch) | [Final runtime patch](../patches/sqlifuzz-final-runtime.patch) |
| Execution scripts | [A3 scripts](../../Assignment3_Tool/scripts/) | [Final scripts](../scripts/) |

Both runtime patches are relative to upstream SQLiFuzz commit `1b7e2ede42af8e2b9d6d1c44358851e9d4616db9` and should not be applied consecutively.

The final browser driver accepts a comma-separated list of endpoint pages, allowing multiple endpoints to be evaluated within a single scanner trial. The updated trial runner additionally records the requested fuzzing concurrency limit in the trial metadata.

### Concurrency Configuration

Configurable fuzzing concurrency is provided by the original SQLiFuzz artifact through the `MAX_CONCURRENT_FUZZ` environment variable in `sqlifuzz/mitmproxy_addon.py`.

The variable controls the semaphore used to limit concurrent fuzzing operations. The individual-case experiments use the default concurrency limit of 10, while the scaling experiments explicitly set the limit to one.

## Experimental Configurations

The individual trial runner accepts the following arguments:

```bash
run_trial.sh <case_page> <group> <config> <seed> <boolean> <require_structure>
```

| Configuration | Boolean Probing | Require Structure |
|---|---:|---:|
| Baseline | 0 | 1 (unused) |
| Prototype | 1 | 1 |
| Response-only ablation | 1 | 0 |

The original syntax-error detection remains enabled in all configurations.

| Experiment | Probe Helper | Concurrency | Trials |
|---|---|---:|---:|
| Primary and Control | AND | 10 | 12 |
| OR variant | OR | 10 | 6 |
| N1–N4 | AND | 10 | 36 |
| Scaling | AND | 1 | 18 |
| **Total** | | | **72** |

All experiment groups use requested seeds 1, 2, and 3.

Individual trials have a 900-second outer timeout.

## 1. Primary, Control, and OR Variant

These experiments were conducted during Assignment 3 and are included in the final evaluation.

Use the Assignment 3 runtime checkout:

```bash
cd "$HOME/SQLiFuzz-a3"

source .venv/bin/activate

mkdir -p final_result/FR

export MAX_CONCURRENT_FUZZ=10
export TRIAL_TIMEOUT=900

export RAW_DIR="$FINAL_DIR/reproduction/pilot/raw"

unset DVWA_SECURITY_LEVEL
```

Run the Primary and Control comparisons:

```bash
bash "$A3_DIR/scripts/run_pilot.sh"
```

The runner selects the AND helper and evaluates the baseline and prototype using seeds 1, 2, and 3.

Run the OR variant comparison:

```bash
bash "$A3_DIR/scripts/run_only_variant.sh"
```

The variant runner selects the OR helper, executes the comparison, and restores the AND helper afterward.

Additional information about probe selection is available in [PROBE_CONFIGURATIONS.md](../../Assignment3_Tool/scripts/PROBE_CONFIGURATIONS.md).

Generate the reproduction results:

```bash
python3 "$A3_DIR/scripts/summarize_trials.py" \
    "$RAW_DIR" \
    "$FINAL_DIR/reproduction/pilot/results_table.csv"
```

### Expected Results

| Case | Baseline | Prototype |
|---|---:|---:|
| Primary | 0/3 | 3/3 |
| Control | 3/3 | 3/3 |
| OR variant | 0/3 | 3/3 |

Original evidence:

- [Raw trial records](../../Assignment3_Tool/raw/)
- [Derived results](../../Assignment3_Tool/derived/results_table.csv)

## 2. Additional Cases N1–N4

The additional cases compare the baseline, full prototype, and response-only ablation.

Use the final runtime checkout:

```bash
cd "$HOME/SQLiFuzz-final"

source .venv/bin/activate

mkdir -p final_result/FR

export MAX_CONCURRENT_FUZZ=10
export TRIAL_TIMEOUT=900

export RAW_DIR="$FINAL_DIR/reproduction/additional/raw"

cp "$A3_DIR/scripts/boolean_probe.py" \
    sqlifuzz/boolean_probe.py
```

The following commands used the Assignment3 versions of the browser driver and trial runner. Only the scaling experiment used the final browser driver and trial runner changes.

### N1 — Safe Reflected-Input Page

```bash
unset DVWA_SECURITY_LEVEL

for seed in 1 2 3; do
    bash "$FINAL_DIR/scripts/run_trial.sh" \
        n1_safe_reflect.php N1 baseline "$seed" 0 1

    bash "$FINAL_DIR/scripts/run_trial.sh" \
        n1_safe_reflect.php N1 prototype "$seed" 1 1

    bash "$FINAL_DIR/scripts/run_trial.sh" \
        n1_safe_reflect.php N1 ablation "$seed" 1 0
done
```

Ground truth: [ground_truth_N1.md](ground_truth_N1.md).

### N2 — Quoted SQL Context

```bash
for seed in 1 2 3; do
    bash "$FINAL_DIR/scripts/run_trial.sh" \
        n2_quoted.php N2 baseline "$seed" 0 1

    bash "$FINAL_DIR/scripts/run_trial.sh" \
        n2_quoted.php N2 prototype "$seed" 1 1

    bash "$FINAL_DIR/scripts/run_trial.sh" \
        n2_quoted.php N2 ablation "$seed" 1 0
done
```

Ground truth: [ground_truth_N2.md](ground_truth_N2.md).

### N3 — DVWA Medium

The browser driver selects the DVWA security level using the `DVWA_SECURITY_LEVEL` environment variable.

```bash
export DVWA_SECURITY_LEVEL=medium

for seed in 1 2 3; do
    bash "$FINAL_DIR/scripts/run_trial.sh" \
        vulnerabilities/sqli/ N3 baseline "$seed" 0 1

    bash "$FINAL_DIR/scripts/run_trial.sh" \
        vulnerabilities/sqli/ N3 prototype "$seed" 1 1

    bash "$FINAL_DIR/scripts/run_trial.sh" \
        vulnerabilities/sqli/ N3 ablation "$seed" 1 0
done
```

Ground truth: [ground_truth_N3.md](ground_truth_N3.md).

### N4 — DVWA Impossible

```bash
export DVWA_SECURITY_LEVEL=impossible

for seed in 1 2 3; do
    bash "$FINAL_DIR/scripts/run_trial.sh" \
        vulnerabilities/sqli/ N4 baseline "$seed" 0 1

    bash "$FINAL_DIR/scripts/run_trial.sh" \
        vulnerabilities/sqli/ N4 prototype "$seed" 1 1

    bash "$FINAL_DIR/scripts/run_trial.sh" \
        vulnerabilities/sqli/ N4 ablation "$seed" 1 0
done

unset DVWA_SECURITY_LEVEL
```

Ground truth: [ground_truth_N4.md](ground_truth_N4.md).

### Generate Additional-Case Results

```bash
python3 "$A3_DIR/scripts/summarize_trials.py" \
    "$RAW_DIR" \
    "$FINAL_DIR/reproduction/additional/results_table.csv"
```

### Expected Results

| Case | Baseline | Prototype | Response-only Ablation |
|---|---:|---:|---:|
| N1 | 0/3 | 0/3 | 3/3 |
| N2 | 0/3 | 0/3 | 0/3 |
| N3 | 3/3 | 3/3 | 3/3 |
| N4 | 0/3 | 0/3 | 0/3 |

The findings on N1 in the response-only ablation are false positives. All three configurations miss the known vulnerability in N2.

Original evidence:

- [N1 trials](../raw/N1/)
- [N2 trials](../raw/N2/)
- [N3 trials](../raw/N3/)
- [N4 trials](../raw/N4/)
- [Derived results](../derived/all_trials_current.csv)

## 3. Scaling Experiment

The scaling experiment evaluates one, five, and ten copies of the Primary endpoint.

| Experiment Group | Endpoint Files |
|---|---|
| `scaling_1` | `scale_ep1.php` |
| `scaling_5` | `scale_ep1.php` through `scale_ep5.php` |
| `scaling_10` | `scale_ep1.php` through `scale_ep10.php` |

The endpoint files are available in [scaling_cases/](../scaling_cases/).

Both the baseline and prototype are evaluated using seeds 1, 2, and 3, resulting in 18 scaling trials.

### Execution

The scaling runner constructs a comma-separated list of endpoint pages for each workload size. The updated browser driver submits each page within a single scanner trial.

The runner sets `MAX_CONCURRENT_FUZZ=1` for both configurations to reduce ambiguity when associating HTTP requests with corresponding database queries.

The original execution script is preserved in [script_scale.sh](../scripts/script_scale.sh). The generalized reproduction runner is available in [run_scaling.sh](../scripts/run_scaling.sh).

Use the final runtime checkout:

```bash
cd "$HOME/SQLiFuzz-final"

source .venv/bin/activate

mkdir -p final_result/FR

unset DVWA_SECURITY_LEVEL

export SQLIFUZZ_DIR="$HOME/SQLiFuzz-final"
export RAW_DIR="$FINAL_DIR/reproduction/scaling/raw"
```

To reproduce all 18 scaling trials:

```bash
bash "$FINAL_DIR/scripts/run_scaling.sh"
```

To reproduce only a selected workload, specify the endpoint count.

For example, the five-endpoint workload:

```bash
ENDPOINT_COUNTS=5 \
    bash "$FINAL_DIR/scripts/run_scaling.sh"
```

The reproduction runner is adapted from the original execution script to support configurable workload sizes and separate output directories. The evaluated configurations, requested seeds, concurrency limit, and workload construction remain unchanged.

### Generate Scaling Results

```bash
python3 "$A3_DIR/scripts/summarize_trials.py" \
    "$RAW_DIR" \
    "$FINAL_DIR/reproduction/scaling/results_table.csv"
```

The summarization script produces trial-level detection and runtime measurements. Endpoint coverage must be determined separately from the individual endpoint findings recorded in the scanner reports. Endpoint coverage is determined by counting distinct endpoint paths with reported findings in each trial's saved scanner report. Repeated findings for the same endpoint are counted once. Trials without a final verdict are recorded as timeouts.

### Expected Results

| Endpoints | Baseline Mean Time (s) | Prototype Mean Time (s) | Baseline Coverage | Prototype Coverage |
|---:|---:|---:|---|---|
| 1 | 221 | 140 | 0/1 | 1/1 |
| 5 | 529 | 228 | 0/5 | 5/5 |
| 10 | Timeout (900 s) | 426 | No verdict | 10/10 |

All three baseline trials at ten endpoints reached the 900-second time limit without a final verdict.

Elapsed times may vary across reproduction environments.

Original evidence:

- [One-endpoint trials](../raw/scaling_1/)
- [Five-endpoint trials](../raw/scaling_5/)
- [Ten-endpoint trials](../raw/scaling_10/)
- [Derived scaling results](../derived/scaling_results.csv)

## 4. Result Generation and Verification

The [summarize_trials.py](../../Assignment3_Tool/scripts/summarize_trials.py) script extracts trial-level measurements from raw experimental records.

```bash
python3 "$A3_DIR/scripts/summarize_trials.py" \
    <raw_directory> <output_csv>
```

The script extracts the experiment group, configuration, requested seed, detection status, detection path, fuzzed request count, total request processing time, elapsed time, and trial completion status.

Each trial directory contains supporting evidence:

| File | Description |
|---|---|
| `meta.txt` | Configuration, requested seed, exit status, and source hashes |
| `terminal.log` | Scanner output, findings, and statistics |
| `driver.log` | Browser execution and application responses |
| `mysql_proxy_slice.log` | Recorded database queries and response information |
| `final_result/` | Saved scanner reports |

### Regenerate Existing Derived Results Without Rerunning Experiments

The submitted raw records can be processed independently of the running DVWA environment.

From any directory with the project environment variables defined:

```bash
mkdir -p "$FINAL_DIR/reproduction/verification"
```

Regenerate the Assignment 3 results:

```bash
python3 "$A3_DIR/scripts/summarize_trials.py" \
    "$A3_DIR/raw" \
    "$FINAL_DIR/reproduction/verification/pilot.csv"
```

Regenerate the trial-level results from the final raw records:

```bash
python3 "$A3_DIR/scripts/summarize_trials.py" \
    "$FINAL_DIR/raw" \
    "$FINAL_DIR/reproduction/verification/final.csv"
```

The final raw directory also contains smoke tests. Restrict the reproduced analysis to the reported N1–N4 and `scaling_1`, `scaling_5`, and `scaling_10` groups when constructing the report tables.

Do not include smoke tests or unrelated development runs in the reported total of 72 trials.

### Metric Definitions

- **Detection frequency:** Trials containing a reported finding divided by the number of trials run.
- **Endpoint coverage:** Endpoints containing a reported finding divided by the number tested.
- **Fuzzed requests:** Completed calls through the shared request sender, including Boolean replays when enabled.
- **Elapsed time:** Total scanner runtime, including waiting and idle shutdown.

Browser login and navigation traffic are excluded from the fuzzed-request count.

Incomplete trials are retained and are not treated as completed trials without findings.

## 5. Experimental Deviations

### Scaling Timeouts

All three baseline trials at ten endpoints reached the 900-second timeout.

The summarization script records these trials as `no_final_result`, while their metadata records `mitmdump_exit=124`.

These trials are reported as timeouts in the final report rather than completed trials without findings.

### Seed Confirmation

The metadata for `raw/scaling_1/baseline_run1/` records a requested seed of 1, but the expected seed confirmation message was not found in the terminal log.

Successful application of the requested seed cannot be confirmed from the recorded metadata alone.

The original trial records and derived results are retained without modification.

### Excluded Runs

Smoke tests and development runs outside the reported experimental groups are excluded from the final total of 72 trials.

## 6. Expected Runtime

| Experiment | Trials | Approximate Runtime |
|---|---:|---|
| Primary, Control, and OR variant | 18 | Approximately 1 hour |
| N1–N4 | 36 | Approximately 1.5–3 hours |
| Scaling | 18 | Approximately 2 hours |
| Full evaluation | 72 | Approximately 4.5–6 hours |

These estimates exclude initial environment setup and may vary across machines.

For a shorter verification procedure, run the unit tests and Primary prototype example described in the [Final Project README](../README.md).
