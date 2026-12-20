function [S,extra] = partial_summary(records,fig)
%PARTIAL_SUMMARY Figures 1 and 2 use fractions, including zero-loss replicates.
S = unique(records(:,{'configuration','p','t'}),'rows','stable');
if fig==2
    % Present the summaries in the same order as the three panels.
    [~,panel] = ismember(S.configuration,["B4" "U4" "B6"]);
    [~,order] = sortrows([panel S.p S.t]);
    S = S(order,:);
end
pairs = cell(height(S),1);
for i = 1:height(S)
    row = S(i,:);
    d = mixture_design(row);
    a = records(records.configuration==row.configuration & ...
        records.p==row.p & records.t==row.t,:);
    scored = a(a.sdp_ok==1,:);
    S.Delta2(i) = d.Delta2;
    S.m(i) = d.m;
    S.attempted(i) = height(a);
    S.accepted(i) = height(scored);
    S.exact(i) = nnz(scored.sdp_errors==0);
    S.total_errors(i) = sum(scored.sdp_errors);
    [S.mean_loss(i),S.se(i)] = sample_stats(scored.sdp_errors/d.n);
    if fig==2
        % Count both directions after optimal label alignment.
        S.involving_smallest(i) = NaN;
        S.involving_fraction(i) = NaN;
        if row.configuration=="U4"
            S.involving_smallest(i) = sum(scored.involving_smallest);
            if S.total_errors(i)>0
                S.involving_fraction(i) = S.involving_smallest(i)/S.total_errors(i);
            end
        end
        g = row(ones(size(d.pairs,1),1),{'configuration','p','t'});
        g.k = d.pairs(:,1);
        g.ell = d.pairs(:,2);
        g.m_kl = d.harmonic;
        g.rho_kl_squared = d.rho2;
        pairs{i} = g;
    end
end
S.reference = exp(-S.t/2);
extra = struct();
if fig==1, return; end
extra.signals = vertcat(pairs{:});
% Regress log(mean loss) on t with an intercept and equal weight per level.
L = unique(S(:,{'configuration','p'}),'rows','stable');
for i = 1:height(L)
    curve = S(S.configuration==L.configuration(i) & S.p==L.p(i),:);
    x = curve.t - mean(curve.t);
    L.slope(i) = NaN;
    if all(curve.mean_loss>0)
        L.slope(i) = (x'*log(curve.mean_loss))/(x'*x);
    end
end
extra.slopes = L;
end
