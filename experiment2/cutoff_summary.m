function S = cutoff_summary(records)
%CUTOFF_SUMMARY Recovery counts, normalized cutoffs and pointwise Wilson intervals.
S = unique(records(:,{'configuration','p','x'}),'rows','stable');
z = 1.959963984540054; % Standard normal 97.5th percentile
for i = 1:height(S)
    d = mixture_design(S(i,:));
    a = records(records.configuration==S.configuration(i) & records.x==S.x(i),:);
    S.TL(i) = d.TL;
    S.TS(i) = d.TS;
    S.pair_cutoff(i) = d.pair_cutoff;
    S.global_cutoff(i) = d.global_cutoff;
    S.attempted(i) = height(a);
    S.accepted(i) = nnz(a.sdp_ok);
    S.exact(i) = nnz(a.sdp_ok==1 & a.sdp_errors==0);
    S.exact_fraction(i) = NaN;
    S.wilson_lower(i) = NaN;
    S.wilson_upper(i) = NaN;
    % Do not count unresolved fits as exact or inexact recoveries.
    if S.accepted(i)~=height(a), continue; end
    n = height(a);
    p = S.exact(i)/n;
    den = 1+z^2/n;
    center = (p+z^2/(2*n))/den;
    half = (z/den)*sqrt(p*(1-p)/n + z^2/(4*n^2));
    S.exact_fraction(i) = p;
    S.wilson_lower(i) = max(0,center-half);
    S.wilson_upper(i) = min(1,center+half);
    if p==0, S.wilson_lower(i) = 0; end
    if p==1, S.wilson_upper(i) = 1; end
end
end
