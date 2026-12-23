# Structural reliability in MATLAB: Monte Carlo, AK-MCS and multi-task GPs

Research code from my undergraduate work at NUST (December 2022 to mid 2023) on estimating the **probability of failure** `pf = P(g(X) < 0)` of a structure, where `g` is a limit-state function and `X` are random inputs. The aim was to replace expensive brute-force Monte Carlo with a Kriging (Gaussian process) surrogate that is refined only where it matters, and then to extend that to two failure modes at once.

**Status: the study closed in mid 2023. The scripts were corrected in December 2026** (see [Corrections](#corrections-december-2026)). The original 2022-23 code is in the git history.

## Results

Run in MATLAB R2026b with the Statistics and Machine Learning Toolbox, fixed random seed (`rng(1)`).

| Problem | Method | pf | True-model calls |
|---|---|---|---|
| `g = X1 - X2` | exact | 0.1855 | |
| | Monte Carlo | 0.1855 | 1,000,000 |
| | AK-MCS | 0.1855 | 28 |
| Cantilever beam | Monte Carlo | 0.0403 | 100,000 |
| | AK-MCS | 0.0403 | 17 |
| Two failure modes, mode 1 | Monte Carlo | 0.1855 | 1,000,000 |
| | AK-MCS | 0.1855 | 35 for both modes |
| Two failure modes, mode 2 | Monte Carlo | 0.5833 | 1,000,000 |
| | AK-MCS | 0.5833 | (same 35) |

Each AK-MCS run is compared with plain Monte Carlo on the same samples. The beam estimate depends on which 100,000 samples are drawn: `q2` gives 0.0418 and the runs above 0.0403, a spread consistent with sampling error.

## 1. Monte Carlo simulation (`monte-carlo/`), Dec 2022

| Problem | Limit state |
|---|---|
| Q1, two normal variables | `g = X1 - X2`, X1 ~ N(120, 20²), X2 ~ N(100, 10²) |
| Q2, cantilever beam tip displacement | `g = D - 4L³/(Ewt) · sqrt((Py/t²)² + (Px/w²)²)` with random loads Px ~ N(500, 100²), Py ~ N(1000, 100²); D = 3, E = 30·10⁶, L = 100, w = 2, t = 4 |

Run `q1_two_variable_limit_state.m`, `q2_cantilever_tip_displacement.m` or `check_results.m`.

## 2. AK-MCS: Kriging-assisted Monte Carlo (`ak-mcs/`), 2023

Active-learning Kriging with Monte Carlo (AK-MCS, Echard, Gayton and Lemaire, 2011): draw one Monte Carlo population, fit a Kriging model to a few Latin hypercube samples, predict the population, evaluate the true model where the surrogate is least sure (smallest `U = |mu| / sigma`), refit, and stop when `min U >= 2`. The probability of failure is then counted on the surrogate.

| File | Status |
|---|---|
| `akmcs_v2_single_output.m` | One failure mode, on the two-variable problem and the beam. |
| `akmcs_v3_two_outputs_attempt.m` | Two failure modes, one surrogate per mode. The two modes are simple test functions, and every sample that fails mode 1 also fails mode 2. |
| `akmcs_v1_first_attempt.m` | First draft, kept as history with a note added on top. Does not run. |

Run the scripts from inside `ak-mcs/`.

## 3. Multi-task Gaussian process (`mtgp/`), 2023: set up, not integrated, not runnable

To model both limit states jointly, `mtgp_two_task_model.m` sets up a two-task GP (task covariance of full rank, squared-exponential input kernel) on the same Latin hypercube training data, using Edwin Bonilla's MTGP package for MATLAB (multi-task GP prediction, Bonilla, Chai and Williams, NIPS 2007). The package and my modified copy of its toy example are not included here because they are not my code. The script sets up training, hyperparameter learning and prediction, but was never connected back into the AK-MCS loop. It is unfinished and untested: `x` and `Y` are used in the prediction and plotting steps without being defined, and it stops with a message if the package is missing.

## Corrections, December 2026

| Where | Was | Now |
|---|---|---|
| Q1 | 20 samples | 1,000,000 samples, compared with the exact value |
| Q2 | recomputed all samples inside a loop | computed once |
| All runs | no seed, or the legacy seed syntax | `rng(1)` |
| AK-MCS Kriging | DACE toolbox (not included, so the scripts did not run) | MATLAB `fitrgp` |
| AK-MCS learning function | `abs(mu / MSE)` | `abs(mu) / sqrt(MSE)` |
| AK-MCS population | redrawn every round, no iteration limit in v2 | one fixed population, iteration limit |
| `lhsnorm` calls | standard deviation passed where MATLAB expects a variance | variance passed |
| Two-output script | one `min` over two columns returned two samples | one surrogate per mode, one sample per round |

An earlier version of this README said DACE cannot fit two outputs. Its manual says it can, with shared correlation parameters.

## Where it stopped

Open: putting the multi-task model inside the active-learning loop with a stopping rule over both tasks.
