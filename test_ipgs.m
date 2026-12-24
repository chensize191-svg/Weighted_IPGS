function test_ipgs()
% Regression checks on non-square synthetic grids. No study data needed.
[joint,folder] = demo_ipgs();
p = joint.options;
name = fullfile(p.output,'joint_step3');
a = load(fullfile(name,'ph_grad_results.mat'));
assert(isequal(a.ph_grad_results,joint.ph_grad_results));
assert(isfile(fullfile(name,'ph_grad_step_3.mat')));
assert(isfile(fullfile(name,'ph_grad_results.png')));
assert(all(isfinite(joint.ph_grad_results(:))) && max(joint.rms(:))>0);
assert(all(joint.stack{1}(:,1:8)==0,'all'));
ipgs_map(joint,[0.0001 0.0001]);
m = load(fullfile(name,'ph_grad_map.mat'));
assert(m.lat(1)>m.lat(end) && m.lon(1)<m.lon(end));
assert(abs(m.index(32,48)-joint.ph_grad_results(32,48))<1e-8);
assert(isfile(fullfile(name,'ph_grad_map.kml')));
p.output = '';
% Each equatorial point should retain its original row and column.
lon = reshape(1:35,5,7)*0.001;
[x,y] = ipgs_project_grid(lon,zeros(size(lon)));
expected = 6378137*(lon-lon(1))*pi/180;
assert(max(abs(x-expected),[],'all')<1e-8 && all(y(:)==0));
assert(isequal(joint.pairs,{'20200101_20200113','20200113_20200125'}));
p.method = 'coherence';
cc = ipgs_processing_main(p);
movefile(fullfile(folder,'cc'),fullfile(folder,'hidden'));
p.method = 'plain';
plain = ipgs_processing_main(p);
assert(abs(plain.stack{1}(1,12)-0.36)<1e-3);
p.method = 'distance';
dist = ipgs_processing_main(p);
for k = 1:4
    err = dist.stack{k}.*cc.stack{k}-joint.stack{k}.*plain.stack{k};
    assert(max(abs(err(:)))<1e-10);
end
movefile(fullfile(folder,'hidden'),fullfile(folder,'cc'));
p.method = 'joint';
p.step = 1;
p.window = [3 5];
p.threshold = 0.99;
masked = ipgs_processing_main(p);
assert(all(masked.rms(:)==0));
movefile(fullfile(folder,'cc','20200101_20200113.smcc'),fullfile(folder,'cc','20200101_20200114.smcc'));
try
    ipgs_processing_main(p);
    error('Unmatched dates accepted');
catch err
    assert(strcmp(err.identifier,'IPGS:Mismatch'));
end
check_lookup(folder);
disp('All IPGS tests passed');
end

function check_lookup(folder)
% Affine lookup with a one-pixel margin around the output grid.
fid = fopen(fullfile(folder,'sample.dem_par'),'w');
fprintf(fid,'width: 9\nnlines: 7\ncorner_lon: 110\ncorner_lat: 30\npost_lon: 0.001\npost_lat: -0.002\n');
fclose(fid);
fid = fopen(fullfile(folder,'rmli.par'),'w');
fprintf(fid,'range_samples: 7\nazimuth_lines: 5\n');
fclose(fid);
[x,y] = meshgrid(-1:7,-1:5);
fid = fopen(fullfile(folder,'sample.lt_fine'),'w','ieee-be');
fwrite(fid,[reshape(x.',1,[]);reshape(y.',1,[])],'float32');
fclose(fid);
[lon,lat] = ipgs_get_lonlat(folder);
assert(isequal(size(lon),[5 7]));
assert(max(abs(lon-(110+0.001*(1:7))),[],'all')<1e-10);
assert(max(abs(lat-(30-0.002*(1:5)')),[],'all')<1e-10);
end
