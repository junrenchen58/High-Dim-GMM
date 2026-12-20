# High-Dim-GMM

**Sharp Partial Recovery Guarantees in High-Dimensional Gaussian Mixture Models with a Growing Number of Components**  
Junren Chen and Yun Yang

This repository contains the MATLAB implementation of the three experiments in Section 3. You can reconstruct Figures 1–4 from the supplied data or repeat the simulations with the original random seeds.

## Reproduce the figures

Open MATLAB in the repository root and run

```matlab
setup_project
plot_all
```

This uses [MATLAB](https://www.mathworks.com/products/matlab.html) alone. Use R2025a or later for the [vector export options](https://www.mathworks.com/help/matlab/ref/exportgraphics.html) in Figure 2. The code reads [data/replicates.csv](data/replicates.csv), computes the summaries and writes four vector PDFs to `output/figures/` and CSV tables to `output/tables/`. It performs no optimization. To check the seed plan, estimators and selected reported values without fitting the models, run `test_reference`.

| Paper section | Figure | Description | MATLAB entry point |
|---|---|---|---|
| 3.1 | 1 | Balanced two-component mixtures, plotted against separation and signal | [plot_figure1](experiment1/plot_figure1.m) |
| 3.1 | 2 | Balanced and unbalanced mixtures with four or six components | [plot_figure2](experiment1/plot_figure2.m) |
| 3.2 | 3 | Exact recovery under two assignments of cluster sizes to centers | [plot_figure3](experiment2/plot_figure3.m) |
| 3.3 | 4 | SDP, hollowed spectral clustering and COPO | [plot_figure4](experiment3/plot_figure4.m) |

Each plotting function also works individually after `setup_project`. To inspect a summary in MATLAB, use `S = figure_data(4);` with the desired figure number.

## Run the simulations

Install [Statistics and Machine Learning Toolbox](https://www.mathworks.com/products/statistics.html) for `kmeans` and `statset`. Install [CVX 2.2.2](https://github.com/cvxr/CVX/releases/tag/2.2.2) separately, following the [CVX installation guide](https://cvxr.com/cvx/doc/install.html). Run `cvx_setup` from the unpacked CVX directory and check that `cvx_solver` lists SDPT3 4.0. Use the bundled SDPT3 without custom solver settings. Return to the repository root.

For a short check, run `setup_project` and then `smoke_test`. This fits all four estimators on one shared six-component dataset and displays the reference row followed by the new row. It uses a separate cache in `output/smoke/`.

For the complete study, run

```matlab
setup_project
run_all
```

Alternatively, choose any of the following commands after `setup_project`.

```matlab
run_experiment1   % Figures 1 and 2
run_experiment2   % Figure 3
run_experiment3   % Figure 4
```

New results go to `output/new/figures/` and `output/new/tables/`. The simulation code generates the design and seeds independently of `data/`. It saves a small checkpoint per dataset in `output/new/checkpoints/` after the SDP and again after comparison methods, if applicable. Run one MATLAB session at a time. To resume, repeat the same command. The runner skips saved outcomes, including unresolved solves. An interrupted computation without a saved outcome restarts with the same seed. To start over or change the implementation, move `output/new/` aside first.

The original serial runs took about **22 hours** in total on a MacBook Pro with an Apple M5 Pro and 24 GB of unified memory. We used MATLAB R2026b Update 1, CVX 2.2.2 (reported as 2.2 build 9) and SDPT3 4.0. Runtime, numerical acceptance and cluster assignments can vary with hardware, solver and MATLAB version.

## Data and interpretation

All settings use 120 observations, unit noise and 50 independent datasets. Figures 1–4 use 1,050, 1,200, 1,200 and 700 datasets, respectively. The balanced four- and six-component cases with $p=1200$ in Figure 2 share 400 datasets with Figure 4. The CSV stores each of the **3,750 distinct datasets** once. `run_all` starts with Experiment 3 so Experiment 1 can read the shared SDP results. If Experiment 1 runs first, Experiment 3 regenerates the same observations and adds the comparison methods to the saved SDP results.

- [src/](src/) contains the [seed plan](src/experiment_plan.m), [population parameters](src/mixture_design.m), simulation, SDP, rounding, optimal label alignment and shared reporting code. The three experiment folders contain the runners, summaries and plots. The comparison estimators are in [experiment3/](experiment3/). Small checks are in [tests/](tests/).
- In the CSV, `B2`, `B4`, `B6` and `B10` denote balanced mixtures. `U4` has sizes (15, 30, 35, 40). Configurations `A` and `B` have sizes (57, 57, 6) and (57, 6, 57). The signal column is $t=\rho_*^2$ for Figures 1, 2 and 4 and $x=d^2/T_L$ for Figure 3. The data seed controls Gaussian draws followed by a column permutation. The two rounding seeds start separate blocks of 50 consecutive Twister seeds.
- Each method has a success indicator and an integer error count after optimal label alignment. A missing count (`NaN`) indicates a failed or inapplicable fit. Exact recovery means zero errors. Figures 1 and 2 show mean fractions, Figure 3 shows exact recovery proportions with pointwise 95% Wilson intervals, and Figure 4 shows percentages. Error bars in Figures 1, 2 and 4 use the sample standard deviation across datasets divided by the square root of the number scored.
- `figure2_slopes.csv` reports least-squares slopes of the natural log of the mean error against the four signal levels, with an intercept. `figure2_signals.csv` gives the squared signal for every pair. In `figure2.csv`, the share involving the smallest cluster counts errors into or out of it after alignment.
- The SDP uses the full Gram matrix, default CVX precision and [numerical checks](src/accept_sdp.m) on the raw solution and solver output. Both rounding procedures use 50 serial K-means++ starts with at most 1,000 iterations each. Spectral clustering uses the scaled eigenvectors of the hollowed Gram matrix. Lloyd updates use the original observations. COPO uses the unscaled eigenvectors, within-cluster covariances normalized by cluster size and four synchronous updates. Cholesky solves evaluate the ordinary inverse without regularization.

For Figure 4, Lloyd's algorithm changed no labels in the 700 runs, so its curve is omitted. COPO completed 529 runs. All 171 failures occurred at $K=10$ when an initial group had at most ten observations and its covariance was singular. Panels (a) and (b) use matched results for all four methods. Panel (c) omits COPO and retains the SDP–spectral pairs regardless of COPO completion. One SDP was unresolved at $K=10$, $t=14$, replicate 42, leaving 49 pairs there and 50 elsewhere. No failed run was replaced. `figure4.csv` gives the plotted comparisons, including the paired spectral-minus-SDP gap. `figure4_methods.csv` separately reports each method's successful sample and the common four-method sample.

## Method references

- X. Chen and Y. Yang (2021), [Cutoff for exact recovery of Gaussian mixture models](https://arxiv.org/abs/2001.01194).
- E. Abbe, J. Fan and K. Wang (2022), [An $\ell_p$ theory of PCA and spectral clustering](https://arxiv.org/abs/2006.14062), Section 3.1.
- Y. Lu and H. H. Zhou (2016), [Statistical and computational guarantees of Lloyd's algorithm and its variants](https://arxiv.org/abs/1612.02099). C. Gao and A. Y. Zhang (2022), *Iterative algorithm for discrete structure recovery*, Annals of Statistics 50, 1066–1094.
- C. Huang and Y. Gu, [Covariance projected spectral clustering for high-dimensional anisotropic mixtures](https://arxiv.org/abs/2502.02580v4), Algorithm 1 and Appendix G.1. We consulted the authors' [R implementation](https://github.com/radioheadtt/COPO/tree/b31eb6af730e606dfbc10b75ae777622f6123256/R) when implementing the Gaussian refinement in MATLAB. No R code is distributed here.
