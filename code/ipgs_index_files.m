function ids = ipgs_index_files(folder,sub,suffix)
entries = dir(fullfile(folder,sub,['*' suffix]));
assert(~isempty(entries),'No matching files under %s',sub);
ids = sort(cellfun(@(s)s(1:end-numel(suffix)),{entries.name},'UniformOutput',false));
assert(all(~cellfun('isempty',regexp(ids,'^\d{8}_\d{8}$','once'))),'Expected YYYYMMDD_YYYYMMDD');
end
