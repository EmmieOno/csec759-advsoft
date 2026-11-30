# Reproduction Verification

## Clean-Checkout Verification

I cloned the submitted repository into a separate verification directory and configured a new SQLiFuzz checkout using the documented setup instructions.

The short runnable example provided in the final README was executed against the Primary case (`a2_filtered.php`).

## Smoke Test Results

The prototype successfully produced a `BOOLEAN_PAIR` finding. The final scanner output contained the paired Boolean probes, corresponding SQL queries, and evidence that the probes appeared in unquoted SQL.

The expected detection behavior was reproduced. However, the fuzzed-request count differed from the original experimental trials. Therefore, this smoke test verifies the central detection mechanism rather than exact reproduction of the original performance measurements.

## Scope of Verification

The full experimental campaign of 72 trials was not rerun during final submission verification. Instructions for reproducing these experiments are provided in [reproduction.md](reproduction.md).

The original raw experimental records and derived measurements are preserved in the repository.

- [Final Project README](../README.md)
- [Original Assignment 3 Evidence](../../Assignment3_Tool/raw/)
- [Final Experimental Evidence](../raw/)
- [Derived Results](../derived/)
