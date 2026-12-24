function folder = ipgs_output_folder(p)
folder = fullfile(p.output,sprintf('%s_step%d',p.method,p.step));
if ~isfolder(folder), mkdir(folder); end
end
