function [errors, aligned] = align_labels(labels, truth, assignment)
%ALIGN_LABELS Minimum Hamming count under a permutation of estimated labels.
% Use linear assignment for the comparison experiment (including K=10).
% Else retain the first minimizer in MATLAB permutation order.
labels = labels(:);
truth = truth(:);
K = max(truth);
n = numel(truth);
if assignment
    C = accumarray([labels truth],1,[K K]);
    pairs = matchpairs(n-C,n+1);
    assert(size(pairs,1)==K);
    mapping = zeros(K,1);
    mapping(pairs(:,1)) = pairs(:,2);
    aligned = mapping(labels);
    errors = nnz(aligned~=truth);
else
    choices = perms(1:K);
    [errors,index] = min(sum(choices(:,labels) ~= truth',2));
    aligned = choices(index,labels)';
end
end
