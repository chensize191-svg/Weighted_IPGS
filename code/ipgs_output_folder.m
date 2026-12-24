function folder = ipgs_output_folder(p)
folder = fullfile(p.output,sprintf('%s_%s_step%d',p.method,p.grid,p.step));
if ~isfolder(folder), mkdir(folder); end
end
