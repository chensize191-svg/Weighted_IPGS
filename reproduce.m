function ph_grad_results = reproduce(data,coordinates)
% Recompute the 83-pair weighted stack on the original radar grid.
files = readcell(fullfile(fileparts(mfilename('fullpath')),'pairs.txt'),'Delimiter',' ');
g = load(coordinates,'lon','lat');
sz = [3279 3406];
assert(isequal(size(g.lon),sz,size(g.lat)));
[x,y] = project_grid(double(g.lon),double(g.lat));
shifts = [0 -1;-1 0;-1 1;1 1];
for k = 1:4
    d = shifts(k,:);
    dx = circshift(x,d)-circshift(x,-d);
    dy = circshift(y,d)-circshift(y,-d);
    weight{k} = 1000./sqrt(dx.^2+dy.^2);
    total{k} = zeros(sz);
end
clear x y dx dy g
for i = 1:size(files,1)
    fprintf('%d/%d %s\n',i,size(files,1),files{i,1});
    z = read_grid(fullfile(data,'diff',files{i,1}),sz,2);
    c = read_grid(fullfile(data,'cc',files{i,2}),sz,1);
    for k = 1:4
        d = shifts(k,:);
        u = circshift(c,d);
        v = circshift(c,-d);
        a = angle(circshift(z,d).*conj(circshift(z,-d)));
        a = a.*weight{k}.*((u+v)/2);
        a(~(c>0.2 & u>0.2 & v>0.2)) = 0;
        total{k} = total{k}+a;
    end
end
energy = zeros(sz);
for k = 1:4
    energy = energy+medfilt2(total{k},[7 7]).^2;
end
r = sqrt(energy/4);
cap = 5*(mean(r(:))+3*std(r(:)));
r(r>cap) = cap;
ph_grad_results = imadjust(mat2gray(r),[0.14 0.8],[0.001 1],0.8);
end

function a = read_grid(file,sz,channels)
fid = fopen(file,'r','ieee-be');
assert(fid>=0,'Cannot open %s',file);
guard = onCleanup(@()fclose(fid));
data = fread(fid,prod(sz)*channels,'float32');
assert(numel(data)==prod(sz)*channels && isempty(fread(fid,1,'uint8')),'Wrong byte count in %s',file);
assert(all(isfinite(data)),'Nonfinite data in %s',file);
if channels==2
    data = complex(data(1:2:end),data(2:2:end));
end
a = reshape(data,fliplr(sz)).';
end

function [x,y] = project_grid(lon,lat)
% Polyconic coordinates in metres. Preserve the archive's eccentricity.
assert(all(isfinite(lon(:))) && all(abs(lat(:))<=90),'Invalid coordinates');
phi = lat*pi/180;
lambda = lon*pi/180;
q = 0.08209443794970^2;
r = 6378137;
b = [1-q/4-3*q^2/64-5*q^3/256, -3*q/8-3*q^2/32-45*q^3/1024,...
     15*q^2/256+45*q^3/1024, -35*q^3/3072];
arc = r*(b(1)*phi+b(2)*sin(2*phi)+b(3)*sin(4*phi)+b(4)*sin(6*phi));
dl = lambda-lambda(1);
theta = dl.*sin(phi);
rho = r*cot(phi)./sqrt(1-q*sin(phi).^2);
x = rho.*sin(theta);
y = arc-arc(1)+rho.*(1-cos(theta));
x(phi==0) = r*dl(phi==0);
y(phi==0) = -arc(1);
% Retain the original coordinate ordering for numerical reproducibility.
x = reshape(x.',size(lat));
y = reshape(y.',size(lat));
end
