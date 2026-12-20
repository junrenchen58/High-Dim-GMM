function [summary, folder, extra] = figure_data(fig, records)
%FIGURE_DATA Summarize one figure, using supplied results unless records are given.
root = fileparts(fileparts(mfilename('fullpath')));
plan = experiment_plan(fig);
if nargin==1
    source = readtable(fullfile(root,'data','replicates.csv'),'TextType','string');
    assert(numel(unique(source.data_seed))==height(source),'Duplicate data seeds.');
    [found,idx] = ismember(plan.data_seed,source.data_seed);
    assert(all(found),'Missing reference datasets.');
    records = source(idx,:);
    folder = fullfile(root,'output','figures');
else
    folder = fullfile(root,'output','new','figures');
end
assert(isequaln(plan,records(:,plan.Properties.VariableNames)), ...
    'Design or seeds do not match the experiment plan.');
assert(all(isfinite(records.sdp_errors)==(records.sdp_ok==1)));
extra = struct();
switch fig
    case {1,2}
        [summary,extra] = partial_summary(records,fig);
    case 3
        summary = cutoff_summary(records);
    case 4
        [summary,extra] = comparison_summary(records);
end
end
