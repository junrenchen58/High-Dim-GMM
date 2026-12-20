function run_all()
%RUN_ALL Run the three experiments from scratch or resume saved checkpoints.
% Fit comparison methods first so Figure 2 can use the shared SDP results.
run_experiment3();
run_experiment1();
run_experiment2();
end
