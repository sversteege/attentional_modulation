function [T, group] = compute_ami_pairs(varargin)
% COMPUTE_AMI_PAIRS  Compute attentional modulation index (MI) and ROC from variable-length traces.
%
% Usage:
%   [T, group] = compute_ami_pairs(A1, B1, A2, B2, ..., Ak, Bk)
%
% Each input Ai or Bi is an [n_i x 2] matrix:
%   col1 = time (seconds), col2 = signal (%-signal change)
% Inputs must come in PAIRS: (Attend, Unattend) for each case.
%
% Behavior:
% - Automatically detects large gaps in time within each input and splits
%   into blocks. A mean is computed per block, and then block-means are
%   averaged equally to produce the condition mean (no duration bias).
%
% Returns:
%   T      - table with per-pair MI and ROC:
%              Pair, MeanAttend, MeanUnattend, MI, ROC_percent
%   group  - struct with group averages and SEMs across pairs:
%              meanMI, semMI, meanROC, semROC
%
% Notes:
% - MI = (A - B) / (A + B)
% - ROC (%) = 200*MI / (1 - MI)

    % -------- settings for gap detection --------
    % A gap is any dt > GAP_FACTOR * median(dt) (per trace).
    GAP_FACTOR = 40;  % tweak if needed

    % -------- sanity checks --------
    nIn = numel(varargin);
    if mod(nIn, 2) ~= 0
        error('Inputs must come in pairs: (Attend1, Unattend1, Attend2, Unattend2, ...).');
    end
    nPairs = nIn / 2;

    Pair         = (1:nPairs).';
    MeanAttend   = zeros(nPairs,1);
    MeanUnattend = zeros(nPairs,1);
    MI           = zeros(nPairs,1);
    ROC_percent  = zeros(nPairs,1);

    for k = 1:nPairs
        A = varargin{2*k-1};  % [t, s]
        B = varargin{2*k};    % [t, s]

        if size(A,2) ~= 2 || size(B,2) ~= 2
            error('Each input must be an [n x 2] matrix: [time, signal].');
        end

        % --- per-block means (split by large gaps), then average blocks equally ---
        meanA = mean_over_blocks(A(:,1), A(:,2), GAP_FACTOR);
        meanB = mean_over_blocks(B(:,1), B(:,2), GAP_FACTOR);

        % --- AMI & ROC ---
        mi  = (meanA - meanB) / (meanA + meanB);
        roc = (200 * mi) / (1 - mi);

        MeanAttend(k)   = meanA;
        MeanUnattend(k) = meanB;
        MI(k)           = mi;
        ROC_percent(k)  = roc;
    end

    T = table(Pair, MeanAttend, MeanUnattend, MI, ROC_percent);

    % -------- group (mean over conditions/pairs) --------
    group.meanMI  = mean(MI);
    group.semMI   = std(MI) / sqrt(nPairs);
    group.meanROC = mean(ROC_percent);
    group.semROC  = std(ROC_percent) / sqrt(nPairs);
end

% ---- helper: average trace over time span
function m = time_average(t, s)
    [t, idx] = sort(t, 'ascend');
    s = s(idx);
    if numel(t) < 2
        error('Each trace must contain at least two time samples.');
    end
    dt = max(t) - min(t);
    if dt <= 0
        error('Time vector must span a positive interval.');
    end
    m = trapz(t, s) / dt;
end

% ---- helper: split by large gaps, average each block, then average blocks equally
function m = mean_over_blocks(t, s, gapFactor)
    t = t(:); s = s(:);
    if numel(t) < 2
        error('Each trace must contain at least two time samples.');
    end

    dt = diff(t);
    med_dt = median(dt) %sanity check
    if med_dt <= 0
        % Fallback: treat as one block
        m = time_average(t, s);
        return
    end

    gap_mask = dt > (gapFactor * med_dt);
    % indices where a new block starts (after a large gap)
    cut_idx = find(gap_mask);

    % build block boundaries
    starts = [1; cut_idx + 1] %sanity check
    ends   = [cut_idx; numel(t)]

    nBlocks = numel(starts);
    block_means = zeros(nBlocks,1);
    for b = 1:nBlocks
        ii = starts(b):ends(b);
        if numel(ii) >= 2
            block_means(b) = time_average(t(ii), s(ii));
        else
            % single point block (ignore — or treat as that value)
            block_means(b) = s(ii); % minimal bias if single sample sneaks in
        end
    end

    % equal-weight average across blocks
    m = mean(block_means);
end
