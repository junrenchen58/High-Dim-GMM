function [records, solves] = run_replicates(plan, compare, folder)
%RUN_REPLICATES Resume by data seed. Keep the SDP even if refinement stops.
% plan is a subset of experiment_plan. Set compare for Figure 4 only.
assert(~compare || all(isfinite(plan.spectral_seed)));
if ~isfolder(folder), mkdir(folder); end
rows = cell(height(plan),1);
solves = 0;
for i = 1:height(plan)
    spec = table2struct(plan(i,:));
    file = fullfile(folder,sprintf('sample_%d.mat',spec.data_seed));
    X = [];
    if isfile(file)
        saved = load(file,'record');
        record = saved.record;
        assert(isequaln(spec,record.spec), 'Incompatible checkpoint: %s',file);
    else
        if solves==0
            restore = prepare_solver(); %#ok<NASGU>
        end
        d = mixture_design(spec);
        [X,truth] = draw_mixture(d,spec.data_seed);
        [labels,ok,status] = fit_sdp(X,d.K,spec.rounding_seed);
        solves = solves+1;
        record = struct('spec',spec,'status',status,'sdp_ok',double(ok), ...
            'sdp_errors',NaN,'involving_smallest',NaN,'comparison',[]);
        if ok
            [record.sdp_errors,z] = align_labels(labels,truth,isfinite(spec.spectral_seed));
            if spec.configuration=="U4"
                record.involving_smallest = nnz(z~=truth & (z==1 | truth==1));
            end
        else
            warning('GMM:Unresolved','Unscored SDP at seed %d (CVX %s).',spec.data_seed,status);
        end
        checkpoint(file,record);
    end
    if compare && isempty(record.comparison)
        % Recreate the observations if Figure 2 already supplied the SDP.
        assert(~isempty(which('kmeans')), 'Install Statistics and Machine Learning Toolbox.');
        if isempty(X)
            d = mixture_design(spec);
            [X,truth] = draw_mixture(d,spec.data_seed);
        end
        record.comparison = compare_methods(X,d.K,spec.spectral_seed,truth);
        checkpoint(file,record);
    end
    row = rmfield(record,{'spec','comparison','status'});
    if compare
        fields = fieldnames(record.comparison);
        for j = 1:numel(fields)
            row.(fields{j}) = record.comparison.(fields{j});
        end
    end
    rows{i} = row;
    if mod(i,10)==0 || i==height(plan)
        fprintf('%d/%d datasets, %d new solves\n',i,height(plan),solves);
    end
end
records = [plan struct2table(vertcat(rows{:}))];
end

function checkpoint(file,record)
temp = [file '.tmp.mat'];
save(temp,'record');
[ok,msg] = movefile(temp,file,'f');
assert(ok,'%s',msg);
end

function restore = prepare_solver()
assert(~isempty(which('cvx_begin')) && ~isempty(which('kmeans')), ...
    'Install CVX with SDPT3 and Statistics and Machine Learning Toolbox.');
solver = cvx_solver;
precision = cvx_precision;
restore = onCleanup(@() restore_cvx(solver,precision));
cvx_solver SDPT3
cvx_precision default
listing = evalc('cvx_solver');
assert(~isempty(regexp(listing,'(?m)^[ \t]*SDPT3[ \t]+[^\n]*?[ \t]4\.0(?:[ \t]|$)','once')), ...
    'SDPT3 4.0 is required for the numerical acceptance rule.');
end

function restore_cvx(solver,precision)
cvx_solver(solver);
cvx_precision(precision);
end
