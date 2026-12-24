function ipgs_save(result)
% Keep runs with different methods and steps separate.
p = result.options;
folder = ipgs_output_folder(p);
[grad_east,grad_north,grad_northeast,grad_southeast] = result.stack{:};
save(fullfile(folder,sprintf('ph_grad_step_%d.mat',p.step)),...
    'grad_east','grad_north','grad_northeast','grad_southeast','-v7.3');
ph_grad_results = result.ph_grad_results;
rmsGrid = result.rms;
pairs = result.pairs;
save(fullfile(folder,'ph_grad_results.mat'),'ph_grad_results','rmsGrid','pairs','p','-v7.3');
imwrite(uint8(round(255*ph_grad_results)),parula(256),fullfile(folder,'ph_grad_results.png'));
fprintf('Results: %s\n',folder);
end
