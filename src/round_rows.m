function [labels, ok, best] = round_rows(rows, K, seed)
%ROUND_ROWS Best within-cluster sum of squares over 50 serial K-means++ starts.
% The SDP uses its raw n-by-n solution, spectral clustering its n-by-K embedding.
state = rng;
restore = onCleanup(@() rng(state));
options = statset('UseParallel',false,'Display','off');
best = Inf;
labels = [];
ok = true;
for r = 0:49
    rng(seed+r,'twister');
    try
        [z,~,sumd] = kmeans(rows,K,'Distance','sqeuclidean','Start','plus', ...
            'Replicates',1,'MaxIter',1000,'EmptyAction','singleton','Options',options);
    catch err
        warning('GMM:Kmeans','Restart %d failed: %s',r+1,err.message);
        ok = false;
        continue
    end
    objective = sum(sumd);
    if ~isfinite(objective) || (size(rows,2)==K && ~isequal(unique(z)',1:K))
        ok = false;
    elseif objective < best
        best = objective;
        labels = z;
    end
end
ok = ok && isequal(unique(labels)',1:K);
end
