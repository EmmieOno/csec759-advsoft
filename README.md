# CSEC 759 — Advanced Software Security Analysis

Emmalee Carpenter — Fall 2026

## Final Project: Extending SQLiFuzz to Detect Boolean-Based SQL Injection

This project extends SQLiFuzz with paired Boolean tests and database-level SQL evidence to detect vulnerabilities that may not produce SQL syntax errors.

The evaluation compares the original SQLiFuzz configuration, the full prototype, and a response-only ablation. It examines detection effectiveness, false positives, regression behavior, request counts, runtime, and scalability.

**Start here: [Final Project Documentation](final/README.md)**

## Repository Organization

| Directory | Description |
|---|---|
| [Assignment1_Baseline](Assignment1_Baseline/) | Original artifact setup and baseline evaluation |
| [Assignment2_Failure](Assignment2_Failure/) | Investigation of the Boolean-based detection failure |
| [Assignment3_Tool](Assignment3_Tool/) | Prototype implementation, unit tests, and pilot evaluation |
| [final](final/) | Final evaluation, additional cases, scaling experiments, supporting evidence, and the final report + presentation |

## Upstream Artifact

- SQLiFuzz: https://github.com/websecfuzz/SQLiFuzz
- Baseline commit: `1b7e2ede42af8e2b9d6d1c44358851e9d4616db9`

## Reproduction

Installation instructions, implementation details, unit tests, reproduction commands, and mappings between reported results and experimental evidence are provided in the final project documentation.

## Contributions

This was a solo course project. Original and reused components, implementation contributions, and AI assistance are documented in the assignment and final project notes.
