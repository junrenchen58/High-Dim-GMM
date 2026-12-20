function result = smoke_test()
%SMOKE_TEST One shared K=6 dataset with all four methods, in a separate cache.
root = fileparts(fileparts(mfilename('fullpath')));
plan = experiment_plan(4);
row = plan(plan.configuration=="B6" & plan.t==4 & plan.repetition==1,:);
folder = fullfile(root,'output','smoke');
result = run_replicates(row,true,folder);
ref = readtable(fullfile(root,'data','replicates.csv'),'TextType','string');
ref = ref(ref.data_seed==row.data_seed,:);
disp([ref;result]);
if ~isequaln(result,ref)
    warning('The new result differs from the supplied record shown above it.');
end
end
