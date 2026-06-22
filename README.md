# Modulation Recognition & BER Toolkit

A compact, self-contained **MATLAB** toolkit for simulating digital modulation
schemes over an AWGN channel and for studying **adaptive-threshold automatic
modulation recognition (AMR)** with metaheuristic optimization.

Everything here is generated from scratch by the included scripts — run them and
you get every figure below. **No add-on toolboxes are required** (the Q-function
is implemented with `erfc`), so the scripts run on a base MATLAB install.

---

## What's inside

### 1. `ber-modulation/` — Digital modulation & BER

`generate_all_figures.m` simulates **BPSK, QPSK, and 16-QAM** over an additive
white Gaussian noise (AWGN) channel and produces:

| Figure | Shows |
|--------|-------|
| `ber_snr.png` | Bit-error-rate vs SNR for all three schemes, Monte-Carlo simulation overlaid with closed-form theory |
| `constellation_clean.png` | Ideal (noise-free) constellation diagrams |
| `bpsk_snr_grid.png` | BPSK received signal at −10/0/10/20 dB |
| `qpsk_snr_grid.png` | QPSK constellation spreading with decreasing SNR |
| `qam16_snr_grid.png` | 16-QAM constellation spreading with decreasing SNR |
| `waveform_clean_noisy.png` | BPSK waveform before and after the AWGN channel |

The simulated BER tracks the theoretical curves closely; BPSK and QPSK share the
same BER, while 16-QAM trades bit rate for a higher SNR requirement.

<p align="center">
  <img src="ber-modulation/figures/ber_snr.png" width="46%">
  <img src="ber-modulation/figures/constellation_clean.png" width="46%">
</p>
<p align="center">
  <img src="ber-modulation/figures/qpsk_snr_grid.png" width="46%">
  <img src="ber-modulation/figures/waveform_clean_noisy.png" width="46%">
</p>

### 2. `threshold-optimization/` — Adaptive AMR with GA & PSO

`amr_optimization.m` frames BPSK-vs-QPSK recognition as a **1-D decision-threshold
optimization** on a single discriminative feature (the imaginary-component energy
ratio, ≈0 for BPSK and ≈0.5 for QPSK). The optimal threshold is found with two
self-contained metaheuristics — a real-coded **Genetic Algorithm** and **Particle
Swarm Optimization** — and their behaviour is compared across SNR:

| Figure | Shows |
|--------|-------|
| `fig7_system_diagram.png` | Block diagram of the AMR pipeline with the GA/PSO optimizer |
| `fig1_best_cost.png` | Best classification error vs iteration (convergence) |
| `fig2_avg_cost.png` | Average population/swarm error vs iteration |
| `fig3_threshold_snr.png` | Optimal threshold vs SNR (why it must be adaptive) |
| `fig4_error_snr.png` | Final classification error vs SNR (with error bars over Monte-Carlo runs) |
| `fig5_feature_dist_0dB.png`, `fig5_feature_dist_10dB.png` | Feature distributions and the separating threshold |
| `fig6_constellations.png` | BPSK/QPSK constellations, clean vs noisy |
| `fig8_waveform.png` | BPSK waveform, clean vs noisy |

`generate_supporting_figures.m` produces the feature-distribution, constellation,
block-diagram and waveform figures (Figs 5–8).

<p align="center">
  <img src="threshold-optimization/figures/fig7_system_diagram.png" width="92%">
</p>
<p align="center">
  <img src="threshold-optimization/figures/fig1_best_cost.png" width="46%">
  <img src="threshold-optimization/figures/fig3_threshold_snr.png" width="46%">
</p>
<p align="center">
  <img src="threshold-optimization/figures/fig5_feature_dist_0dB.png" width="46%">
  <img src="threshold-optimization/figures/fig4_error_snr.png" width="46%">
</p>

Both optimizers converge to a low-error threshold; the optimal threshold shifts
with SNR, which is exactly why a fixed, hand-tuned threshold is brittle and an
adaptive one is worth the search.

---

## Requirements

- **MATLAB R2020a or newer** (uses `exportgraphics`). Developed and tested on R2024b.
- **No additional toolboxes** — base MATLAB only.

## Running it

Each script is self-contained and writes its PNGs into a local `figures/` folder:

```matlab
% Digital modulation & BER figures
run('ber-modulation/generate_all_figures.m')

% Adaptive-threshold optimization (GA vs PSO)
run('threshold-optimization/amr_optimization.m')

% Supporting figures (feature distributions, constellations, diagrams)
run('threshold-optimization/generate_supporting_figures.m')
```

The optimization script also writes `amr_results.mat` with all numerical results.
The GA/PSO and supporting scripts fix the RNG seed for reproducibility; the BER
script does not, so its Monte-Carlo curves vary slightly run to run.

## Repository layout

```
modulation-ber-toolkit/
├── ber-modulation/
│   ├── generate_all_figures.m
│   └── figures/                # BER, constellations, waveforms
└── threshold-optimization/
    ├── amr_optimization.m      # GA + PSO threshold search
    ├── generate_supporting_figures.m
    └── figures/                # convergence, threshold-vs-SNR, features
```

## License

Released under the [MIT License](LICENSE).
