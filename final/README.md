# Final Project — Extending SQLiFuzz to Detect Boolean-Based SQL Injection

Emmalee Carpenter (eoc7219) — Solo Contributor  
CSEC 759 — Advanced Software Security Analysis  
Fall 2026

## Project Overview

This project extends SQLiFuzz with paired Boolean tests and a SQL-structure check to detect vulnerabilities that do not produce SQL syntax errors. The extension combines repeatable HTTP response differences with database-proxy evidence while preserving the original syntax-error detection.

The final evaluation compares the original SQLiFuzz configuration, the full prototype, and a response-only ablation across seven evaluation cases and three scaling workload sizes.

## Upstream Artifact

- SQLiFuzz: https://github.com/websecfuzz/SQLiFuzz
- Baseline commit: `1b7e2ede42af8e2b9d6d1c44358851e9d4616db9`
- Original paper: https://doi.org/10.1145/3808149

## Implementation

The final project reuses the implementation developed in Assignment 3.

| File | Description |
|---|---|
| [boolean_probe.py](../Assignment3_Tool/scripts/boolean_probe.py) | Boolean probes, response normalization, SQL evidence checks, and confirmation logic |
| [boolean_probe_OR.py](../Assignment3_Tool/src/boolean_probe_OR.py) | OR variant of the Boolean probing helper |
| [SQLIFuzz.py](../Assignment3_Tool/src/SQLIFuzz.py) | Integration of Boolean probing into SQLiFuzz |
| [sqlifuzz-runtime.patch](../Assignment3_Tool/patches/sqlifuzz-runtime.patch) | Modifications relative to the original artifact |
| [test_boolean_probe.py](../Assignment3_Tool/scripts/test_boolean_probe.py) | Unit tests for the Boolean probing helper |
| [scripts/](../Assignment3_Tool/scripts/) | Experiment execution and result summarization scripts |

Additional details about inherited code, modifications, and individual contributions are available in [notes/contributions.md](notes/contributions.md).

## Environment

The recorded Assignment 3 environment used:

| Component | Version or Configuration |
|---|---|
| Operating system | Ubuntu 24.04.5 LTS |
| Virtual machine | VMware Workstation, 4 vCPUs, 8 GB RAM |
| Python | 3.12.3 |
| mitmproxy | 11.0.2 |
| Playwright | 1.45.1 |
| Chromium | 127.0.6533.17 |
| Docker | 29.8.0 |
| Docker Compose | v5.5.1 |

Detailed environment records and dependencies are available in [Assignment3_Tool/environment/](../Assignment3_Tool/environment/).

The final experiments use the existing DVWA and database-proxy environment established during the earlier assignments.

## Setup

Follow the installation and environment setup instructions in the [Assignment 3 README](../Assignment3_Tool/README.md), including:

1. Clone SQLiFuzz and check out the recorded baseline commit.
2. Apply ```sqlifuzz-final-runtime.patch``` instead of the Assignment 3 runtime patch if testing scaling. Apply Assignment3's patch if only running the short runnable example below.
3. Install the supplied crawler helper and Boolean probing helper.
4. Install the recorded Python dependencies and Playwright Chromium.
5. Configure and launch the local DVWA and database-proxy containers.
  - Copy ```Assignment1_Baseline/scripts/docker-compose.yaml``` to ```SQLiFuzz/WUT/dvwa/docker-compose.yaml```
  - Copy ```Assignment1_Baseline/scripts/config.inc.php``` to ```SQLiFuzz/WUT/dvwa/config/```
7. Deploy the Assignment 3 PHP cases.

Set the project paths:

```bash
export PROJECT_DIR="$HOME/csec759-advsoft"
export A3_DIR="$PROJECT_DIR/Assignment3_Tool"
export FINAL_DIR="$PROJECT_DIR/final"
```

Deploy the additional final evaluation cases:

```bash
for page in "$FINAL_DIR"/cases/*.php; do sudo docker cp "$page" "dvwa:/var/www/html/$(basename "$page")"; done
```

Deploy the scaling cases:

```bash
for page in "$FINAL_DIR"/scaling_cases/*.php; do sudo docker cp "$page" "dvwa:/var/www/html/$(basename "$page")"; done
```

N3 and N4 use the built-in DVWA SQL injection page at Medium and Impossible security, respectively.

## Unit Tests

The unit tests require only Python and the standard library. The DVWA environment does not need to be running.

From the project repository:

```bash
python3 Assignment3_Tool/scripts/test_boolean_probe.py
```

Expected output:

```text
13 passed
```

The tests cover SQL literal and comment masking, numeric parameter selection, query-shape comparison, response normalization, confirmation logic, and response-only ablation behavior.

The original test output is preserved in [results_of_tests.txt](../Assignment3_Tool/tests/results_of_tests.txt).

## Short Runnable Example

*Runtime checkout paths in the reproduction instructions should be adjusted to match the local installation.
Complete the environment setup and export the required environment variables:

```bash
export WUT_NAME=dvwa
export HOST_NAME="$(hostname)"
export DVWA_USER=admin
export DVWA_PASS=password
```

From the configured SQLiFuzz runtime checkout:

```mkdir -p "$HOME/SQLiFuzz/final_result/FR"```

```bash
cd "$HOME/SQLiFuzz" && cp "$A3_DIR/scripts/boolean_probe.py" sqlifuzz/boolean_probe.py && RAW_DIR="$FINAL_DIR/raw_smoke" bash "$A3_DIR/scripts/run_trial.sh" a2_filtered.php primary_case prototype 1 1 1
```

The short runnable example was successfully tested using a fresh repository checkout. See [Reproduction Verification](notes/verification.md) for details.

### Expected Output

```text
FOUND SQLi (boolean pair)!
BOOLEAN_PAIR
```

The true and false probes should produce responses containing `ROWS=1` and `ROWS=0`, respectively.

The first reproduction run is saved under:

```text
final/raw_smoke/primary_case/prototype_run1/
```

Check `terminal.log`, `mysql_proxy_slice.log`, `meta.txt`, and `final_result/` for supporting evidence.

Expected runtime: approximately 2–5 minutes, including the scanner's idle shutdown delay.

## Experimental Configurations

| Configuration | `SQLIFUZZ_BOOLEAN` | `SQLIFUZZ_REQUIRE_STRUCTURE` |
|---|---:|---:|
| Baseline | 0 | 1 (unused) |
| Prototype | 1 | 1 |
| Response-only ablation | 1 | 0 |

The individual-case experiments used seeds 1, 2, and 3 with a concurrency limit of 10. The scaling experiments used a concurrency limit of one and a 900-second time limit.

Instructions for selecting the AND and OR helpers are available in [PROBE_CONFIGURATIONS.md](../Assignment3_Tool/scripts/PROBE_CONFIGURATIONS.md).

## Full Reproduction

The final evaluation consists of:

- 18 Primary, Control, and OR variant trials.
- 36 additional N1–N4 trials.
- 18 scaling trials.

**Total: 72 experimental trials.**

Detailed commands, configurations, and reproduction procedures are available in [notes/reproduction.md](notes/reproduction.md).

New reproduction runs should use separate output directories to preserve the original experimental evidence.

## Results and Supporting Evidence

| Report Result | Supporting Files |
|---|---|
| Evaluation cases | [A3 cases](../Assignment3_Tool/cases/), [Final cases](cases/) |
| Ground-truth validation | [notes/](notes/) |
| Primary, Control, and OR results | [A3 results_table.csv](../Assignment3_Tool/derived/results_table.csv) |
| N1–N4 results | [all_trials_current.csv](derived/all_trials_current.csv) |
| Individual-case cost measurements | A3 and final individual-case result tables |
| Scaling runtime | [scaling_results.csv](derived/scaling_results.csv) |
| Scaling endpoint coverage | [Scaling raw records](raw/) |
| Worked example | [Primary prototype trial, seed 2](../Assignment3_Tool/raw/primary_case/prototype_run2/) |

Raw trial directories contain terminal logs, browser-driver logs, SQL proxy records, scanner reports, and metadata identifying the configurations, seeds, exit statuses, and source hashes.

## Contributions and AI Use

This project was completed by a solo contributor using the original SQLiFuzz artifact and DVWA.

- [Contributions and Attribution](notes/contributions.md)
- [Final Project AI Use Disclosure](notes/ai-use.md)
- [Assignment 3 AI Use Disclosure](../Assignment3_Tool/notes/ai-use.md)

## Final Materials

- [Final Report](Final_Report.pdf)
- [Final Presentation](Final_Presentation.pdf)
- [Raw Experimental Results](raw/)
- [Derived Results](derived/)
