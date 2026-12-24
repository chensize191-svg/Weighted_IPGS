# Weighted IPGS

[中文使用说明](README_zh.md)

MATLAB software for four-direction phase gradient stacking of wrapped InSAR interferograms. The workflow follows [WHU IPGS](https://github.com/whuinsar/IPGS). A single parameter selects the original unweighted calculation or adds coherence weighting, distance normalization, or both.

## Quick start

Use MATLAB with Image Processing Toolbox (tested on R2022b, Linux). Open the repository root as the current directory. No study data or external executables are needed for the demo.

```matlab
[r,folder] = demo_ipgs();
imagesc(r.ph_grad_results); axis image; colorbar
test_ipgs
```

The demo creates two synthetic 64 × 96 pairs and a coordinate grid in a temporary folder. See [validation notes](VALIDATION.md). Tests also check pair matching, directional weights, grid ordering and geographic output.

## File structure

| Entry | Role |
| --- | --- |
| ipgs_parms_set.m | Input paths, method, filter and display settings |
| ipgs_processing_main.m | Processing entry point |
| code/ipgs_get_lonlat.m | Optional GAMMA lookup interpolation |
| code/ipgs_pairs.m, ipgs_index_files.m, ipgs_read_grid.m | Date matching and binary input |
| code/ipgs_project_grid.m, ipgs_distance.m | Horizontal projection and four distance grids |
| code/ipgs_ph_grad_calculating.m | Signed phase differences and weighted accumulation |
| code/ipgs_filter.m, ipgs_save.m, ipgs_output_folder.m | Spatial filtering, RMS and output |
| code/ipgs_map.m | Optional geographic PNG and KML overlay |
| reproduce.m, pairs.txt | Historical 83-pair configuration |

## Input data

Use one co-registered radar grid per run, with azimuth rows and range columns.

```text
Input_data/data/
  lonlat.mat
  diff/20240102_20240114.diff.ml.sm
  cc/20240102_20240114.ml.smcc
```

- Supply numeric longitude and latitude matrices named `lon` and `lat` in degrees. The software infers raster dimensions from their common size. Distance modes require finite coordinates with positive endpoint separations for accepted samples.
- Interferograms use headerless big-endian float32, row-major, with alternating real and imaginary components. Coherence files use one big-endian float32 value in [0,1] per pixel. All samples must be finite. A complex zero is not automatically masked.
- Set file suffixes in the parameters. The part before the suffix must be YYYYMMDD_YYYYMMDD. Modes using coherence require matching pairs. By default all matching dates are summed. To select pairs in a given order, set p.manifest to a two-column filename list like pairs.txt.
- If lonlat.mat is unavailable, the optional example below assumes a geographic DEM parameter file (*.dem_par), rmli.par (or a single *rmli*.par), and one big-endian complex *lt_fine lookup with zero-based range and azimuth indices. A (0,0) lookup is treated as nodata. Inspect coverage before saving. Crop all rasters consistently if coverage is incomplete.

```matlab
addpath code
p = ipgs_parms_set();
[lon,lat] = ipgs_get_lonlat(p.data);
assert(all(isfinite(lon(:))) && all(isfinite(lat(:))))
save(fullfile(p.data,'lonlat.mat'),'lon','lat')
```

## Processing

Edit ipgs_parms_set.m and run ipgs_processing_main, or override individual parameters as follows.

```matlab
p = ipgs_parms_set();
p.method = 'joint';
p.step = 3;
p.threshold = 0.2;
p.window = [7 7];
r = ipgs_processing_main(p);
% Optional geographic quick look, longitude and latitude increments in degrees
ipgs_map(r,[0.0001 0.0001]);
```

| p.method | Contribution per interferogram | CC files |
| --- | --- | --- |
| plain | Signed wrapped phase difference | No |
| coherence | Difference times the mean of the endpoint coherences | Yes |
| distance | Difference divided by horizontal endpoint distance in km | No |
| joint (default) | Coherence-weighted difference divided by distance in km | Yes |

For each direction the first endpoint uses MATLAB circshift offsets [0,−s], [−s,0], [−s,s], [s,s] in stack order. The opposite endpoint uses the negative offset. The signed principal angle comes from the first complex sample times the conjugate of the opposite sample. Circular shifts connect opposite borders. Interpret edges and phase changes exceeding the principal interval with care.

Both coherence modes require the center and both endpoints to exceed the threshold. Rejected samples contribute zero. The algorithm sums contributions without dividing by pair count or weight sum. It applies a zero-padded median filter to each directional sum and computes the RMS of the four filtered grids.

The default aligned grid keeps each horizontal coordinate at its radar pixel. The legacy setting preserves the archive's transpose and reshape, which can change the distance assigned to a pixel. Use legacy only to reproduce historical results. Both use the archived polyconic projection constants and first-pixel origin.

## Outputs

Results are written under Results/METHOD_GRID_stepN. Repeating the same method, grid and step replaces those files. Change p.output to keep separate runs, or set it to '' to skip disk output.

- ph_grad_step_N.mat contains the four unfiltered sums, also available in r.stack as four cells.
- ph_grad_results.mat contains the unclipped rmsGrid (r.rms), mapped ph_grad_results, pair IDs and configuration. RMS units are rad for plain/coherence and rad/km for distance/joint.
- ph_grad_results.png is a radar-grid preview. The mapping clips RMS at p.clip × (mean + 3 × sample standard deviation), with p.clip = 5, then applies mat2gray and imadjust with input [0.14, 0.8], output [0.001, 1] and gamma 0.8. The result is a scene-relative index.
- ipgs_map creates ph_grad_map.mat, a north-up PNG and a KML GroundOverlay. Keep the PNG beside the KML. Linear interpolation can fill internal gaps. Use this overlay for visualization only. No GMT installation is required.

## Historical reproduction

The two-argument interface uses the 83 pairs in pairs.txt (2024), step 1, legacy coordinate ordering, joint weighting and a 7 × 7 median filter. Original 3279 × 3406 rasters, coordinates and reference results are external to this repository.

```matlab
ph_grad_results = reproduce('../Input_data/data','../lonlat.mat');
ref = load('../ph_grad_results.mat','ph_grad_results');
assert(max(abs(ph_grad_results(:)-ref.ph_grad_results(:))) < 1e-12)
```

## Acknowledgments and citation

The baseline method and workflow follow [WHU InSAR IPGS](https://github.com/whuinsar/IPGS), developed by Dongxiao Zhang with guidance and modifications by Jie Dong and Lu Zhang. Please cite Dongxiao Zhang, Lu Zhang, Jie Dong, Yian Wang, Chengsheng Yang and Mingsheng Liao (2024), [Improved phase gradient stacking for landslide detection](https://doi.org/10.1007/s10346-024-02263-3), *Landslides*. The projection follows the llh2local convention credited to Peter Cervelli, Jessica Murray and Andy Hooper.
