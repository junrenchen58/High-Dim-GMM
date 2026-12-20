function curves = plot_partial_curves(ax, S, x, halfWidths, strip)
%PLOT_PARTIAL_CURVES Draw the means and nested error bars in Figures 1 and 2.
% Half-widths are fractions of the x range, in increasing dimension order.
dimensions = unique(S.p);
[found, style] = ismember(dimensions, [20 120 1200]);
assert(all(found) && numel(dimensions) == numel(halfWidths), ...
    'Unexpected set of dimensions.');
colors = [0.09 0.35 0.68; 0.81 0.29 0.06; 0.00 0.47 0.36];
markers = {'s','o','d'};
sizes = [6.7 4.8 3.3];
faces = {'none','none',colors(3,:)};

% Draw the bars behind all curves without offsetting coincident points.
for k = 1:numel(dimensions)
    args = {'Color',colors(style(k),:),'LineWidth',1};
    width = halfWidths(k)*diff(xlim(ax));
    for i = find(S.p == dimensions(k) & isfinite(S.upper) & S.se > 0)'
        cap = x(i) + [-1 1]*width;
        lo = S.lower(i);
        if isfinite(lo)
            line(ax,cap,[lo lo],args{:});
        else
            lo = S.y(i);
        end
        line(ax,[x(i) x(i)],[lo S.upper(i)],args{:});
        line(ax,cap,[S.upper(i) S.upper(i)],args{:});
    end
end
curves = gobjects(1,numel(dimensions));
for k = 1:numel(dimensions)
    j = style(k);
    rows = S.p == dimensions(k);
    args = {'Color',colors(j,:),'Marker',markers{j},'MarkerSize',sizes(j), ...
        'MarkerFaceColor',faces{j},'LineWidth',1.4};
    curves(k) = plot(ax,x(rows),S.y(rows),args{:},'LineStyle','-', ...
        'DisplayName',sprintf('p = %d',dimensions(k)));
    zero = rows & S.accepted > 0 & S.mean_loss == 0;
    if nargin == 5 && ~isempty(strip) && any(zero)
        plot(strip,x(zero),zeros(nnz(zero),1),args{:},'LineStyle','none');
    end
end
end
