function timing_table = run_eeg_spectral_pipeline(dataset_dir, output_dir, cfg)
% RUN_EEG_SPECTRAL_PIPELINE  End-to-end batch MATLAB EEG spectral extraction pipeline.
%
%   Usage:
%       addpath('src');
%       timing = run_eeg_spectral_pipeline('/path/to/SEED_Dataset', '/path/to/Output');
%
%   Expected input layout:
%       <dataset_dir>/<subject_folder>/<Negative|Neutral|Positive>/*.mat

    this_dir = fileparts(mfilename('fullpath'));
    addpath(fullfile(this_dir, 'src'));

    if nargin < 3
        cfg = config_default(dataset_dir, output_dir);
    end

    if strlength(cfg.dataset_dir) == 0 || ~isfolder(cfg.dataset_dir)
        error('EEG-MUSIC-Welch-MATLAB:InvalidDatasetDir', ...
            'Dataset directory not found: %s', cfg.dataset_dir);
    end

    subjects = dir(cfg.dataset_dir);
    subjects = subjects([subjects.isdir] & ~startsWith({subjects.name}, '.'));

    log_rows = {};

    for s = 1:numel(subjects)
        subj_name = subjects(s).name;
        fprintf('\n==============================================================\n');
        fprintf('  Subject [%d/%d]: %s\n', s, numel(subjects), subj_name);
        fprintf('==============================================================\n');

        for e = 1:numel(cfg.emotion_folders)
            emotion = char(cfg.emotion_folders(e));
            read_dir = fullfile(char(cfg.dataset_dir), subj_name, emotion);
            if ~isfolder(read_dir)
                fprintf('  [SKIP] Missing folder: %s\n', read_dir);
                continue;
            end

            music_out_dir = fullfile(char(cfg.output_dir), 'music', subj_name, emotion);
            welch_out_dir = fullfile(char(cfg.output_dir), 'welch', subj_name, emotion);
            if ~isfolder(music_out_dir), mkdir(music_out_dir); end
            if ~isfolder(welch_out_dir), mkdir(welch_out_dir); end

            mat_files = dir(fullfile(read_dir, '*.mat'));
            for f = 1:numel(mat_files)
                fname = mat_files(f).name;
                fpath = fullfile(read_dir, fname);
                [~, stem, ~] = fileparts(fname);

                fprintf('  [%s | %d/%d] %s ...\n', emotion, f, numel(mat_files), fname);
                data_struct = load(fpath);
                raw_matrix = data_struct.(char(cfg.mat_var_name));

                tic;
                pca_matrix = extract_regional_pca(raw_matrix, cfg);
                extract_time = toc;

                [music_tbl, welch_tbl, welch_time, music_time] = compute_spectra(pca_matrix, cfg);

                writetable(music_tbl, fullfile(music_out_dir, [stem, '_music.csv']));
                writetable(welch_tbl, fullfile(welch_out_dir, [stem, '_welch.csv']));

                log_rows(end + 1, :) = {subj_name, emotion, fname, extract_time, welch_time, music_time}; %#ok<AGROW>
            end
        end
    end

    timing_table = cell2table(log_rows, ...
        'VariableNames', {'Subject', 'Condition', 'File', 'FilterPCA_Sec', 'Welch_Sec', 'MUSIC_Sec'});

    if ~isfolder(char(cfg.output_dir)), mkdir(char(cfg.output_dir)); end
    writetable(timing_table, fullfile(char(cfg.output_dir), 'pipeline_timing_log.csv'));
    fprintf('\n[EEG-MUSIC-Welch-MATLAB] Pipeline complete. Log saved to %s\n', ...
        fullfile(char(cfg.output_dir), 'pipeline_timing_log.csv'));
end
