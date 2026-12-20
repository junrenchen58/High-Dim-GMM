function d = mixture_design(row)
%MIXTURE_DESIGN Population parameters for one row of experiment_plan.
% Columns of mu are the centers. Cluster 1 is the smallest in U4.
d.n = 120;
d.sigma = 1;
p = row.p;
switch row.configuration
    case "B2"
        d.sizes = [60 60];
    case "B4"
        d.sizes = [30 30 30 30];
    case "U4"
        d.sizes = [15 30 35 40];
    case "B6"
        d.sizes = 20*ones(1,6);
    case "B10"
        d.sizes = 12*ones(1,10);
    case "A"
        d.sizes = [57 57 6];
    case "B"
        d.sizes = [57 6 57];
    otherwise
        error('Unknown mixture configuration.');
end
d.K = numel(d.sizes);
d.pairs = nchoosek(1:d.K,2);
sizes = d.sizes(d.pairs);
d.harmonic = 2*prod(sizes,2)./sum(sizes,2);
d.m = min(d.harmonic);
if row.configuration=="A" || row.configuration=="B"
    % Figure 3. The closest centers are always 1 and 2.
    T = @(u) 4*d.sigma^2*(1 + sqrt(1 + p./(u*log(d.n))))*log(d.n);
    d.TL = T(max(d.harmonic));
    d.TS = T(d.m);
    d.pair_cutoff = T(d.harmonic(1))/d.TL;
    d.global_cutoff = d.TS/d.TL;
    d.Delta2 = row.x*d.TL;
    D2 = 4*d.TS;
    d.mu = zeros(p,3);
    d.mu(1,1:2) = [-1 1]*sqrt(d.Delta2)/2;
    d.mu(2,3) = sqrt(D2 - d.Delta2/4);
else
    % Invert the minimum squared effective signal for equidistant centers.
    t = row.t;
    d.Delta2 = 2*d.sigma^2*(t + sqrt(t^2 + 2*t*p/d.m));
    if d.K == 2
        d.mu = zeros(p,2);
        d.mu(1,:) = [-1 1]*sqrt(d.Delta2)/2;
    else
        d.mu = sqrt(d.Delta2)/sqrt(2)*eye(p,d.K);
    end
end
i = d.pairs(:,1);
j = d.pairs(:,2);
dist2 = sum((d.mu(:,i)-d.mu(:,j)).^2,1)';
d.rho2 = (dist2./(2*d.sigma*sqrt(dist2 + d.sigma^2*p*sum(1./sizes,2)))).^2;
end
