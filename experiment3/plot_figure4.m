function pdf = plot_figure4(summary, folder)
%PLOT_FIGURE4 Matched mean error rates in percent with one-SE bars.
% With no arguments, plot the supplied results. Otherwise pass a summary
% table and an output folder. The return value is the vector PDF path.
if nargin == 0
    [summary,folder] = figure_data(4);
end
if ~isfolder(folder), mkdir(folder); end
groups = [4 6 10];
letters = 'abc';
methods = ["sdp","spectral","copo"];
names = {'SDP','Hollowed spectral','COPO'};
colors = [0.09 0.35 0.68; 0.81 0.29 0.06; 0.00 0.47 0.36];
markers = {'s','o','d'};
% Larger hollow circles keep the COPO diamonds visible in panels (a) and (b).
sizes = [7 8 3; 7 8 3; 7 5.2 3];
faces = {'none','none',colors(3,:)};
styles = {'-','-','--'};
caps = [13 9 5];
ink = [0.12 0.17 0.23];
limits = [0.065 70];
ticks = [0.1 0.2 0.5 1 2 5 10 20 50];

% Expand the common range only if a new run has an endpoint outside it.
means = summary{:,methods+"_mean_pct"};
errors = summary{:,methods+"_se_pp"};
lower = means-errors;
lower(lower <= 32*eps(means)) = NaN;
values = [means; lower; means+errors];
values = values(isfinite(values) & values > 0);
if any(values < limits(1)), limits(1) = 0.8*min(values); end
if any(values > limits(2)), limits(2) = 1.1*max(values); end

fig = figure('Visible','off','Color','w','Units','inches','Position',[1 1 8.8 4.03]);
cleanup = onCleanup(@() close(fig));
layout = tiledlayout(fig,1,3,'TileSpacing','compact','Padding','compact');
ylabel(layout,'Mean misclassification rate (%)','FontSize',11,'Color',ink);
xlabel(layout,'Effective signal  t = \rho_*^2','FontSize',11,'Color',ink,'Interpreter','tex');
keyCurves = gobjects(1,0);
for j = 1:numel(groups)
    S = sortrows(summary(summary.K == groups(j),:),'t');
    % The summary uses all SDP-spectral pairs when COPO is omitted.
    methodCount = 2 + any(isfinite(S.copo_mean_pct));
    extent = [min(S.t) max(S.t)];
    span = extent + [-1 1]*0.07*diff(extent);
    ax = nexttile(layout);
    hold(ax,'on');
    set(ax,'YScale','log','Color','w','FontName','Helvetica','FontSize',10, ...
        'TickDir','out','Box','off','LineWidth',0.7,'XColor',ink,'YColor',ink, ...
        'XGrid','on','YGrid','on','GridColor',[0.85 0.88 0.91],'GridAlpha',1, ...
        'XLim',span,'XTick',S.t','YLim',limits,'YTick',ticks, ...
        'YMinorTick','off','YMinorGrid','off','YTickLabel',compose('%g',ticks(:)));
    if j > 1, yticklabels(ax,{}); end
    title(ax,sprintf('(%c)  K = %d',letters(j),groups(j)),'FontSize',11,'Color',ink);
    for k = 1:methodCount
        field = methods(k)+"_mean_pct";
        y = S.(field);
        se = S.(methods(k)+"_se_pp");
        if any(~isfinite(y) | y == 0)
            warning('Zero or unavailable means leave gaps for %s at K = %d.',names{k},groups(j));
            y(y == 0) = NaN;
            S.(field) = y;
        end
        negative = se;
        negative(y-se <= 32*eps(y)) = NaN;  % No lower cap at zero on a log axis.
        errorbar(ax,S.t,y,negative,se,'LineStyle','none','Marker','none', ...
            'Color',colors(k,:),'CapSize',caps(k),'LineWidth',0.9, ...
            'HandleVisibility','off','Clipping','off');
    end
    curves = gobjects(1,methodCount);
    for k = 1:methodCount
        curves(k) = plot(ax,S.t,S.(methods(k)+"_mean_pct"), ...
            'Color',colors(k,:),'LineStyle',styles{k},'LineWidth',1.4, ...
            'Marker',markers{k},'MarkerSize',sizes(j,k),'MarkerFaceColor',faces{k}, ...
            'Clipping','off','DisplayName',names{k});
    end
    % Use a panel containing every displayed method for the shared legend.
    if numel(curves) > numel(keyCurves)
        keyCurves = curves;
        keyAxes = ax;
    end
end
key = legend(keyAxes,keyCurves,'Orientation','horizontal','Box','off', ...
    'FontSize',10.5,'TextColor',ink);
key.Layout.Tile = 'north';
pdf = fullfile(folder,'figure4.pdf');
exportgraphics(fig,pdf,'ContentType','vector','BackgroundColor','white');
end
