%% Generate supporting figures for the modulation/optimization toolkit
%% Figure 5: Feature distribution (BPSK vs QPSK) with threshold
%% Figure 6: Constellation diagrams (BPSK and QPSK clean vs noisy)
%% Figure 7: System block diagram (text-based)
%% Figure 8: BPSK waveform, clean vs noisy

clear; clc; close all;
rng(1);

figDir = fullfile(fileparts(mfilename('fullpath')), 'figures');
if ~exist(figDir, 'dir'), mkdir(figDir); end

packetLen = 32;

%% ================================================================
%% FIGURE 5: Feature Distribution — BPSK vs QPSK at two SNR levels
%% Shows WHY threshold-based classification works and WHY it
%% needs to be adaptive (distributions shift with SNR)
%% ================================================================
numSamples = 2000;

for snrVal = [0, 10]
    fBPSK = zeros(numSamples, 1);
    fQPSK = zeros(numSamples, 1);

    for k = 1:numSamples
        % BPSK
        b = randi([0 1], packetLen, 1);
        xB = complex(2*b - 1, 0);
        sigPow = mean(abs(xB).^2);
        snrLin = 10^(snrVal/10);
        noisePow = sigPow / snrLin;
        nB = sqrt(noisePow/2) * (randn(size(xB)) + 1i*randn(size(xB)));
        yB = xB + nB;
        fBPSK(k) = mean(imag(yB).^2) / (mean(abs(yB).^2) + eps);

        % QPSK
        b1 = randi([0 1], packetLen, 1);
        b2 = randi([0 1], packetLen, 1);
        xQ = (2*b1 - 1 + 1i*(2*b2 - 1)) / sqrt(2);
        sigPow = mean(abs(xQ).^2);
        noisePow = sigPow / snrLin;
        nQ = sqrt(noisePow/2) * (randn(size(xQ)) + 1i*randn(size(xQ)));
        yQ = xQ + nQ;
        fQPSK(k) = mean(imag(yQ).^2) / (mean(abs(yQ).^2) + eps);
    end

    fig5 = figure('Visible', 'off', 'Position', [100 100 700 450]);
    histogram(fBPSK, 40, 'Normalization', 'pdf', 'FaceColor', [0 0.4470 0.7410], 'FaceAlpha', 0.6, 'EdgeAlpha', 0.3);
    hold on;
    histogram(fQPSK, 40, 'Normalization', 'pdf', 'FaceColor', [0.8500 0.3250 0.0980], 'FaceAlpha', 0.6, 'EdgeAlpha', 0.3);

    % Find approximate optimal threshold (midpoint of means)
    thOpt = (mean(fBPSK) + mean(fQPSK)) / 2;
    xline(thOpt, '--k', 'LineWidth', 2);
    text(thOpt + 0.01, max([max(histcounts(fBPSK,40,'Normalization','pdf')) max(histcounts(fQPSK,40,'Normalization','pdf'))])*0.9, ...
        sprintf('T = %.3f', thOpt), 'FontSize', 11, 'FontWeight', 'bold');

    xlabel('Imaginary Energy Ratio (f)', 'FontSize', 12);
    ylabel('Probability Density', 'FontSize', 12);
    title(sprintf('Feature Distribution: BPSK vs QPSK at SNR = %d dB', snrVal), 'FontSize', 14, 'FontWeight', 'bold');
    legend('BPSK', 'QPSK', 'Optimal Threshold', 'FontSize', 11, 'Location', 'north');
    set(gca, 'FontSize', 11);
    grid on;

    fname = sprintf('fig5_feature_dist_%ddB.png', snrVal);
    exportgraphics(fig5, fullfile(figDir, fname), 'Resolution', 300);
    fprintf('Saved %s\n', fname);
end

%% ================================================================
%% FIGURE 6: Constellation Diagrams — Clean vs Noisy
%% Shows BPSK and QPSK before and after AWGN noise
%% ================================================================
numSyms = 500;

% Generate BPSK and QPSK signals
bBPSK = randi([0 1], numSyms, 1);
txBPSK = complex(2*bBPSK - 1, 0);

b1 = randi([0 1], numSyms, 1);
b2 = randi([0 1], numSyms, 1);
txQPSK = (2*b1 - 1 + 1i*(2*b2 - 1)) / sqrt(2);

% Add noise at SNR = 5 dB
snrVal = 5;
snrLin = 10^(snrVal/10);

sigPowB = mean(abs(txBPSK).^2);
noisePowB = sigPowB / snrLin;
rxBPSK = txBPSK + sqrt(noisePowB/2) * (randn(numSyms,1) + 1i*randn(numSyms,1));

sigPowQ = mean(abs(txQPSK).^2);
noisePowQ = sigPowQ / snrLin;
rxQPSK = txQPSK + sqrt(noisePowQ/2) * (randn(numSyms,1) + 1i*randn(numSyms,1));

fig6 = figure('Visible', 'off', 'Position', [100 100 900 700]);
t = tiledlayout(2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
title(t, 'Constellation Diagrams: Clean vs Noisy (SNR = 5 dB)', 'FontSize', 14, 'FontWeight', 'bold');

nexttile;
plot(real(txBPSK), imag(txBPSK), '.', 'MarkerSize', 15, 'Color', [0 0.4470 0.7410]);
title('BPSK — Ideal', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('In-Phase (I)'); ylabel('Quadrature (Q)');
axis([-2 2 -2 2]); axis square; grid on;

nexttile;
plot(real(rxBPSK), imag(rxBPSK), '.', 'MarkerSize', 8, 'Color', [0 0.4470 0.7410]);
title('BPSK — After AWGN (5 dB)', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('In-Phase (I)'); ylabel('Quadrature (Q)');
axis([-2.5 2.5 -2.5 2.5]); axis square; grid on;

nexttile;
plot(real(txQPSK), imag(txQPSK), 'o', 'MarkerSize', 8, 'LineWidth', 1.5, 'Color', [0.8500 0.3250 0.0980]);
title('QPSK — Ideal', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('In-Phase (I)'); ylabel('Quadrature (Q)');
axis([-2 2 -2 2]); axis square; grid on;

nexttile;
plot(real(rxQPSK), imag(rxQPSK), '.', 'MarkerSize', 8, 'Color', [0.8500 0.3250 0.0980]);
title('QPSK — After AWGN (5 dB)', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('In-Phase (I)'); ylabel('Quadrature (Q)');
axis([-2.5 2.5 -2.5 2.5]); axis square; grid on;

exportgraphics(fig6, fullfile(figDir, 'fig6_constellations.png'), 'Resolution', 300);
fprintf('Saved fig6_constellations.png\n');

%% ================================================================
%% FIGURE 7: System Block Diagram
%% Created programmatically with annotation boxes
%% ================================================================
fig7 = figure('Visible', 'off', 'Position', [100 100 900 300], 'Color', 'w');
ax = axes('Position', [0 0 1 1], 'Visible', 'off');
hold on; axis([0 10 0 3]);

% Box style
boxColor = [0.93 0.95 0.98];
borderColor = [0.2 0.3 0.5];

% Draw boxes
boxes = {
    [0.3 1.0 1.4 1.0], 'Signal Gen.\newline(BPSK/QPSK)';
    [2.0 1.0 1.4 1.0], 'AWGN\newlineChannel';
    [3.7 1.0 1.4 1.0], 'Feature\newlineExtraction';
    [5.4 1.0 1.4 1.0], 'Threshold\newlineClassifier';
    [7.1 1.0 1.4 1.0], 'Output\newline(BPSK/QPSK)';
    [5.4 -0.3 1.4 1.0], 'GA / PSO\newlineOptimizer';
};

for i = 1:size(boxes, 1)
    pos = boxes{i, 1};
    txt = boxes{i, 2};
    rectangle('Position', pos, 'Curvature', 0.15, 'FaceColor', boxColor, ...
              'EdgeColor', borderColor, 'LineWidth', 1.5);
    text(pos(1)+pos(3)/2, pos(2)+pos(4)/2, txt, ...
         'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle', ...
         'FontSize', 9, 'FontWeight', 'bold', 'Color', borderColor);
end

% Draw arrows between main boxes
arrowY = 1.5;
for i = 1:4
    x1 = boxes{i, 1}(1) + boxes{i, 1}(3);
    x2 = boxes{i+1, 1}(1);
    annotation('arrow', [(x1)/10 (x2)/10], [arrowY/3 arrowY/3], ...
               'Color', borderColor, 'LineWidth', 1.5, 'HeadLength', 8, 'HeadWidth', 8);
end

% Arrow from optimizer to classifier (upward)
annotation('arrow', [(5.4+0.7)/10 (5.4+0.7)/10], [0.7/3 1.0/3], ...
           'Color', [0.85 0.32 0.10], 'LineWidth', 2, 'HeadLength', 8, 'HeadWidth', 8);

% Label for optimizer arrow
text(6.9, 0.2, 'Optimized T', 'FontSize', 8, 'FontWeight', 'bold', 'Color', [0.85 0.32 0.10]);

% Title
text(5, 2.7, 'AMR System with Adaptive Threshold Optimization', ...
     'HorizontalAlignment', 'center', 'FontSize', 13, 'FontWeight', 'bold', 'Color', borderColor);

exportgraphics(fig7, fullfile(figDir, 'fig7_system_diagram.png'), 'Resolution', 300);
fprintf('Saved fig7_system_diagram.png\n');

%% ================================================================
%% FIGURE 8: BPSK Signal — Clean vs Noisy waveform
%% ================================================================
nShow = 40;
bBits = randi([0 1], nShow, 1);
txWave = 2*bBits - 1;

snrVal = 5;
snrLin = 10^(snrVal/10);
noisePow = 1 / snrLin;
rxWave = txWave + sqrt(noisePow) * randn(nShow, 1);

fig8 = figure('Visible', 'off', 'Position', [100 100 800 450]);
subplot(2,1,1);
stairs(1:nShow, txWave, 'LineWidth', 2, 'Color', [0 0.4470 0.7410]);
title('BPSK Signal — Before Noise (Ideal)', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('Sample Index', 'FontSize', 11); ylabel('Amplitude', 'FontSize', 11);
ylim([-1.8 1.8]); xlim([1 nShow]); grid on;
yline(0, '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 0.5);
set(gca, 'FontSize', 11);

subplot(2,1,2);
stem(1:nShow, rxWave, '.', 'MarkerSize', 10, 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 0.8);
hold on;
stairs(1:nShow, txWave, '--', 'LineWidth', 1, 'Color', [0.6 0.6 0.6]);
title('BPSK Signal — After AWGN (SNR = 5 dB)', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('Sample Index', 'FontSize', 11); ylabel('Amplitude', 'FontSize', 11);
ylim([-2.5 2.5]); xlim([1 nShow]); grid on;
legend('Received', 'Original', 'Location', 'northeast', 'FontSize', 9);
set(gca, 'FontSize', 11);

sgtitle('BPSK Signal: Effect of AWGN Channel', 'FontSize', 14, 'FontWeight', 'bold');
exportgraphics(fig8, fullfile(figDir, 'fig8_waveform.png'), 'Resolution', 300);
fprintf('Saved fig8_waveform.png\n');

fprintf('\n=== ALL SUPPORTING FIGURES SAVED ===\n');
