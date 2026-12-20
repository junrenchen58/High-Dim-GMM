function test_reference()
%TEST_REFERENCE Check the archived results and selected algorithm invariants.
% No optimizations or random clustering starts are performed.
plan = experiment_plan();
assert(height(plan)==3750 && numel(unique(plan.data_seed))==3750);
bases = [plan.rounding_seed; plan.spectral_seed(isfinite(plan.spectral_seed))];
starts = bases+(0:49);
assert(numel(unique([plan.data_seed;starts(:)]))==226250);
p2 = experiment_plan(2);
p4 = experiment_plan(4);
assert(isequaln(p2(isfinite(p2.spectral_seed),:),p4(1:400,:)));

A = figure_data(1);
[B,~,details] = figure_data(2);
C = figure_data(3);
[D,~,comparison] = figure_data(4);
assert(isequal([height(A) height(B) height(C) height(D)],[21 24 24 14]));
assert(all([A.accepted;B.accepted;C.accepted]==50) && all(D.attempted==50));
assert(all(abs(A.Delta2.^2./(4*(A.Delta2+2*A.p./A.m))-A.t)<1e-12));
assert(all(round([min(details.slopes.slope) max(details.slopes.slope)],2)==[-0.59 -0.51]));
u = B(B.configuration=="U4" & B.t==4,:);
assert(isequal([u.involving_smallest u.total_errors],[193 379;263 346]));
signals = details.signals;
s = signals(signals.configuration=="U4" & signals.p==1200 & signals.t==4,:);
assert(max(s.rho_kl_squared(s.k==1))<4.25 && min(s.rho_kl_squared(s.k~=1))>5.44);
assert(isequal(C.exact(C.x==1.25),[48;6]));
assert(all(C.pair_cutoff(C.configuration=="A")==1));
assert(all(abs(C.global_cutoff-1.768930868369)<1e-11));
assert(all(C.wilson_lower<=C.exact_fraction & C.wilson_upper>=C.exact_fraction));
assert(sum(D.completed)==529 && sum(D.joint_n)==528 && sum(D.original_n)==699);
assert(all(D.displayed_n==50-(D.K==10 & D.t==14)));
assert(all(D.lloyd_changed==0) && all(D.copo_changed(D.K==10)==0));
assert(isequal(isnan(D.copo_mean_pct),D.K==10));
assert(all(D.sdp_mean_pct<D.spectral_mean_pct));
assert(sum(comparison.methods.successful(comparison.methods.method=="spectral"))==700);

% Alignment is invariant to permutations. COPO must stop at a singular fit.
truth = [1;1;2;2;3;3];
for useAssignment = [false true]
    [n,z] = align_labels([2;2;3;3;1;1],truth,useAssignment);
    assert(n==0 && isequal(z,truth));
end
[z,status,changed] = lloyd_refinement([0 1 9 10],2,[1 2 2 2]);
assert(status=="ok" && changed==1 && isequal(z,[1;1;2;2]));
[~,status] = copo_refinement(eye(4,2),[1;1;2;2]);
assert(status=="insufficient_size");
fprintf('All reference checks passed.\n');
end
