function paper_figures(numbers, simulate)
%PAPER_FIGURES Use one source of results for both plots and numerical reports.
root = fileparts(fileparts(mfilename('fullpath')));
plotters = {@plot_figure1,@plot_figure2,@plot_figure3,@plot_figure4};
for fig = numbers
    if simulate
        cache = fullfile(root,'output','new','checkpoints');
        records = run_replicates(experiment_plan(fig),fig==4,cache);
        [S,folder,extra] = figure_data(fig,records);
    else
        [S,folder,extra] = figure_data(fig);
    end
    tables = fullfile(fileparts(folder),'tables');
    if ~isfolder(tables), mkdir(tables); end
    prefix = fullfile(tables,sprintf('figure%d',fig));
    if simulate, writetable(records,[prefix '_replicates.csv']); end
    writetable(S,[prefix '.csv']);
    names = fieldnames(extra);
    for i = 1:numel(names)
        writetable(extra.(names{i}),[prefix '_' names{i} '.csv']);
    end
    pdf = plotters{fig}(S,folder);
    fprintf('Figure %d: %s\n',fig,pdf);
end
end
