function [labels, status, changed] = lloyd_refinement(X, K, initial)
%LLOYD_REFINEMENT Refine spectral labels in the original observation space.
% X has observations in columns. Changed counts individual label changes
% from the initialization. An unsuccessful refinement returns no labels.

n = size(X,2);
z = initial(:);
assert(numel(z) == n && isequal(unique(z)', 1:K));
maxSteps = 300;
wss = nan(maxSteps+1,1);
[centers, wss(1)] = update_centers(X, z, K);
for step = 1:maxSteps
    % Assign all observations using the same centers. Ties go to the
    % first minimizer. Residuals refer to these newly assigned centers.
    distances = zeros(n,K);
    for k = 1:K
        distances(:,k) = sum((X - centers(:,k)).^2,1)';
    end
    [residual, next] = min(distances, [], 2);

    % Fill empty groups in index order with the largest remaining
    % residual from a nonsingleton group, breaking ties by data index.
    counts = accumarray(next, 1, [K 1]);
    for empty = find(counts == 0)'
        eligible = find(counts(next) >= 2);
        [~, j] = max(residual(eligible));
        i = eligible(j);
        from = next(i);
        next(i) = empty;
        counts(from) = counts(from) - 1;
        counts(empty) = 1;
    end
    [centers, wss(step+1)] = update_centers(X, next, K);
    converged = isequal(z, next);
    z = next;
    if converged
        break
    end
end

wss = wss(1:step+1);
tolerance = 1e-12 * max(1, wss(1:end-1));
labels = [];
changed = NaN;
if ~all(isfinite(wss)) || ~all(diff(wss) <= tolerance)
    status = "objective_increase";
elseif ~converged
    status = "iteration_limit";
else
    status = "ok";
    labels = z;
    changed = nnz(initial(:) ~= z);
end
end

function [centers, wss] = update_centers(X, z, K)
centers = zeros(size(X,1),K);
for k = 1:K
    centers(:,k) = mean(X(:,z == k),2);
end
wss = sum((X - centers(:,z)).^2, 'all');
end
