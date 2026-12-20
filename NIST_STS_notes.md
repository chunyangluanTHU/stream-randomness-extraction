# NIST SP 800-22 tests for the original submission (v1.0.1)

The six files below belong to the [original archive](https://doi.org/10.5281/zenodo.20542218). The revised study uses 1,000 sequences per extractor. Its [test protocol](revision-v1.1.0/Revision_data/NIST_1M_20261217/README.md) and [Table II](revision-v1.1.0/Revision_data/NIST_1M_20261217/Table_II.csv) are stored separately.

## Software

```text
NIST Statistical Test Suite version: sts-2.1.1
Operating system used for tests: Windows
Command-line program: assess.exe
```

## Command

For all six extracted bitstreams, the following command was used:

```powershell
.\assess.exe 1000000
```

This sets the sequence length to:

```text
1,000,000 bits per sequence
```

## Input mode

The input files were tested in binary mode:

```text
[1] Binary - Each byte in data file contains 8 bits of data
```

## Test selection and parameters

All statistical tests were selected:

```text
Enter Choice: 1
```

Default test parameters were used:

```text
Select Test (0 to continue): 0
```

The default parameters include:

```text
Block Frequency Test - block length(M):         128
NonOverlapping Template Test - block length(m): 9
Overlapping Template Test - block length(m):    9
Approximate Entropy Test - block length(m):     10
Serial Test - block length(m):                  16
Linear Complexity Test - block length(M):       500
```

## Sequence partitions

### Entropy-rate setting: k/n = 0.5

The generated extracted-output length is:

```text
102400 blocks * 640 bits/block = 65,536,000 bits
```

The NIST test used:

```text
Number of sequences: 65
Sequence length:     1,000,000 bits
Tested bits:         65,000,000 bits
```

The remaining `536,000` bits were not used because the NIST test was run with complete `1,000,000`-bit sequences.

### Entropy-rate setting: k/n = 0.8

The generated extracted-output length is:

```text
102400 blocks * 1024 bits/block = 104,857,600 bits
```

The NIST test used:

```text
Number of sequences: 104
Sequence length:     1,000,000 bits
Tested bits:         104,000,000 bits
```

The remaining `857,600` bits were not used because the NIST test was run with complete `1,000,000`-bit sequences.

## Tested files

```text
nist_inputs/NIST_FinalRD_Toeplitz_alpha50.bin
nist_inputs/NIST_FinalRD_Circulant_alpha50.bin
nist_inputs/NIST_FinalRD_ModifiedToeplitz_alpha50.bin
nist_inputs/NIST_FinalRD_Toeplitz_alpha80.bin
nist_inputs/NIST_FinalRD_Circulant_alpha80.bin
nist_inputs/NIST_FinalRD_ModifiedToeplitz_alpha80.bin
```

## Output reports

The corresponding final NIST reports are provided in:

```text
nist_reports/Toeplitz_alpha50_finalAnalysisReport.txt
nist_reports/Circulant_alpha50_finalAnalysisReport.txt
nist_reports/ModifiedToeplitz_alpha50_finalAnalysisReport.txt
nist_reports/Toeplitz_alpha80_finalAnalysisReport.txt
nist_reports/Circulant_alpha80_finalAnalysisReport.txt
nist_reports/ModifiedToeplitz_alpha80_finalAnalysisReport.txt
```

## Pass proportions in the original reports

At `k/n = 0.8`, STS required at least 99 of 104 sequences to pass each nonoverlapping template. Two templates fell below that count. Template numbers start at 1 in the order of the archived reports.

| Extractor | Template | Passed | STS minimum |
|---|---:|---:|---:|
| [Toeplitz](nist_reports/Toeplitz_alpha80_finalAnalysisReport.txt#L85) | 70 | 98/104 | 99 |
| [Modified Toeplitz](nist_reports/ModifiedToeplitz_alpha80_finalAnalysisReport.txt#L94) | 79 | 97/104 | 99 |

The modified Toeplitz report headers use the original implementation name `Hayashi`. The archived reports are unchanged.
