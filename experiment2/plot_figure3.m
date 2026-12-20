function pdf = plot_figure3(summary, folder)
%PLOT_FIGURE3 Exact recovery with Wilson intervals and theoretical cutoffs.
% With no arguments, plot the supplied results. Otherwise pass a summary
% table and an output folder. The return value is the vector PDF path.
if nargin == 0
    [summary,folder] = figure_data(3);
end
if ~isfolder(folder), mkdir(folder); end
if any(isnan(summary.exact_fraction))
    warning('Incomplete settings leave gaps in the exact recovery curves.');
end
fig = figure('Visible','off','Color','w','Units','inches','Position',[1 1 8.8 4.6]);
cleanup = onCleanup(@() close(fig));
layout = tiledlayout(fig,1,1,'TileSpacing','compact','Padding','compact');
ax = nexttile(layout);
hold(ax,'on');
colors = [0.10 0.36 0.69; 0.78 0.26 0.10];
markers = {'o','s'};
styles = {'-','--'};
sizes = [7.5 5.5];
groups = ["A","B"];
for j = 1:2
    S = sortrows(summary(string(summary.configuration) == groups(j),:),'x');
    y = S.exact_fraction;
    errorbar(ax,S.x,y,y-S.wilson_lower,S.wilson_upper-y, ...
        'Color',colors(j,:),'LineStyle',styles{j},'Marker',markers{j}, ...
        'MarkerFaceColor','w','MarkerSize',sizes(j),'LineWidth',1.2, ...
        'CapSize',4,'DisplayName',sprintf('Configuration %s',groups(j)));
end

% The closest pair has cutoff TL in A and TS in B. Chen and Yang use TS
% in both cases. The abscissa divides squared separation by TL.
thresholds = unique([summary.TL summary.TS],'rows');
assert(size(thresholds,1) == 1,'Expected a common pair of cutoffs.');
cutoffs = thresholds/thresholds(1);
labelX = cutoffs + [0 0.51];
labels = {'Configuration A (ours)', ...
    ['Configuration B (ours)    |    Both configurations (Chen' char(8211) 'Yang, 2021)']};
guideColors = [0.00 0.60 0.35; 0.60 0.25 0.70];
guideStyles = {':','--'};
ylim(ax,[-0.035 1.14]);
for j = 1:2
    guide = line(ax,[1 1]*cutoffs(j),[ax.YLim(1) 1.04], ...
        'LineStyle',guideStyles{j},'Color',guideColors(j,:), ...
        'LineWidth',1.05,'HandleVisibility','off');
    uistack(guide,'bottom');
    text(ax,labelX(j),1.085,labels{j},'HorizontalAlignment','center', ...
        'VerticalAlignment','middle','Interpreter','none','Color',guideColors(j,:), ...
        'BackgroundColor','w','Margin',3,'FontSize',9.5,'FontWeight','bold');
end
ylabel(ax,'Exact recovery proportion');
yticks(ax,0:0.2:1);
subtitle(ax,'Empirical estimates with pointwise 95% Wilson intervals','FontSize',10);
x = unique(summary.x);
xticks(ax,x);
padding = max(0.06,0.025*(max(x)-min(x)));
xlim(ax,[min(x)-padding max(x)+padding]);
xlabel(ax,'$x=d^2/T_L$','Interpreter','latex');
ink = [0.15 0.18 0.22];
set(ax,'Color','w','FontName','Helvetica','FontSize',10,'Box','off', ...
    'TickDir','out','LineWidth',0.65,'XColor',ink,'YColor',ink, ...
    'GridColor',[0.60 0.65 0.70],'GridAlpha',0.18);
grid(ax,'on');
ax.Subtitle.Color = [0.35 0.38 0.42];
ax.XLabel.Color = ink;
ax.YLabel.Color = ink;
legend(ax,'Location','best','Box','off','Color','w','TextColor',ink);
pdf = fullfile(folder,'figure3.pdf');
exportgraphics(fig,pdf,'ContentType','vector');
end
