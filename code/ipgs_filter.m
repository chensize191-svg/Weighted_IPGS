function [r,index] = ipgs_filter(total,p)
% Median filter each signed stack before the RMS and display transform.
energy = zeros(size(total{1}));
for k = 1:4
    energy = energy+medfilt2(total{k},p.window).^2;
end
r = sqrt(energy/4);
cap = p.clip*(mean(r(:))+3*std(r(:)));
index = imadjust(mat2gray(min(r,cap)),p.limits,p.range,p.gamma);
end
