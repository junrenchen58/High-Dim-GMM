function plan = experiment_plan(fig)
%EXPERIMENT_PLAN Generate the paper's design and Twister seeds without data files.
% With no input, return all distinct datasets. Rows with spectral seeds
% belong to Figure 4, including the 400 also used in Figure 2.
two = block("B2", [20 120 1200], 2:8, 3010000, 3020000);
multi = block(["B4" "U4" "U4" "B6"], [20 20 1200 20], 4:2:10, 7010000, 7100000);
x = [0.4 0.6 0.7 0.8 1 1.25 1.5 1.7 1.85 2 2.3 3];
cutoff = block(["A" "B"], [1149 1149], x, 1010000, 1020000);
cutoff.x = cutoff.t;
cutoff.t(:) = NaN;
comparison = block(["B4" "B6" "B10"], [1200 1200 1200], 4:2:14, 5010000, 5100000);
comparison.spectral_seed = 5200000 + 100*(0:height(comparison)-1)';
plan = [two; multi; cutoff; comparison];
if nargin == 0, return; end
switch fig
    case 1
        keep = plan.configuration == "B2";
    case 2
        keep = ismember(plan.configuration, ["B4" "U4" "B6"]);
    case 3
        keep = isfinite(plan.x);
    case 4
        keep = isfinite(plan.spectral_seed);
    otherwise
        error('Expected a figure number from 1 to 4.');
end
plan = plan(keep,:);
end

function rows = block(tags, dimensions, grid, dataBase, roundBase)
% Order within each block is configuration/dimension, signal, replicate.
if isscalar(tags), tags = repmat(tags, size(dimensions)); end
parts = cell(numel(tags),1);
for j = 1:numel(tags)
    levels = grid;
    if tags(j) == "B4" || tags(j) == "B6"
        levels = grid(grid <= 10);
    end
    t = repelem(levels(:),50);
    configuration = repmat(tags(j),numel(t),1);
    p = repmat(dimensions(j),numel(t),1);
    x = nan(size(t));
    repetition = repmat((1:50)',numel(levels),1);
    parts{j} = table(configuration,p,t,x,repetition);
end
rows = vertcat(parts{:});
index = (1:height(rows))';
rows.data_seed = dataBase + index;
rows.rounding_seed = roundBase + 100*(index-1);
rows.spectral_seed = nan(size(index));
end
