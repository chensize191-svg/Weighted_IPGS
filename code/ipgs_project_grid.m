function [x,y] = ipgs_project_grid(lon,lat)
% Polyconic coordinates in metres, preserving radar pixel positions.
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
end
