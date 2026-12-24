function ids = ipgs_pairs(p,useCC)
% Preserve manifest order or pair all matching dates in lexical order.
if isempty(p.manifest)
    ids = ipgs_index_files(p.data,'diff',p.interferogram);
    if useCC
        keys = ipgs_index_files(p.data,'cc',p.coherence);
        assert(isequal(keys,ids),'IPGS:Mismatch','Date pairs must match exactly');
    end
else
    files = readcell(p.manifest,'Delimiter',' ');
    assert(size(files,2)==2 && ~isempty(files),'Expected two filename columns');
    ids = cell(1,size(files,1));
    for i = 1:numel(ids)
        id = regexp(files{i,1},'^\d{8}_\d{8}','match','once');
        assert(~isempty(id) && strcmp(files{i,1},[id p.interferogram]) && ...
            (~useCC || strcmp(files{i,2},[id p.coherence])),'IPGS:Mismatch','Invalid pair at row %d',i);
        ids{i} = id;
    end
end
assert(numel(unique(ids))==numel(ids),'Duplicate interferogram pair');
end
