function result = ipgs_processing_main(p)
% Run the four-direction IPGS workflow. See ipgs_parms_set for options.
if nargin == 0, p = ipgs_parms_set(); end
addpath(fullfile(fileparts(mfilename('fullpath')),'code'));
if isempty(p.coordinates), p.coordinates = fullfile(p.data,'lonlat.mat'); end
assert(ismember(string(p.method),["plain","coherence","distance","joint"]),'Unknown method');
if isfield(p,"grid") && ~strcmp(p.grid,"aligned"), error("Use pixel-aligned coordinates and regenerate options with ipgs_parms_set."); end
validateattributes(p.step,{'double'},{'scalar','integer','positive','finite'});
validateattributes(p.threshold,{'numeric'},{'scalar','>=',0,'<',1});
validateattributes(p.window,{'numeric'},{'size',[1 2],'positive','odd','integer'});
validateattributes(p.clip,{'numeric'},{'scalar','finite','positive'});
validateattributes(p.gamma,{'numeric'},{'scalar','finite','positive'});
g = load(p.coordinates,'lon','lat');
sz = size(g.lon);
assert(ismatrix(g.lon) && isequal(sz,size(g.lat)) && min(sz)>2*p.step,'Invalid grid size');
useCC = any(strcmp(p.method,{'coherence','joint'}));
pairs = ipgs_pairs(p,useCC);
offset = p.step*[0 -1;-1 0;-1 1;1 1];
weights = cell(1,4);
if any(strcmp(p.method,{'distance','joint'}))
    weights = ipgs_distance(g,offset);
end
clear g
total = ipgs_ph_grad_calculating(p,pairs,sz,offset,weights,useCC);
[result.rms,result.ph_grad_results] = ipgs_filter(total,p);
result.stack = total;
result.pairs = pairs;
result.options = p;
if ~isempty(p.output)
    ipgs_save(result);
end
end
