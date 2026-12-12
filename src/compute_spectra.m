function [music_table, welch_table, welch_time, music_time] = compute_spectra(filtered_matrix_local, cfg)
% COMPUTE_SPECTRA  Compute trimmed Welch PSD and MUSIC pseudospectrum tables.

    if nargin < 2
        cfg = config_default();
    end

    num_channels = size(filtered_matrix_local, 1);

    % Welch PSD
    tic;
    [ch1_welch, freq_welch] = transform_welch(filtered_matrix_local(1, :), cfg);
    welch_mat = zeros(numel(freq_welch), num_channels + 1);
    welch_mat(:, 1) = freq_welch;
    welch_mat(:, 2) = ch1_welch;
    for ch = 2:num_channels
        [welch_vec, ~] = transform_welch(filtered_matrix_local(ch, :), cfg);
        welch_mat(:, ch + 1) = welch_vec;
    end
    welch_time = toc;

    % MUSIC pseudospectrum
    tic;
    [ch1_music, freq_music] = transform_music(filtered_matrix_local(1, :), cfg);
    music_mat = zeros(numel(freq_music), num_channels + 1);
    music_mat(:, 1) = freq_music;
    music_mat(:, 2) = ch1_music;
    for ch = 2:num_channels
        [music_vec, ~] = transform_music(filtered_matrix_local(ch, :), cfg);
        music_mat(:, ch + 1) = music_vec;
    end
    music_time = toc;

    col_names = [{'f'}, arrayfun(@(k) sprintf('ch_%d', k), 1:num_channels, 'UniformOutput', false)];
    welch_table = array2table(welch_mat, 'VariableNames', col_names);
    music_table = array2table(music_mat, 'VariableNames', col_names);
end


function [welch_spectrum, frequency_series] = transform_welch(signal, cfg)
    [raw_welch, raw_freq] = pwelch( ...
        signal, cfg.window_length, cfg.overlap_sample, cfg.dft_points, cfg.fs);
    welch_spectrum = raw_welch(cfg.dft_bin_start:cfg.dft_bin_end);
    frequency_series = raw_freq(cfg.dft_bin_start:cfg.dft_bin_end);
end


function [music_spectrum, frequency_series] = transform_music(signal, cfg)
    p = 2 * cfg.music_subspace_dim;
    [raw_music, raw_freq] = pmusic( ...
        signal, [p, cfg.music_threshold], ...
        cfg.dft_points, cfg.fs, cfg.window_length, cfg.overlap_sample);
    music_spectrum = raw_music(cfg.dft_bin_start:cfg.dft_bin_end);
    frequency_series = raw_freq(cfg.dft_bin_start:cfg.dft_bin_end);
end
