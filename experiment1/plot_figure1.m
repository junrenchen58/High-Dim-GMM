function pdf = plot_figure1(summary, folder)
%PLOT_FIGURE1 Balanced two-component mixtures by separation and signal.
% With no arguments, plot the supplied results. Otherwise pass a summary
% table and an output folder. The return value is the vector PDF path.
if nargin == 0
    [summary,folder] = figure_data(1);
end
if ~isfolder(folder), mkdir(folder); end
[S,limits,ticks] = partial_plot_data(summary,[0.78 1.12],0.55);
targets = unique(S.t);
ink = [0.12 0.17 0.23];
muted = [0.30 0.35 0.41];
labels = {'\bf(a)\rm  Squared separation  \Delta^2', ...
    '\bf(b)\rm  Effective signal  t = \rho_*^2'};
if any(S.accepted < S.attempted)
    warning('Excluded %d unresolved datasets.',sum(S.attempted-S.accepted));
end
if any(~isfinite(S.y))
    warning('Gaps in the log plots indicate zero or unavailable means.');
end

fig = figure('Visible','off','Color','w','Units','inches','Position',[1 1 8.65 3.84]);
cleanup = onCleanup(@() close(fig));
layout = tiledlayout(fig,1,2,'TileSpacing','compact','Padding','compact');
ylabel(layout,'Mean misclassification fraction','FontSize',12,'Color',ink);
for panel = 1:2
    ax = nexttile(layout);
    hold(ax,'on');
    set(ax,'YScale','log','Color','w','FontName','Helvetica','FontSize',10.5, ...
        'TickDir','out','Box','off','LineWidth',0.7,'XColor',ink,'YColor',ink, ...
        'XGrid','on','YGrid','on','YMinorTick','off','YMinorGrid','off', ...
        'GridColor',[0.85 0.88 0.91],'GridAlpha',1,'YLim',limits, ...
        'YTick',ticks,'YTickLabel',compose('%g',ticks(:)));
    xlabel(ax,labels{panel});
    if panel == 1
        x = S.Delta2;
        xlim(ax,[5 60]);
        xticks(ax,10:10:60);
    else
        x = S.t;
        xlim(ax,[min(targets)-0.3 max(targets)+0.3]);
        xticks(ax,targets);
        t = linspace(min(targets),max(targets),301);
        reference = plot(ax,t,exp(-t/2),'--','LineWidth',1.5, ...
            'Color',muted,'DisplayName','Leading exponential term');
        text(ax,6.5,0.071,'$\exp(-t/2)$','Interpreter','latex','FontSize',11, ...
            'Color',muted,'BackgroundColor','w','Margin',1, ...
            'HorizontalAlignment','center','VerticalAlignment','middle');
    end
    curves = plot_partial_curves(ax,S,x,[0.021 0.015 0.009]);
end
key = legend(ax,[curves reference],'Orientation','horizontal','Box','off', ...
    'FontSize',10.5,'TextColor',ink);
key.Layout.Tile = 'north';
pdf = fullfile(folder,'figure1.pdf');
exportgraphics(fig,pdf,'ContentType','vector','BackgroundColor','white');
end
