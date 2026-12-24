function a = ipgs_read_grid(file,sz,channels)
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
