function [S,extra] = comparison_summary(records)
%COMPARISON_SUMMARY Figure 4 means are percentages, SEs are percentage points.
% Keep method-specific, matched and four-way estimates separately.
records.K = str2double(extractAfter(records.configuration,1));
records.original = records.sdp_ok==1 & records.spectral_ok==1 & records.lloyd_ok==1;
records.joint = records.original & records.copo_ok==1;
S = unique(records(:,{'K','t'}),'rows');
methods = ["sdp" "spectral" "lloyd" "copo"];
rows = cell(height(S)*numel(methods),1);
for i = 1:height(S)
    a = records(records.K==S.K(i) & records.t==S.t(i),:);
    S.attempted(i) = height(a);
    S.completed(i) = nnz(a.copo_ok==1);
    S.original_n(i) = nnz(a.original);
    S.joint_n(i) = nnz(a.joint);
    S.lloyd_changed(i) = nnz(a.lloyd_changed>0);
    S.copo_changed(i) = nnz(a.copo_changed>0);
    for j = 1:numel(methods)
        method = methods(j);
        ok = a.(method+"_ok")==1;
        counts = a.(method+"_errors");
        assert(isequal(ok,isfinite(counts)));
        r = S(i,{'K','t'});
        r.method = method;
        r.successful = nnz(ok);
        r.exact = nnz(counts==0);
        [r.mean_pct,r.se_pp] = sample_stats(100*counts(ok)/120);
        [r.joint_mean_pct,r.joint_se_pp] = sample_stats(100*counts(a.joint)/120);
        rows{(i-1)*numel(methods)+j} = r;
    end
end
extra.methods = vertcat(rows{:});

% Use the original complete pairs throughout panel (c), independent of
% COPO. For the other panels require at least 90% completion and two
% matched observations at every signal before displaying COPO.
for i = 1:height(S)
    panel = S.K==S.K(i);
    showCopo = S.K(i)~=10 && all(S.completed(panel)>=45 & S.joint_n(panel)>=2);
    a = records(records.K==S.K(i) & records.t==S.t(i),:);
    if showCopo
        a = a(a.joint,:);
    else
        a = a(a.original,:);
    end
    S.displayed_n(i) = height(a);
    for method = methods
        values = a.(method+"_errors")/120;
        if method=="copo" && ~showCopo, values = zeros(0,1); end
        [mu,se] = sample_stats(values);
        S.(method+"_mean_pct")(i) = 100*mu;
        S.(method+"_se_pp")(i) = 100*se;
    end
    % Differences are paired within dataset, including the SE calculation.
    [S.gap_pp(i),S.gap_se_pp(i)] = sample_stats(100*(a.spectral_errors-a.sdp_errors)/120);
    S.spectral_to_sdp(i) = S.spectral_mean_pct(i)/S.sdp_mean_pct(i);
    S.copo_gap_pp(i) = S.copo_mean_pct(i)-S.spectral_mean_pct(i);
end
end
