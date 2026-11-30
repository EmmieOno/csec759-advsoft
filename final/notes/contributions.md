# Contributions and Attribution

## Author

Emmalee Carpenter (eoc7219) — Solo Contributor

## Original Artifact

This project builds on SQLiFuzz at upstream commit `1b7e2ede42af8e2b9d6d1c44358851e9d4616db9`.

The original artifact provides:

- HTTP request handling and mutation.
- Web and database proxy infrastructure.
- Original SQL syntax-error detection.
- Scanner execution and result reporting.

DVWA provides the target application and built-in SQL injection cases.

## Project Contributions

The project extends the original artifact through:

- Paired Boolean probing for numeric parameters.
- HTTP response normalization and comparison.
- SQL literal and comment masking.
- Executable SQL and operand-position checking.
- Query-shape normalization and comparison.
- Database-informed Boolean confirmation logic.
- Configurable baseline, prototype, and ablation modes.
- Supporting experiment automation and unit tests.

I configured the experimental environment, selected and validated the evaluation cases, executed the experiments, collected and analyzed the evidence, and prepared the final report and presentation.

## Reused Components

Compatibility fixes, the reconstructed crawler helper, and development cases from earlier assignments are reused in the final implementation.

Tracked modifications relative to the original artifact are recorded in [sqlifuzz-runtime.patch](../../Assignment3_Tool/patches/sqlifuzz-runtime.patch).

The main Boolean probing implementation is available in [boolean_probe.py](../../Assignment3_Tool/scripts/boolean_probe.py).

## AI Assistance

AI-assisted implementation, scripting, and documentation contributions are described in [ai-use.md](ai-use.md) and the earlier assignment disclosures.
