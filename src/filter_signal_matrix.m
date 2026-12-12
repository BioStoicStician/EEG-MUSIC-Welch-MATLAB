function filtered_matrix_local = filter_signal_matrix(raw_data_matrix_local, cfg)
% FILTER_SIGNAL_MATRIX  Apply 50 Hz IIR notch + FIR bandpass filter to each EEG channel.

    if nargin < 2
        cfg = config_default();
    end

    notch_filter = designfilt('bandstopiir', ...
        'FilterOrder', 2, ...
        'HalfPowerFrequency1', cfg.notch_band(1), ...
        'HalfPowerFrequency2', cfg.notch_band(2), ...
        'DesignMethod', 'butter', ...
        'SampleRate', cfg.fs);

    nyquist = cfg.fs / 2;
    bp_filter = fir1(cfg.fir_order, cfg.bandpass_hz / nyquist, 'bandpass');

    [number_of_channels_local, signal_len_local] = size(raw_data_matrix_local);
    filtered_matrix_local = zeros(number_of_channels_local, signal_len_local);

    for channel = 1:number_of_channels_local
        notch_filtered = filtfilt(notch_filter, double(raw_data_matrix_local(channel, :)));
        filtered_matrix_local(channel, :) = filter(bp_filter, 1, notch_filtered);
    end
end
