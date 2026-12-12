# EEG-MUSIC-Welch-MATLAB — Batch Cortical-Region PCA, MUSIC & Welch EEG Spectral Pipeline

[![License: MIT](https://img.shields.io/badge/License-MIT-teal.svg)](LICENSE)
[![MATLAB](https://img.shields.io/badge/MATLAB-R2018a%2B-orange.svg)](https://www.mathworks.com/)
[![Toolbox](https://img.shields.io/badge/Toolboxes-Signal%20Processing%20%2B%20Statistics-blue.svg)](#requirements)

**EEG-MUSIC-Welch-MATLAB** is a modular, cross-platform MATLAB preprocessing and spectral feature-extraction pipeline designed for multi-channel emotion EEG datasets (such as the 62-channel **SEED** dataset). It groups scalp electrodes into five anatomical cortical regions, applies zero-phase notch and FIR bandpass filtering, extracts the first Principal Component (PCA) per region, and computes dual **MUSIC pseudospectrum** (`pmusic`) and **Welch PSD** (`pwelch`) CSV feature tables with automated timing logs.

> **Free to Use:** Released under the [MIT License](LICENSE) — free to use, modify, and redistribute for academic or commercial signal-processing research.

---

## Method Overview

![EEG Spectral Preprocessing Method](docs/Method.jpg)

```text
Raw 62-ch EEG (.mat, fs = 200 Hz)
  ├─ 5 Cortical Regions: Prefrontal (1–5), Frontal (6–14),
  │  Central (25–31), Parietal (42–50), Occipital (51–57, 59–61)
  ├─ 50 Hz Butterworth IIR Notch (48–52 Hz) + Order-500 FIR Bandpass (8–40 Hz)
  ├─ Per-Region 1st Principal Component (PCA) → 5 × N compact matrix
  └─ Dual Spectral Estimation (NFFT = 600, window = 50, overlap = 25, bins 6–133)
       ├── Welch PSD (`pwelch`)   → <output>/welch/<subject>/<condition>/*_welch.csv
       └── MUSIC PSD (`pmusic`)   → <output>/music/<subject>/<condition>/*_music.csv
```

---

## Requirements

- **MATLAB** R2018a or newer
- **Signal Processing Toolbox** (`designfilt`, `filtfilt`, `fir1`, `pwelch`, `pmusic`)
- **Statistics and Machine Learning Toolbox** (`pca`)

---

## Expected Input Layout

```text
SEED_Dataset/
├── Subject_01/
│   ├── Negative/*.mat   (contains matrix variable `ch`, channels × samples)
│   ├── Neutral/*.mat
│   └── Positive/*.mat
└── Subject_02/
    └── ...
```

---

## Usage

```matlab
% Default SEED configuration
timing = run_eeg_spectral_pipeline('/path/to/SEED_Dataset', '/path/to/Transformed_Dataset');

% Or customize parameters first
addpath('src');
cfg = config_default('/path/to/SEED_Dataset', '/path/to/Transformed_Dataset');
cfg.reduce_overshoot = true;     % Reject channels exceeding 5000 uV
cfg.bandpass_hz = [4, 45];       % Custom passband (Hz)
timing = run_eeg_spectral_pipeline(cfg.dataset_dir, cfg.output_dir, cfg);
```

Each output CSV contains columns `f, ch_1, ch_2, ch_3, ch_4, ch_5` (frequency axis + 5 cortical region PC spectra), and `pipeline_timing_log.csv` summarizes per-trial execution times.

---

## Project Structure

```text
EEG-MUSIC-Welch-MATLAB/
├── run_eeg_spectral_pipeline.m   # Main cross-platform batch runner
├── src/
│   ├── config_default.m          # Centralized DSP & channel-montage config
│   ├── filter_signal_matrix.m    # 50 Hz notch + FIR bandpass filter
│   ├── extract_regional_pca.m    # 5-region cortical grouping & PCA reduction
│   └── compute_spectra.m         # Dual Welch PSD & MUSIC pseudospectrum
├── docs/
│   ├── Method.jpg                # Pipeline workflow schematic
│   ├── Sample_Log_1.PNG
│   └── Sample_Log_2.PNG
├── LICENSE                       # MIT License (free to use)
└── README.md
```

---

## Citation & Associated Publication

This preprocessing pipeline was used in the following peer-reviewed study. If you use this repository in your research, please cite:

> **Hossain, S. A.**, Rahman, M. A., Chakrabarty, A., Rashid, M. A., Kuwana, A., & Kobayashi, H. (2023). Emotional State Classification from MUSIC-Based Features of Multichannel EEG Signals. *Bioengineering*, 10(1), 99. https://doi.org/10.3390/bioengineering10010099 ([MDPI](https://www.mdpi.com/2306-5354/10/1/99))

```bibtex
@article{hossain2023music_eeg,
  author  = {Hossain, Sakib Abrar and Rahman, Md. Asadur and Chakrabarty, Amitabha and Rashid, Mohd Abdur and Kuwana, Anna and Kobayashi, Haruo},
  title   = {Emotional State Classification from MUSIC-Based Features of Multichannel EEG Signals},
  journal = {Bioengineering},
  year    = {2023},
  volume  = {10},
  number  = {1},
  pages   = {99},
  doi     = {10.3390/bioengineering10010099}
}
```

## License

MIT License — completely free to use, modify, and distribute. See [LICENSE](LICENSE).
