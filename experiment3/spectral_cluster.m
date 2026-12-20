function [labels, U, status] = spectral_cluster(X, K, seed)
%SPECTRAL_CLUSTER Hollowed spectral clustering (Abbe, Fan and Wang, Sec. 3.1).
% X has observations in columns. The initial K-means fit uses scaled
% eigenvectors, whereas COPO uses the unscaled columns of U.

G = X' * X;
G(1:size(G,1)+1:end) = 0;
[V, d] = eig(G, 'vector');
[lambda, order] = sort(d, 'descend');  % Largest algebraic eigenvalues
lambda = lambda(1:K);
if ~isreal(lambda) || any(~isfinite(lambda) | lambda <= 0)
    labels = [];
    U = [];
    status = "invalid_eigenvalue";
    return
end

U = V(:,order(1:K));
[labels, ok] = round_rows(U * diag(sqrt(lambda)), K, seed);
if ok
    status = "ok";
else
    labels = [];
    status = "incomplete_rounding";
end
end
