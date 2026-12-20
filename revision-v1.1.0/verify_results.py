"""Audit the archived sequence-level STS results and timing tables (Python 3, NumPy, SciPy)."""
from pathlib import Path
from collections import defaultdict
import csv
import math
import numpy as np
from scipy.io import loadmat
from scipy.special import gammaincc

if not __debug__:
    raise RuntimeError("Run without -O to enable checks.")
base = Path(__file__).resolve().parent / "Revision_data"
nist = base / "NIST_1M_20261217"
timing = base / "Timing_20261217" / "03_Data" / "timing"


def rows(path):
    with path.open(encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


def check_run(run):
    folder = nist / run["group"]
    name = run["run"]
    tag = run["family"] if folder.name == "Primary_T_MT" else name
    records = [r for r in rows(folder / "03_subtests.csv") if r["family"] == tag]
    seq = rows(folder / f"05_{name}_pvalues.csv")
    assert len(seq) == int(run["N"]) == 1000 and len(records) == 188
    assert len({r["sequence"] for r in seq}) == 1000
    ok = [int(r["cycles_J"]) >= 500 for r in seq]
    assert sum(ok) == int(run["N_exc"])
    assert ok == [bool(int(r["eligible_excursions"])) for r in seq]
    by_test = defaultdict(list)
    for r in records:
        col = r["test"] + "_" + r["component"]
        if r["test"].startswith("RandomExcursions"):
            assert [s[col] != "NA" for s in seq] == ok
        # STS reads its six-decimal results as single precision before binning.
        v = np.array([s[col] for s in seq if s[col] != "NA"], dtype=np.float32).astype(float)
        n = len(v)
        passed = int(np.sum(v >= 0.01))
        assert (passed, n) == (int(r["passed"]), int(r["N"])), (name, col)
        assert abs(passed/n - float(r["proportion"])) < 1e-14
        hist = np.bincount(np.minimum((10*v).astype(int), 9), minlength=10)
        assert list(hist) == [int(r[f"C{i}"]) for i in range(1, 11)], (name, col)
        expected = n//10
        u = gammaincc(4.5, np.sum((hist-expected)**2/expected)/2)
        assert abs(u - float(r["p_U"])) < 2e-14, (name, col, u, r["p_U"])
        delta = 3*math.sqrt(0.0099*n)
        low, high = 0.99*n-delta, 0.99*n+delta
        for key, decision in [("uniformity", n >= 55 and u >= 1e-4),
                              ("STS", int(low) <= passed <= int(high)),
                              ("three_sigma", low <= passed <= high)]:
            assert r[key] == ("Pass" if decision else "Fail"), (name, col, key)
        by_test[r["test"]].append(r)
    assert len(by_test) == 15
    for key in ("uniformity", "STS", "three_sigma"):
        assert sum(r[key] == "Pass" for r in records) == int(run[key+"_passes"])
    return by_test


runs = rows(nist / "all_runs.csv")
assert len(runs) == 9
table = rows(nist / "Table_II.csv")
assert len(table) == 15
for run in runs:
    tests = check_run(run)
    if run["group"].startswith("Primary"):
        prefix = run["family"] + "_"
        for row, group in zip(table, tests.values()):
            assert any(r["component"] == row[prefix+"p_U_component"] and r["p_U"] == row[prefix+"min_p_U"] for r in group)
            assert len(group) == int(row["subtests"])
            for key in ["p_U", "proportion"]:
                assert min(float(r[key]) for r in group) == float(row[prefix+"min_"+key])
            assert any(r["passed"] == row[prefix+"passed"] and r["N"] == row[prefix+"N"]
                       and r["component"] == row[prefix+"proportion_component"] for r in group)
            for key in ["uniformity", "STS"]:
                assert int(row[prefix+key+"_passes"]) == sum(r[key] == "Pass" for r in group)
    print(run["group"], run["run"], *(run[k+"_passes"] for k in ["uniformity", "STS", "three_sigma"]))

series = defaultdict(dict)
for r in rows(timing / "Publication_figure_samples.csv"):
    key = (r["alpha_raw"], r["n_raw"], r["family"], r["stage"])
    series[key][int(r["repetition"])] = float(r["time_seconds"])
stats = rows(timing / "Publication_figure_statistics.csv")
assert len(stats) == len(series) == 336
for r in stats:
    cfg = (r["alpha_raw"], r["n_raw"], r["family"])
    values = series[cfg + (r["stage"],)]
    assert len(values) == 100
    if r["stage"] == "Stream total":
        for i, t in values.items():
            pair = sum(series[cfg+(s,)][i] for s in ["Mask preparation", "Online read + XOR"])
            assert math.isclose(t, pair, rel_tol=1e-12, abs_tol=1e-13)
    q = np.quantile(list(values.values()), [0.25, 0.5, 0.75])
    np.testing.assert_allclose(q, [float(r[k]) for k in ("q25", "median", "q75")],
                               rtol=1e-12, atol=1e-13)
for mode, names in [("Block", {"Block": "T_samples"}),
                    ("Stream", {"Mask preparation": "Tmask_samples",
                                "Online read + XOR": "Txor_samples", "Stream total": "Ttotal_samples"})]:
    mat = loadmat(timing / f"{mode}_Runtime_3Algo_alpha_rawdata.mat", simplify_cells=True)
    for a, n, j in np.ndindex(len(mat["alphaList"]), len(mat["nList"]), len(mat["algNames"])):
        family = str(mat["algNames"][j]).replace("Hayashi", "Modified Toeplitz")
        for label, variable in names.items():
            samples = series[str(mat["alphaList"][a]), str(mat["nList"][n]), family, label]
            np.testing.assert_allclose([samples[i] for i in range(1, 101)], mat[variable][a, n, j],
                                       rtol=1e-12, atol=1e-13)
print("Verified 1692 subtest records, 45 Table II entries, 8400 paired sums and 336 timing summaries.")
