# Validation

Run `test_ipgs` from the repository root in MATLAB with Image Processing Toolbox.
The tests create temporary synthetic inputs and require no external datasets.

- Check automatic date matching and rejection of unmatched coherence files.
- Check the phase ramp, low-coherence strip and all four weighting methods.
- Verify pixel positions on a non-square grid and interpolate an affine GAMMA lookup.
- Reload MAT outputs and verify the geographic grid orientation and KML output.

For real data, verify coordinate coverage and the projection origin before processing.
The optional lookup converter treats (0,0) as nodata, which can conflict with
a valid zero-based origin. It uses 256-pixel tiles with a 16-pixel margin.
Check for NaNs around coverage gaps. A large lookup previously completed with
a memory allocator diagnostic on the test machine. Its cause remains unresolved.
