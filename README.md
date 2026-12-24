# Reproduce the weighted IPGS result

MATLAB R2022b with Image Processing Toolbox. Run from this directory with the original study inputs available. Adjust the two paths if needed.

```matlab
ph_grad_results = reproduce('../Input_data/data','../lonlat.mat');
save('recomputed.mat','ph_grad_results');
```

The first argument contains diff/ and cc/ with the 83 file pairs in pairs.txt (big-endian complex float32 and real float32, respectively). The second contains lon and lat on the original 3279 × 3406 radar grid. These data are required and are excluded from this code archive.

The script retains the original coordinate ordering, circular shifts, step 1, coherence threshold 0.2, 7 × 7 median filter and clipping coefficient 5. It reproduces the mapped index only. On the study inputs the maximum absolute difference from the archived result was 6.84e-13.

Optional comparison with the original file:

```matlab
ref = load('../ph_grad_results.mat','ph_grad_results');
assert(max(abs(ph_grad_results(:)-ref.ph_grad_results(:))) < 1e-12)
```

Based on [WHU IPGS](https://github.com/whuinsar/IPGS), Zhang et al. (2024), [Improved phase gradient stacking for landslide detection](https://doi.org/10.1007/s10346-024-02263-3). The projection follows the llh2local convention credited to Peter Cervelli, Jessica Murray and Andy Hooper.
