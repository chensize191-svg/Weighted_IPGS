function weights = ipgs_distance(g,offset,mode)
% Inverse horizontal endpoint distance in km, constant across acquisitions.
[x,y] = ipgs_project_grid(double(g.lon),double(g.lat),mode);
weights = cell(1,4);
for k = 1:4
    d = offset(k,:);
    dx = circshift(x,d)-circshift(x,-d);
    dy = circshift(y,d)-circshift(y,-d);
    weights{k} = 1000./sqrt(dx.^2+dy.^2);
end
end
