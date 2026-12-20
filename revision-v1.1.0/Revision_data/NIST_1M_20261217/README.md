# Table II and control data

The primary comparison uses the first million-bit stream run for each extractor. All runs use 1,000 separate sequences of 1,000,000 output bits. The assumed raw min-entropy rate is 0.8. Primary_T_MT contains Toeplitz and modified Toeplitz (the MATLAB tag Hayashi). Primary_Circulant contains circulant hashing. Controls_MT and Controls_Circulant contain three additional runs each.

## Reading the tables

* Table_II.csv lists all 15 tests. For each family, group the 188 rows of 03_subtests.csv by test. Find the minimum p_U and minimum passed/N separately. The two components are named in the CSV. Use the counts from the latter component. The manuscript gives six decimals for p_U and four for the proportion.
* all_runs.csv counts passing subtests for each of the nine runs. Each 01_summary.csv and 02_15tests.csv retains the original additional statistics. Table II uses the minimum proportion, distinct from the descriptive mean in 02_15tests.csv.
* 03_subtests.csv gives counts, ten-bin histograms and decisions. Component numbering in the length-nine template file starts at one. 04_flags.csv includes the optional strict proportion >0.98 check. This additional check is separate from the two interval rules used in Table II.
* 05_*_pvalues.csv preserves the sequence-level values. NA marks ineligible excursions. For each subtest, pool eligible observations across the batches within a single run. Primary Toeplitz and modified Toeplitz used ten batches of 100, and the other runs used twenty batches of 50. The STS 2.1.1 executable processed the bits in binary mode with default test parameters. The uniformity statistic uses ten bins with floor(N/10) expected observations in each bin, as in the archived implementation. The two-sided STS pass-count interval truncates both endpoints of 0.99 N ± 3 sqrt(0.0099 N). The alternative uses the real endpoints. Decisions precede rounding for display.

## Runs and input files

The three primary runs use the same rawdata5G segment. Within a run the structural seed is fixed and successive pad segments are disjoint. A changes only the structural seed. B changes only the pad segment. C replaces rawdata5G with rawdata1G and reuses the primary seed and pads for that extractor. The controls share inputs and are sensitivity checks. The B runs share 313,080 bytes of pad data in the half-open interval [100000000, 100313080) of randomdata5G. No control replaces a primary run.

inputs.csv identifies the binary inputs by byte count and SHA-256. parameters.csv records zero-based starting byte offsets, continuous bit lengths, exclusive end offsets, transforms, and output hashes. Read the low bit first within input bytes. STS receives the high bit first within output bytes. Pad and raw block boundaries can fall inside bytes. Each output occupies 125,000,000 bytes.

The four subdirectories contain the original MATLAB extract_batch.m routines. Their portable protocol.json copies retain the numerical configuration and source hashes without local machine paths. To regenerate a stream locally, use the matching subdirectory as the MATLAB working directory, place inputs matching inputs.csv in inputs/, create an empty outputs/ directory, and call extract_batch with a run name from parameters.csv, for example extract_batch('Toeplitz_80') in Primary_T_MT. The binary input and output streams and STS executable are external to this archive.
