function root = setup_project()
%SETUP_PROJECT Add only the source and test folders for this MATLAB session.
root = fileparts(mfilename('fullpath'));
addpath(root, fullfile(root,'src'), fullfile(root,'experiment1'), ...
    fullfile(root,'experiment2'), fullfile(root,'experiment3'), fullfile(root,'tests'));
end
