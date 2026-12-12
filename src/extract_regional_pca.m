function extracted_data_matrix_local = extract_regional_pca(raw_data_matrix_local, cfg)
% EXTRACT_REGIONAL_PCA  Filter 5 cortical regions and extract 1st PCA component per region.
%
%   Regions: Prefrontal, Frontal, Central, Parietal, Occipital -> 5 x N matrix.

    if nargin < 2
        cfg = config_default();
    end

    region_names = {'prefrontal', 'frontal', 'central', 'parietal', 'occipital'};
    extracted_rows = cell(numel(region_names), 1);

    for r = 1:numel(region_names)
        idx = cfg.regions.(region_names{r});
        raw_region_local = raw_data_matrix_local(idx, :);
        filtered_region_local = filter_signal_matrix(raw_region_local, cfg);

        if cfg.reduce_overshoot
            filtered_region_local = reduce_overshoot_channels(filtered_region_local, cfg.overshoot_uv);
        end

        [~, score_local] = pca(transpose(filtered_region_local), 'NumComponents', 1);
        extracted_rows{r} = transpose(score_local);
    end

    extracted_data_matrix_local = vertcat(extracted_rows{:});
end


function reduced_matrix_local = reduce_overshoot_channels(data_matrix_local, threshold_uv)
    keep_mask = max(abs(data_matrix_local), [], 2) <= threshold_uv;
    if any(keep_mask)
        reduced_matrix_local = data_matrix_local(keep_mask, :);
    else
        reduced_matrix_local = data_matrix_local;
    end
end
