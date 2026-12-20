function [labels, status] = copo_refinement(U, initial)
%COPO_REFINEMENT Gaussian COPO updates (Huang and Gu, Appendix G.1).
% U contains the K unscaled eigenvectors of the hollowed Gram matrix.
% Initial labels come from K-means on the scaled embedding. A failed
% update leaves the result unscored and returns an empty label vector.

validateattributes(U, {'double'}, {'real','2d','nonempty'});
[n, K] = size(U);
validateattributes(initial, {'numeric'}, ...
    {'vector','real','integer','positive','<=',K,'numel',n});
z = double(initial(:));
labels = [];
scores = zeros(n,K);
for step = 1:floor(log(n))
    % A centered sample of size m has covariance rank at most m-1.
    counts = accumarray(z, 1, [K 1]);
    if any(counts <= K)
        status = "insufficient_size";
        return
    end
    for k = 1:K
        members = U(z == k,:);
        center = mean(members,1);
        D = members - center;
        Omega = (D' * D) / counts(k);  % Maximum likelihood normalization
        if any(~isfinite(Omega), 'all')
            status = "nonfinite_covariance";
            return
        end
        d = eig(Omega);
        [R, flag] = chol(Omega);
        if flag ~= 0 || min(d) <= 0
            status = "not_positive_definite";
            return
        elseif ~(min(d) / max(d) > K * eps)
            status = "ill_conditioned";
            return
        end

        % For Omega = R'R, use the ordinary inverse via a triangular
        % solve. The Gaussian score is Mahalanobis distance squared
        % plus log(det(Omega)), with no prior or regularization.
        W = (U - center) / R;
        scores(:,k) = sum(W.^2,2) + 2 * sum(log(diag(R)));
        if any(~isfinite(scores(:,k)))
            status = "nonfinite_score";
            return
        end
    end
    % Synchronous updates, including all four at n = 120 even if stable.
    [~, z] = min(scores, [], 2);
end
labels = z;
status = "ok";
end
