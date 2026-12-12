function cfg = config_default(dataset_dir, output_dir)
% CONFIG_DEFAULT  Return default configuration struct for EEG-MUSIC-Welch-MATLAB.
%
%   cfg = config_default('/path/to/SEED_Dataset', '/path/to/Transformed_Dataset')

    if nargin < 1 || strlength(string(dataset_dir)) == 0
        dataset_dir = "";
    end
    if nargin < 2 || strlength(string(output_dir)) == 0
        output_dir = fullfile(fileparts(char(dataset_dir)), "Transformed_Dataset");
    end

    cfg.dataset_dir = string(dataset_dir);
    cfg.output_dir  = string(output_dir);
    cfg.mat_var_name = "ch";
    cfg.emotion_folders = ["Negative", "Neutral", "Positive"];

    % Sampling & filter parameters
    cfg.fs = 200;                      % Sampling frequency (Hz)
    cfg.notch_band = [48, 52];         % 50 Hz power-line notch (Hz)
    cfg.bandpass_hz = [8, 40];         % Alpha–Gamma FIR bandpass (Hz)
    cfg.fir_order = 500;               % FIR filter order
    cfg.reduce_overshoot = false;      % Optional channel rejection > overshoot_uv
    cfg.overshoot_uv = 5000;

    % Cortical region channel indices (62-channel SEED montage)
    cfg.regions.prefrontal = 1:5;
    cfg.regions.frontal    = 6:14;
    cfg.regions.central    = 25:31;
    cfg.regions.parietal   = 42:50;
    cfg.regions.occipital  = [51:57, 59:61];

    % Spectral estimation parameters (Welch & MUSIC)
    cfg.window_length = 50;
    cfg.overlap_sample = 25;
    cfg.dft_points = 600;
    cfg.music_subspace_dim = 3;        % p = 2 * subspace_dim = 6
    cfg.music_threshold = 1.1;
    cfg.dft_bin_start = 6;             % Trimmed frequency range (~1.67–44 Hz)
    cfg.dft_bin_end = 133;
end
