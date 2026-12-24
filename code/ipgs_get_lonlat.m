function [lon,lat] = ipgs_get_lonlat(folder)
% Interpolate zero-based GAMMA range/azimuth lookup samples to radar pixels.
dem = fileread(unique_file(folder,'*.dem_par'));
par = fullfile(folder,'rmli.par');
if ~isfile(par), par = unique_file(folder,'*rmli*.par'); end
sar = fileread(par);
nx = parameter(dem,'width');
ny = parameter(dem,'nlines');
cols = parameter(sar,'range_samples');
rows = parameter(sar,'azimuth_lines');
fid = fopen(unique_file(folder,'*lt_fine'),'r','ieee-be');
assert(fid>=0,'Cannot open lookup table');
guard = onCleanup(@()fclose(fid));
lut = fread(fid,Inf,'*single');
assert(numel(lut)==2*nx*ny,'Lookup dimensions disagree with DEM');
lut = reshape(lut,2,[]);
% Bound triangulation memory on large DEMs. Work in radar tiles with a halo.
west = parameter(dem,'corner_lon');
north = parameter(dem,'corner_lat');
dx = parameter(dem,'post_lon');
dy = parameter(dem,'post_lat');
lon = nan(rows,cols);
lat = nan(rows,cols);
tile = 256;
halo = 16;
for r = 1:tile:rows
    rr = r:min(r+tile-1,rows);
    stripe = find(lut(2,:)>=rr(1)-1-halo & lut(2,:)<=rr(end)-1+halo);
    u = lut(1,stripe);
    v = lut(2,stripe);
    for c = 1:tile:cols
        cc = c:min(c+tile-1,cols);
        idx = stripe(u>=cc(1)-1-halo & u<=cc(end)-1+halo & (u~=0 | v~=0));
        if numel(idx)<3, continue; end
        x = double(lut(1,idx)).';
        y = double(lut(2,idx)).';
        [xx,yy] = meshgrid(cc-1,rr-1);
        F = scatteredInterpolant(x,y,west+mod(idx(:)-1,nx)*dx,'linear','none');
        lon(rr,cc) = F(xx,yy);
        if numel(F.Values)==numel(idx)
            F.Values = north+floor((idx(:)-1)/nx)*dy;
        else
            F = scatteredInterpolant(x,y,north+floor((idx(:)-1)/nx)*dy,'linear','none');
        end
        lat(rr,cc) = F(xx,yy);
    end
    fprintf('Lookup rows %d/%d\n',rr(end),rows);
end
if any(~isfinite(lon(:)) | ~isfinite(lat(:)))
    warning('Incomplete lookup coverage. Crop all grids consistently before joint processing.');
end
end

function file = unique_file(folder,pattern)
files = dir(fullfile(folder,pattern));
assert(numel(files)==1,'Expected exactly one %s file',pattern);
file = fullfile(folder,files.name);
end

function value = parameter(contents,key)
token = regexp(contents,['(?m)^\s*' key ':\s*(\S+)'],'tokens','once');
assert(~isempty(token),'Missing %s',key);
value = str2double(token{1});
assert(isfinite(value),'Invalid %s',key);
end
