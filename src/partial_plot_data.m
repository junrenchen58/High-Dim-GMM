function [S, limits, ticks] = partial_plot_data(S, padding, minTop)
%PARTIAL_PLOT_DATA Common log scale and one-SE endpoints for Figures 1 and 2.
% All panels use the same range, including the unscaled exp(-t/2) reference.
S = sortrows(S, {'p','t'});
S.y = S.mean_loss;
S.y(S.accepted == 0 | S.mean_loss == 0) = NaN;
S.lower = S.y - S.se;
S.upper = S.y + S.se;
% With one nonzero dataset loss, the lower endpoint is zero up to roundoff.
S.lower(S.lower <= 32*eps(S.y)) = NaN;
values = [S.y; S.lower; S.upper; exp(-S.t/2)];
values = values(isfinite(values) & values > 0);
limits = [padding(1)*min(values), max(minTop, padding(2)*max(values))];
decades = floor(log10(limits(1))):ceil(log10(limits(2)));
ticks = reshape([1; 2; 5] .* 10.^decades, 1, []);
ticks = ticks(ticks >= limits(1) & ticks <= limits(2));
end
