function p = ipgs_parms_set()
% Edit these defaults or pass a modified structure to ipgs_processing_main.
root = fileparts(mfilename('fullpath'));
p.data = fullfile(root,'Input_data','data');
p.coordinates = ''; % empty uses data/lonlat.mat
p.output = fullfile(root,'Results'); % empty disables file output
p.method = 'joint'; % plain | coherence | distance | joint
p.step = 3;
p.threshold = 0.2;
p.window = [7 7];
p.clip = 5;
p.limits = [0.14 0.8];
p.range = [0.001 1];
p.gamma = 0.8;
p.grid = 'aligned'; % legacy only for historical reproduction
p.interferogram = '.diff.ml.sm';
p.coherence = '.ml.smcc';
p.manifest = ''; % optional two-column filename list (see pairs.txt)
end
