# Stream randomness extraction against quantum side information

Numerical software and processed measurements for the revised study. The earlier calculations are archived separately at [Zenodo v1.0.1](https://doi.org/10.5281/zenodo.20542218).

## Check the published quantities

With Python 3, NumPy and SciPy installed, run `python verify_results.py` from this directory. No binary inputs are required. The script reads each sequence-level p value, verifies excursion eligibility, the ten bins, both passing-count intervals and uniformity decisions, and checks the two separate minima reported per test and extractor. It also checks the recorded MATLAB arrays against the sample CSV, adds the two paired stream times and checks medians and quartiles. The columns printed for each run are the group, run identifier, number of subtests passing uniformity, STS proportion and unrounded proportion, respectively. This checks the archived statistics. It does not generate new bitstreams or run the STS executable.

| Item | Location and interpretation |
|---|---|
| Figures 1 and 2 | Figures/ contains the two vector PDFs. Revision_data/Timing_20261217/03_Data/timing/ contains the sample records and summary statistics in seconds. |
| Table II | Revision_data/NIST_1M_20261217/Table_II.csv reports the minimum uniformity p value and the minimum passing proportion separately, including their component identifiers. |
| Table IV | Revision_data/Timing_20261217/03_Data/parameters/All_Dimensions_Parameters.csv includes the 14 timing lengths and the 1280-bit worked example. |
| Table V | Revision_data/NIST_1M_20261217/parameters.csv identifies the bit lengths, offsets and output digests. |
| Control runs | Revision_data/NIST_1M_20261217/all_runs.csv distinguishes the three primary runs from six matched controls. Each group includes its own experiment settings, MATLAB routine, subtest decisions and sequence-level values. |

## Interpretation

At the assumed raw entropy rate of 0.8, each of the three primary stream generators produced 1000 sequences of one million bits each. All 564 uniformity checks passed. The STS count interval and its unrounded counterpart each accepted 562 subtests. For nonoverlapping template 106 with circulant hashing and template 78 with modified Toeplitz hashing the count was 979/1000. The controls share input segments with the primary runs. They are reported separately. These tests characterize finite output sequences. They do not verify the entropy or independence assumptions.

## Reproduction and data access

See the two README files under Revision_data for MATLAB commands, timing conditions and STS settings. For new runs use a separate working directory. The binary files rawdata5G, rawdata1G and randomdata5G are identified in inputs.csv under NIST_1M_20261217. The paper attributes the experimental source to [Nie et al., Rev. Sci. Instrum. 86, 063105 (2015)](https://doi.org/10.1063/1.4922417). Obtain matching inputs from the source or contact the corresponding authors for access information. Compare their byte sizes and SHA-256 hashes before generating streams. Third-party inputs, generated binary streams and the STS executable are excluded. Each generator folder contains the protocol and hashes for its recorded run. Verify the output digests in parameters.csv before applying STS 2.1.1 with its stated parameters.

SHA256SUMS covers all other files in this archive. The timing measurements reflect one CPU and software environment. New timing measurements can differ.
