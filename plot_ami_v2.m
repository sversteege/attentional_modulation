clear all
cd('/Users/samversteege/Documents/Systematic Reviews in Neuroscience/');

%%
rng(10)
%%
data = readtable('attentional_modulations.csv');
data = data(1:25,:);

%%
% --- Settings ---
plotMode  = 'MI';     % 'MI' or 'change'
labelMode = 'on';      % 'hover' (datatip) | 'on' (always show) | 'off'

% --- Extract data ---
switch plotMode
    case 'MI'
        Y = data{:,2};
        yLabelText = 'Attentional Modulation Index (AMI)';
    case 'change'
        Y = data{:,4};
        yLabelText = 'Rate of Change (%)';
    otherwise
        error('Invalid plotMode. Use ''MI'' or ''change''.')
end

% Paper names (first column or 'Paper' column)
if any(strcmpi(data.Properties.VariableNames, 'paper'))
    papers = string(data.paper);
else
    papers = string(data{:,1});
end
% Escape underscores to prevent subscripting
papers = strrep(papers, '_', '\_');

% --- Modality mapping ---
rawType  = string(data{:,5});
modality = lower(strtrim(rawType));

canon = strings(size(modality));
canon(ismember(modality, ["sua","single-unit","single unit","spikes","spike"])) = "SUA";
canon(ismember(modality, ["mua","multi-unit","multi unit"])) = "MUA";
canon(ismember(modality, ["fmri","f mri","bold"])) = "fMRI";
canon(ismember(modality, ["vsdi","vsd","optical","voltage-sensitive dye","voltage sensitive dye"])) = "VSDI";

% --- X positions: 1 = Spiking (SUA/MUA), 2 = Imaging (fMRI/VSDI)
xSpikes  = 1;
xImaging = 2;

% --- Style settings ---
Marker = struct('SUA','^','MUA','o','fMRI','s','VSDI','d');
Color  = struct('SUA',[0.090,0.467,0.702], ...
                'MUA',[0.850,0.325,0.098], ...
                'fMRI',[0.494,0.184,0.556], ...
                'VSDI',[0.466,0.674,0.188]);

% --- Plot ---
figure; hold on
set(gca, 'TickLabelInterpreter', 'none');  % prevent subscripted xticklabels
h = gobjects(0);

mods = ["SUA","MUA","fMRI","VSDI"];
for m = mods
    idx = canon == m;
    if ~any(idx), continue; end

    % Column by family
    x0 = xSpikes;
    if ismember(m, ["fMRI","VSDI"])
        x0 = xImaging;
    end

    xj = x0 + 0.3*(rand(sum(idx),1)-0.5);

    s = scatter(xj, Y(idx), 60, Color.(m), 'filled', ...
        'Marker', Marker.(m), 'DisplayName', char(m));

    % DataTips with paper names
    try
        rows = s.DataTipTemplate.DataTipRows;
        rows(1).Label = 'Column';
        rows(2).Label = yLabelText;
        rows(end+1) = dataTipTextRow('Paper', papers(idx));
        rows(end+1) = dataTipTextRow('Modality', repmat(m, sum(idx), 1));
        s.DataTipTemplate.DataTipRows = rows;
    catch
        datacursormode on
    end

    h(end+1) = s; %#ok<SAGROW>

    % Always-on labels
    if strcmpi(labelMode,'on')
        txt = papers(idx);
        text(xj + 0.03, Y(idx), txt, 'FontSize', 8, ...
            'Interpreter', 'none', ...    % <— prevent subscripts
            'HorizontalAlignment','left', ...
            'VerticalAlignment','middle');
    end
end

% --- Formatting ---
xlim([0.5 2.5])
xticks([xSpikes xImaging])
xticklabels({'Spiking','Imaging'})
ylabel(yLabelText, 'Interpreter', 'none')
%title(['Attentional Modulation by Measurement Type (' plotMode ')'], 'Interpreter','none')
grid on
yline(0, 'k--', 'LineWidth', 1.2);
if ~isempty(h)
    legend(h, 'Location','best', 'Interpreter','none');
end
nicegraph;

if strcmpi(labelMode,'hover')
    datacursormode on
end
