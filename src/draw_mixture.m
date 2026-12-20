function [X, truth] = draw_mixture(d, seed)
%DRAW_MIXTURE Draw independent Gaussian columns and permute them together.
state = rng;
restore = onCleanup(@() rng(state));
rng(seed,'twister');
labels = repelem(1:d.K,d.sizes);
X = d.mu(:,labels) + d.sigma*randn(size(d.mu,1),d.n);
order = randperm(d.n);
X = X(:,order);
truth = labels(order)';
end
