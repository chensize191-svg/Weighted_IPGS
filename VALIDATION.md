# Validation

Tests were run with MATLAB R2022b on Linux. The synthetic checks can be repeated with `test_ipgs` in the repository root.

| Check | Inputs and criterion | Result |
| --- | --- | --- |
| Synthetic signal | Two pairs on a 64 × 96 grid, analytic phase ramp and low-coherence strip | Passed |
| Method consistency | All four modes, with CC files removed for plain and distance modes | Passed |
| Grid handling | Non-square grid, legacy versus aligned, affine GAMMA lookup | Passed |
| File and map output | Reload MAT, check north-up geographic grid, KML and PNG | Passed |
| Pair selection | Rename a coherence file to an unmatched pair | Rejected |
| Historical regression | 83 pairs in pairs.txt, 3279 × 3406 grid, archived lonlat.mat | Maximum absolute index difference 6.84 × 10⁻¹³ |
| Real-data subset | First three listed pairs, rows 1401–1656 and columns 1551–1934, aligned grid, step 3 | Finite RMS in all modes, geographic overlay exported |

The historical regression compares the mapped index with the archived ph_grad_results.mat using the two-argument reproduce function. The original inputs and reference data are required for this check. It tests numerical reproducibility of the archived configuration. It does not establish that the legacy coordinate ordering is appropriate for other analyses.

For the optional lookup conversion, each radar tile uses nearby lookup samples with a 16-pixel margin. Linear interpolation outside local coverage returns NaN. Inspect the grid before use. The 83-pair regression uses supplied coordinates and does not depend on this optional conversion.

A full 10187 × 7382 GAMMA lookup produced 11,168,274 finite coordinate pairs on a 3279 × 3406 radar grid. Relative to the supplied lonlat.mat, the median horizontal offset was zero. Only the first pixel (row 1, column 1) differed by more than 1 m (approximately 151 km). This is the zero-based origin where valid (0,0) samples and the lookup nodata convention can conflict. The comparison does not establish ground truth at that pixel. Inspect the origin before using regenerated coordinates, particularly since it sets the projection origin. Use the archived coordinates for historical comparisons.

The full lookup run logged a memory allocator diagnostic on the test machine. MATLAB completed all rows, saved the grids and exited successfully. A separate MATLAB process reopened the grids for the comparison above. The source of the diagnostic remains unresolved.
