function pdf = plot_figure2(summary, folder)
%PLOT_FIGURE2 Misclassification fractions for three multicomponent mixtures.
% With no arguments, plot the supplied results. Otherwise pass a summary
% table and an output folder. The return value is the vector PDF path.
if nargin == 0
    [summary,folder] = figure_data(2);
end
if ~isfolder(folder), mkdir(folder); end
[S,limits,ticks] = partial_plot_data(summary,[0.76 1.28],0);
groups = ["B4","U4","B6"];
headings = {'(a)  Balanced K = 4','(b)  Unbalanced K = 4','(c)  Balanced K = 6'};
targets = unique(S.t)';
span = [min(targets)-0.4 max(targets)+0.4];
t = linspace(min(targets),max(targets),301);
ink = [0.12 0.17 0.23];
gridColor = [0.85 0.88 0.91];

% Show exact zero means separately, without introducing a floor on the log scale.
showZero = any(S.mean_loss == 0 & S.accepted > 0);
fig = figure('Visible','off','Color','w','Units','inches', ...
    'Position',[1 1 8.8 4.08+0.48*showZero]);
cleanup = onCleanup(@() close(fig));
rows = 1+7*showZero;
layout = tiledlayout(fig,rows,3,'TileSpacing','compact','Padding','compact');
ylabel(layout,'Mean misclassification fraction','FontSize',11.5,'Color',ink);
xlabel(layout,'Effective signal  t = \rho_*^2','FontSize',11.5,'Color',ink,'Interpreter','tex');
for j = 1:3
    ax = nexttile(layout,j,[rows-showZero 1]);
    hold(ax,'on');
    set(ax,'YScale','log','Color','w','FontName','Helvetica','FontSize',10.5, ...
        'TickDir','out','Box','off','LineWidth',0.7,'XColor',ink,'YColor',ink, ...
        'XGrid','on','YGrid','on','YMinorTick','off','YMinorGrid','off', ...
        'GridColor',gridColor,'GridAlpha',1,'XLim',span,'XTick',targets, ...
        'YLim',limits,'YTick',ticks,'YTickLabel',compose('%g',ticks(:)));
    if j > 1, yticklabels(ax,{}); end
    title(ax,headings{j},'FontSize',11,'Color',ink);
    strip = [];
    if showZero
        xticklabels(ax,{});
        strip = nexttile(layout,3*(rows-1)+j);
        hold(strip,'on');
        set(strip,'Color',[0.96 0.97 0.98],'FontName','Helvetica','FontSize',10.5, ...
            'XLim',span,'XTick',targets,'XGrid','on','GridColor',gridColor, ...
            'GridAlpha',1,'YLim',[-1 1],'YTick',0,'YTickLabel',{'Zero'}, ...
            'TickDir','out','Box','off','LineWidth',0.7,'XColor',ink,'YColor',ink);
        if j > 1, yticklabels(strip,{}); end
    end
    reference = plot(ax,t,exp(-t/2),'--','Color',[0.30 0.35 0.41], ...
        'LineWidth',1.5,'DisplayName','exp(-t/2)');
    subset = S(string(S.configuration) == groups(j),:);
    curves = plot_partial_curves(ax,subset,subset.t,[0.028 0.013],strip);
end
key = legend(ax,[curves reference],'Orientation','horizontal','Box','off', ...
    'FontSize',10.5,'TextColor',ink);
key.Layout.Tile = 'north';
pdf = fullfile(folder,'figure2.pdf');
exportgraphics(fig,pdf,'ContentType','vector','BackgroundColor','white', ...
    'Units','inches','Padding',0.10);
end
