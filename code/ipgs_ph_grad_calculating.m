function total = ipgs_ph_grad_calculating(p,pairs,sz,offset,weights,useCC)
% Accumulate signed wrapped differences before spatial filtering.
total = repmat({zeros(sz)},1,4);
for i = 1:numel(pairs)
    fprintf('%d/%d %s\n',i,numel(pairs),pairs{i});
    z = ipgs_read_grid(fullfile(p.data,'diff',[pairs{i} p.interferogram]),sz,2);
    if useCC
        c = ipgs_read_grid(fullfile(p.data,'cc',[pairs{i} p.coherence]),sz,1);
        assert(all(c(:)>=0 & c(:)<=1),'Coherence outside [0,1]');
    end
    for k = 1:4
        d = offset(k,:);
        a = angle(circshift(z,d).*conj(circshift(z,-d)));
        if ~isempty(weights{k}), a = a.*weights{k}; end
        if useCC
            u = circshift(c,d);
            v = circshift(c,-d);
            a = a.*((u+v)/2);
            a(~(c>p.threshold & u>p.threshold & v>p.threshold)) = 0;
        end
        assert(all(isfinite(a(:))),'Invalid distance at retained sample');
        total{k} = total{k}+a;
    end
end
end
