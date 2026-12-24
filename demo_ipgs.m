function [out,folder] = demo_ipgs()
% Create two reproducible synthetic pairs in a fresh temporary directory.
folder = tempname;
mkdir(folder);
mkdir(folder,'diff');
mkdir(folder,'cc');
[col,row] = meshgrid(1:96,1:64);
lon = 110+col*0.0001;
lat = 30-row*0.0001;
save(fullfile(folder,'lonlat.mat'),'lon','lat');
names = {'20200101_20200113','20200113_20200125'};
for t = 1:2
    phase = t*(0.02*col+1.2*exp(-((col-48).^2+(row-32).^2)/200));
    c = 0.6+0.1*t+0.1*cos(row/4);
    c(:,1:8) = 0.1;
    z = exp(1i*phase);
    write_file(fullfile(folder,'cc',[names{t} '.smcc']),c.');
    write_file(fullfile(folder,'diff',[names{t} '.diff.sm']),...
        [reshape(real(z.'),1,[]);reshape(imag(z.'),1,[])]);
end
p = ipgs_parms_set();
p.data = folder;
p.output = fullfile(folder,'Results');
p.interferogram = '.diff.sm';
p.coherence = '.smcc';
p.method = 'joint';
p.grid = 'aligned';
out = ipgs_processing_main(p);
end

function write_file(file,values)
fid = fopen(file,'w','ieee-be');
guard = onCleanup(@()fclose(fid));
assert(fwrite(fid,values,'float32')==numel(values));
end
