function ph_grad_results = reproduce(data,coordinates)
% Historical 83-pair configuration. No files are written.
p = ipgs_parms_set();
p.data = data;
p.coordinates = coordinates;
p.output = '';
p.manifest = fullfile(fileparts(mfilename('fullpath')),'pairs.txt');
p.step = 1;
p.grid = 'legacy';
p.method = 'joint';
p.clip = 5;
p.threshold = 0.2;
p.window = [7 7];
p.limits = [0.14 0.8];
p.range = [0.001 1];
p.gamma = 0.8;
p.interferogram = '.diff.ml.sm';
p.coherence = '.ml.smcc';
result = ipgs_processing_main(p);
ph_grad_results = result.ph_grad_results;
end
