# Structural reliability in MATLAB: Monte Carlo, AK-MCS and multi-task GPs

Research code from my undergraduate work at NUST (December 2022 to mid 2023) on estimating the **probability of failure** `pf = P(g(X) < 0)` of a structure, where `g` is a limit-state function and `X` are random inputs. The aim was to replace expensive brute-force Monte Carlo with a Kriging (Gaussian process) surrogate that is refined only where it matters, and then to extend that to two failure modes at once.

**Status: closed (mid 2023).** A three-stage study, kept as a research log.

## Findings

1. **Crude Monte Carlo was validated against the exact answer** for a two-variable limit state (pf 0.1856 vs. 0.1855) and applied to a cantilever beam with random loads (pf about 0.040). Reproduced in 2026 with `monte-carlo/check_results.m`.
2. **AK-MCS was implemented for a single failure mode** with the DACE Kriging toolbox: Latin hypercube start, active learning on a Monte Carlo population, stopping at `min U >= 2`.
3. **Extending AK-MCS to two failure modes exposed a structural limit**: DACE fits one independent surrogate per output, so the two limit states cannot share information. This pointed to a multi-task Gaussian process, which was set up as the next model. The study closed at that point.

## 1. Monte Carlo simulation (`monte-carlo/`), Dec 2022: working

Two textbook problems, solved by crude Monte Carlo sampling.

| Problem | Limit state | Result |
|---|---|---|
| Q1, two normal variables | `g = X1 - X2`, X1 ~ N(120, 20²), X2 ~ N(100, 10²) | pf = 0.1856 with 10⁶ samples; exact value 0.1855 |
| Q2, cantilever beam tip displacement | `g = D - 4L³/(Ewt) · sqrt((Py/t²)² + (Px/w²)²)` with random loads Px ~ N(500, 100²), Py ~ N(1000, 100²) | pf ≈ 0.040 with 10⁵ samples |

The original scripts are kept as written. `q1_two_variable_limit_state.m` uses only 20 samples (a first test), and `q2_cantilever_tip_displacement.m` recomputes the whole sample vector inside its loop, which gives the right answer but scales quadratically. `check_results.m` (added in 2026) reproduces the numbers above with vectorised code and runs in MATLAB or GNU Octave.

## 2. AK-MCS: Kriging-assisted Monte Carlo (`ak-mcs/`), 2023

Active-learning Kriging with Monte Carlo (AK-MCS, Echard, Gayton and Lemaire, 2011): fit a Kriging model to a few Latin hypercube samples, evaluate it on a large Monte Carlo population, add the point the model is least sure about (smallest learning function `U`), refit, and stop when `min U >= 2`. The probability of failure is then counted on the surrogate instead of the true model.

| File | Status |
|---|---|
| `akmcs_v1_first_attempt.m` | First draft; uses variables before defining them, kept to show the progression. |
| `akmcs_v2_single_output.m` | Complete loop for one limit state, using the DACE toolbox (`dacefit`, `predictor`). |
| `akmcs_v3_two_outputs_attempt.m` | Extension to two limit states. Stops with an error: DACE fits one surrogate per output, so a two-column `Y` does not work. This is what led to stage 3. |

Known issue in v2 and v3: the learning function is computed as `|mu| / MSE`, while AK-MCS defines it as `|mu| / sigma` with `sigma = sqrt(MSE)`.

AK-MCS has not been re-run since 2023; the scripts are kept as they were. Requirements: the DACE Kriging toolbox for MATLAB (Lophaven, Nielsen and Søndergaard, DTU 2002), not included here. `lhsnorm` is in MATLAB's Statistics Toolbox; `octave-compat/lhsnorm.m` provides it for Octave.

## 3. Multi-task Gaussian process (`mtgp/`), 2023: set up, not integrated

To model both limit states jointly, `mtgp_two_task_model.m` sets up a two-task GP (task covariance of full rank, squared-exponential input kernel) on the same Latin hypercube training data, using Edwin Bonilla's MTGP package for MATLAB (multi-task GP prediction, Bonilla, Chai and Williams, NIPS 2007). The package and my modified copy of its toy example are not included here because they are not my code. The script sets up training, hyperparameter learning and prediction, but was never connected back into the AK-MCS loop.

## Where it stopped

The study ended when the undergraduate project closed. Picking it up would mean fixing the learning function, putting the multi-task model inside the active-learning loop with a stopping rule over both tasks, and comparing the number of true-model calls against crude Monte Carlo at equal accuracy.
