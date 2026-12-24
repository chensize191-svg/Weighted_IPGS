function ipgs_map(result,spacing)
% Export a north-up geographic quick look. spacing = [dlon dlat] in degrees.
validateattributes(spacing,{'numeric'},{'size',[1 2],'positive','finite'});
p = result.options;
assert(~isempty(p.output),'Set an output directory before mapping');
g = load(p.coordinates,'lon','lat');
z = result.ph_grad_results;
ok = isfinite(g.lon) & isfinite(g.lat) & isfinite(z);
x = double(g.lon(ok)); y = double(g.lat(ok));
assert(~isempty(x) && (max(x)-min(x))<180 && all(abs(y)<=90),'Check geographic coordinates');
nx = ceil((max(x)-min(x))/spacing(1))+1;
ny = ceil((max(y)-min(y))/spacing(2))+1;
assert(nx>1 && ny>1 && nx*ny<5e7,'Invalid grid or too many output pixels');
lon = min(x)+(0:nx-1)*spacing(1);
lat = max(y)-(0:ny-1)*spacing(2);
F = scatteredInterpolant(x,y,z(ok),'linear','none');
index = F({lon,lat}).';
folder = ipgs_output_folder(p);
save(fullfile(folder,'ph_grad_map.mat'),'lon','lat','index','-v7.3');
alpha = double(isfinite(index));
index(~isfinite(index)) = 0;
rgb = ind2rgb(uint8(round(255*index)),parula(256));
imwrite(rgb,fullfile(folder,'ph_grad_map.png'),'Alpha',alpha);
fid = fopen(fullfile(folder,'ph_grad_map.kml'),'w');
assert(fid>=0,'Cannot create KML');
guard = onCleanup(@()fclose(fid));
fprintf(fid,['<?xml version="1.0" encoding="UTF-8"?>\n' ...
    '<kml xmlns="http://www.opengis.net/kml/2.2"><GroundOverlay>' ...
    '<name>Weighted IPGS</name><Icon><href>ph_grad_map.png</href></Icon>' ...
    '<LatLonBox><north>%.12f</north><south>%.12f</south>' ...
    '<east>%.12f</east><west>%.12f</west></LatLonBox></GroundOverlay></kml>\n'], ...
    lat(1)+spacing(2)/2,lat(end)-spacing(2)/2,lon(end)+spacing(1)/2,lon(1)-spacing(1)/2);
end
