function [mu,se] = sample_stats(values)
%SAMPLE_STATS Mean and pointwise SE across independent, scored datasets.
% Pass within-dataset differences for paired comparisons.
assert(all(isfinite(values)));
mu = mean(values);
se = NaN;
if numel(values)>1
    se = std(values,0)/sqrt(numel(values));
end
end
