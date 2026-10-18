function overview = modeloverview(data)
% <a href = "matlab:drEEMtoolbox.doc('modeloverview')">overview = modeloverview(data) (click to access documentation)</a>
%
% <strong>Compare all fitted models</strong> of a drEEMdataset in one table (one row per model)
%
% <strong>INPUTS - Required</strong>
% data (1,1) {mustBeA("drEEMdataset"),drEEMdataset.validate}
%
% <strong>OUTPUTS</strong>
% overview  table with one row per fitted model: f (number of components), status
%           (split-half validation), percentExplained, error, core (core consistency),
%           percentUnconverged, initialization, starts, convergence, constraints,
%           toolbox, modelName. Empty if no model has been fitted.
%
% <strong>EXAMPLE(S)</strong>
%   1. Show the evidence for choosing the number of components
%       tbx.modeloverview(samples)
%   2. Save it, e.g. for the supplement of a paper
%       writetable(tbx.modeloverview(samples),"modeloverview.csv")
%
% <a href = "matlab:drEEMtoolbox.doc('modeloverview')"><strong>-> full documentation</strong></a>

% Copyright (C) 2026 Urban J. Wuensch - wuensch@chalmers.se
% Chalmers University of Technology
% Department of Architecture and Civil Engineering
% Sven Hultins Gata 6
% 41296 Gothenburg (Sweden)
arguments
    data (1,1) {mustBeA(data,"drEEMdataset"),drEEMdataset.validate(data)}
end
fs=drEEMdataset.modelsWithContent(data);
overview=table;
for j=1:numel(fs)
    row=[table(fs(j),'VariableNames',"f"), drEEMmodel.convert2table(data.models(fs(j)))];
    row=removevars(row,["loads","leverages","sse","componentContribution"]);
    % text of different length ("e.g. "nway" vs "parafac3w" can only be stacked as string
    row=convertvars(row,@ischar,"string");
    overview=[overview;row]; %#ok<AGROW>
end

if isempty(overview) && nargout==0
    disp('No fitted models in this dataset. Fit some with tbx.fitparafac or tbx.fitpca.')
end

end