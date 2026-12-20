function result = compare_methods(X,K,seed,truth)
%COMPARE_METHODS Score all refinements of the same spectral initialization.
% Only the evaluation step uses the true labels.
result = struct('spectral_ok',0,'spectral_errors',NaN, ...
    'lloyd_ok',0,'lloyd_errors',NaN,'lloyd_changed',NaN, ...
    'copo_ok',0,'copo_errors',NaN,'copo_changed',NaN,'copo_status',"no_start");
[initial,U,status] = spectral_cluster(X,K,seed);
if status ~= "ok"
    warning('GMM:Spectral','Spectral initialization failed: %s',status);
    return
end
[lloyd,ls,changed] = lloyd_refinement(X,K,initial);
[copo,cs] = copo_refinement(U,initial);

result.spectral_ok = 1;
result.spectral_errors = align_labels(initial,truth,true);
result.lloyd_ok = double(ls=="ok");
if result.lloyd_ok
    result.lloyd_errors = align_labels(lloyd,truth,true);
    result.lloyd_changed = changed;
end
result.copo_status = cs;
result.copo_ok = double(cs=="ok");
if result.copo_ok
    result.copo_errors = align_labels(copo,truth,true);
    result.copo_changed = align_labels(copo,initial,true);
end
end
