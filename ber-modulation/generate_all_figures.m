%% ================================================================
%% Modulation & BER Toolkit - Figure Generation Script
%% Generates BER, constellation, and waveform figures for
%% BPSK, QPSK, and 16-QAM over an AWGN channel.
%% ================================================================
clear; clc; close all;

outputDir = fullfile(fileparts(mfilename('fullpath')), 'figures');
if ~exist(outputDir, 'dir')
    mkdir(outputDir);
end

%% Shared Parameters
numBits = 1e5;
snrValues = -10:5:20;

%% ================================================================
%% BPSK Simulation
%% ================================================================
bits_bpsk = randi([0 1], numBits, 1);
txSymbols_bpsk = 2*bits_bpsk - 1;

ber_bpsk = zeros(size(snrValues));
rxStore_bpsk = cell(1, length(snrValues));

for i = 1:length(snrValues)
    snr = snrValues(i);
    signalPower = mean(abs(txSymbols_bpsk).^2);
    noisePower = signalPower / (10^(snr/10));
    noise = sqrt(noisePower/2) * randn(size(txSymbols_bpsk));
    rxSymbols = txSymbols_bpsk + noise;
    rxBits = rxSymbols > 0;
    ber_bpsk(i) = sum(bits_bpsk ~= rxBits) / numBits;
    rxStore_bpsk{i} = rxSymbols;
end

%% ================================================================
%% QPSK Simulation
%% ================================================================
numBits_qpsk = numBits;
if mod(numBits_qpsk,2) ~= 0, numBits_qpsk = numBits_qpsk + 1; end
bits_qpsk = randi([0 1], numBits_qpsk, 1);
bitsI_q = bits_qpsk(1:2:end);
bitsQ_q = bits_qpsk(2:2:end);
tx_qpsk = (2*bitsI_q - 1) + 1j*(2*bitsQ_q - 1);

ber_qpsk = zeros(size(snrValues));
rxStore_qpsk = cell(1, length(snrValues));

for i = 1:length(snrValues)
    snr = snrValues(i);
    noise = (randn(size(tx_qpsk)) + 1j*randn(size(tx_qpsk))) / sqrt(2);
    rx = tx_qpsk + 10^(-snr/20)*noise;
    rxBitsI = real(rx) > 0;
    rxBitsQ = imag(rx) > 0;
    rxBits = zeros(numBits_qpsk,1);
    rxBits(1:2:end) = rxBitsI;
    rxBits(2:2:end) = rxBitsQ;
    ber_qpsk(i) = sum(bits_qpsk ~= rxBits)/numBits_qpsk;
    rxStore_qpsk{i} = rx;
end

%% ================================================================
%% 16-QAM Simulation
%% ================================================================
numBits_qam = numBits;
remBits = mod(numBits_qam,4);
if remBits ~= 0, numBits_qam = numBits_qam + (4 - remBits); end
bits_qam = randi([0 1], numBits_qam, 1);
b1=bits_qam(1:4:end); b2=bits_qam(2:4:end); b3=bits_qam(3:4:end); b4=bits_qam(4:4:end);
I_qam = zeros(length(b1),1); Q_qam = zeros(length(b1),1);
for k = 1:length(b1)
    if b1(k)==0&&b2(k)==0, I_qam(k)=-3; elseif b1(k)==0&&b2(k)==1, I_qam(k)=-1;
    elseif b1(k)==1&&b2(k)==1, I_qam(k)=1; else, I_qam(k)=3; end
    if b3(k)==0&&b4(k)==0, Q_qam(k)=-3; elseif b3(k)==0&&b4(k)==1, Q_qam(k)=-1;
    elseif b3(k)==1&&b4(k)==1, Q_qam(k)=1; else, Q_qam(k)=3; end
end
tx_qam = I_qam + 1j*Q_qam;

ber_qam = zeros(size(snrValues));
rxStore_qam = cell(1, length(snrValues));

for i = 1:length(snrValues)
    snr = snrValues(i);
    noise = (randn(size(tx_qam)) + 1j*randn(size(tx_qam))) / sqrt(2);
    rx_qam = tx_qam + 10^(-snr/20)*noise;
    rxI = real(rx_qam); rxQ = imag(rx_qam);
    decI = zeros(size(rxI)); decQ = zeros(size(rxQ));
    decI(rxI<-2)=-3; decI(rxI>=-2&rxI<0)=-1; decI(rxI>=0&rxI<2)=1; decI(rxI>=2)=3;
    decQ(rxQ<-2)=-3; decQ(rxQ>=-2&rxQ<0)=-1; decQ(rxQ>=0&rxQ<2)=1; decQ(rxQ>=2)=3;
    rxBits_qam = zeros(numBits_qam,1);
    for k = 1:length(decI)
        if decI(k)==-3, rxBits_qam(4*k-3:4*k-2)=[0;0]; elseif decI(k)==-1, rxBits_qam(4*k-3:4*k-2)=[0;1];
        elseif decI(k)==1, rxBits_qam(4*k-3:4*k-2)=[1;1]; else, rxBits_qam(4*k-3:4*k-2)=[1;0]; end
        if decQ(k)==-3, rxBits_qam(4*k-1:4*k)=[0;0]; elseif decQ(k)==-1, rxBits_qam(4*k-1:4*k)=[0;1];
        elseif decQ(k)==1, rxBits_qam(4*k-1:4*k)=[1;1]; else, rxBits_qam(4*k-1:4*k)=[1;0]; end
    end
    ber_qam(i) = sum(bits_qam ~= rxBits_qam)/numBits_qam;
    rxStore_qam{i} = rx_qam;
end


%% ================================================================
%% FIGURE 1: Clean Constellations
%% One constellation per scheme, plotted as an I/Q scatter.
%% ================================================================
fig1 = figure('Position', [100 100 1200 350], 'Color', 'w');

% BPSK clean - plotted on the I/Q plane (quadrature is zero)
subplot(1,3,1);
plot(real(txSymbols_bpsk(1:500)), zeros(500,1), '.', 'MarkerSize', 15, 'Color', [0 0.4470 0.7410]);
title('BPSK', 'FontSize', 13, 'FontWeight', 'bold');
xlabel('In-Phase'); ylabel('Quadrature');
axis([-2 2 -2 2]); axis square; grid on;

% QPSK clean - noise-free QPSK constellation
subplot(1,3,2);
plot(real(tx_qpsk(1:500)), imag(tx_qpsk(1:500)), 'o', 'MarkerSize', 8, 'LineWidth', 1.5, 'Color', [0 0.4470 0.7410]);
title('QPSK', 'FontSize', 13, 'FontWeight', 'bold');
xlabel('In-Phase'); ylabel('Quadrature');
axis([-2 2 -2 2]); axis square; grid on;

% 16-QAM clean - noise-free 16-QAM constellation
subplot(1,3,3);
plot(real(tx_qam(1:1000)), imag(tx_qam(1:1000)), '.', 'MarkerSize', 10, 'Color', [0 0.4470 0.7410]);
title('16-QAM', 'FontSize', 13, 'FontWeight', 'bold');
xlabel('In-Phase'); ylabel('Quadrature');
axis([-5 5 -5 5]); axis square; grid on;

sgtitle('Constellation Diagrams Under Ideal (Noise-Free) Conditions', 'FontSize', 14, 'FontWeight', 'bold');
exportgraphics(fig1, fullfile(outputDir, 'constellation_clean.png'), 'Resolution', 300);
fprintf('Saved: constellation_clean.png\n');


%% ================================================================
%% FIGURE 2a: BPSK Signal at Varying SNR (2x2 grid)
%% Received amplitude vs sample index.
%% ================================================================
snrShow = [-10 0 10 20];
snrIdx = arrayfun(@(x) find(snrValues==x), snrShow);

fig2a = figure('Position', [100 100 700 700], 'Color', 'w');
t = tiledlayout(2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
title(t, 'BPSK Received Signal at Varying SNR', 'FontSize', 14, 'FontWeight', 'bold');

for si = 1:4
    idx = snrIdx(si);
    nexttile;
    plot(rxStore_bpsk{idx}(1:200), '.', 'MarkerSize', 8, 'Color', [0 0.4470 0.7410]);
    title(sprintf('SNR = %d dB', snrShow(si)), 'FontSize', 11, 'FontWeight', 'bold');
    xlabel('Sample Index'); ylabel('Amplitude');
    if snrShow(si) == -10
        ylim([-8 8]);
    else
        ylim([-3 3]);
    end
    grid on; box on;
end

exportgraphics(fig2a, fullfile(outputDir, 'bpsk_snr_grid.png'), 'Resolution', 300);
fprintf('Saved: bpsk_snr_grid.png\n');


%% ================================================================
%% FIGURE 2b: QPSK Constellation at Varying SNR (2x2 grid)
%% I/Q scatter with dense point clouds.
%% ================================================================
fig2b = figure('Position', [100 100 700 700], 'Color', 'w');
t = tiledlayout(2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
title(t, 'QPSK Constellation at Varying SNR', 'FontSize', 14, 'FontWeight', 'bold');

snrGrid = [20 10 0 -10];
for si = 1:4
    snr = snrGrid(si);
    idx = find(snrValues == snr);
    rx = rxStore_qpsk{idx};

    nexttile;
    plot(real(rx(1:2000)), imag(rx(1:2000)), '.', 'MarkerSize', 5, 'Color', [0 0.4470 0.7410]);
    title(sprintf('SNR = %d dB', snr), 'FontSize', 11, 'FontWeight', 'bold');
    xlabel('In-Phase'); ylabel('Quadrature');
    axis square; grid on; box on;
    if snr <= 0
        xlim([-5 5]); ylim([-5 5]);
    else
        xlim([-2.5 2.5]); ylim([-2.5 2.5]);
    end
end

exportgraphics(fig2b, fullfile(outputDir, 'qpsk_snr_grid.png'), 'Resolution', 300);
fprintf('Saved: qpsk_snr_grid.png\n');


%% ================================================================
%% FIGURE 2c: 16-QAM Constellation at Varying SNR (2x2 grid)
%% I/Q scatter with dense point clouds.
%% ================================================================
fig2c = figure('Position', [100 100 700 700], 'Color', 'w');
t = tiledlayout(2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
title(t, '16-QAM Constellation at Varying SNR', 'FontSize', 14, 'FontWeight', 'bold');

for si = 1:4
    snr = snrGrid(si);
    idx = find(snrValues == snr);
    rx = rxStore_qam{idx};

    nexttile;
    plot(real(rx(1:2000)), imag(rx(1:2000)), '.', 'MarkerSize', 5, 'Color', [0 0.4470 0.7410]);
    title(sprintf('SNR = %d dB', snr), 'FontSize', 11, 'FontWeight', 'bold');
    xlabel('In-Phase'); ylabel('Quadrature');
    axis square; grid on; box on;
    if snr <= 0
        xlim([-10 10]); ylim([-10 10]);
    else
        xlim([-6 6]); ylim([-6 6]);
    end
end

exportgraphics(fig2c, fullfile(outputDir, 'qam16_snr_grid.png'), 'Resolution', 300);
fprintf('Saved: qam16_snr_grid.png\n');


%% ================================================================
%% FIGURE 3: BER vs SNR
%% Monte-Carlo simulation overlaid with closed-form theory.
%% ================================================================
EbN0_lin = 10.^(snrValues/10);
% Q-function via erfc, so no Communications Toolbox dependency is needed.
Qfun = @(x) 0.5*erfc(x./sqrt(2));
ber_bpsk_theory = Qfun(sqrt(2*EbN0_lin));
ber_qpsk_theory = Qfun(sqrt(2*EbN0_lin));
ber_16qam_theory = (3/8)*Qfun(sqrt(4*EbN0_lin/5));

fig3 = figure('Position', [100 100 700 500], 'Color', 'w');
ax = gca;
ax.Toolbar.Visible = 'off';
disableDefaultInteractivity(ax);

semilogy(snrValues, ber_bpsk, '-o', 'LineWidth', 1.8, 'MarkerSize', 8, 'Color', [0 0.4470 0.7410]); hold on;
semilogy(snrValues, ber_qpsk, '-s', 'LineWidth', 1.8, 'MarkerSize', 8, 'Color', [0.8500 0.3250 0.0980]);
semilogy(snrValues, ber_qam, '-d', 'LineWidth', 1.8, 'MarkerSize', 8, 'Color', [0.9290 0.6940 0.1250]);
semilogy(snrValues, ber_bpsk_theory, '--', 'LineWidth', 1.2, 'Color', [0 0.4470 0.7410]);
semilogy(snrValues, ber_qpsk_theory, '--', 'LineWidth', 1.2, 'Color', [0.8500 0.3250 0.0980]);
semilogy(snrValues, ber_16qam_theory, '--', 'LineWidth', 1.2, 'Color', [0.9290 0.6940 0.1250]);

xlabel('SNR (dB)', 'FontSize', 12);
ylabel('Bit Error Rate (BER)', 'FontSize', 12);
title('BER Comparison of BPSK, QPSK, and 16-QAM', 'FontSize', 14, 'FontWeight', 'bold');
legend('BPSK (Sim)', 'QPSK (Sim)', '16-QAM (Sim)', ...
       'BPSK (Theory)', 'QPSK (Theory)', '16-QAM (Theory)', ...
       'Location', 'southwest', 'FontSize', 9);
grid on;
ylim([1e-6 1]);
exportgraphics(fig3, fullfile(outputDir, 'ber_snr.png'), 'Resolution', 300);
fprintf('Saved: ber_snr.png\n');


%% ================================================================
%% FIGURE 4: BPSK Signal Before/After Noise
%% Clean signal shown as a stairstep waveform; noisy signal as a
%% scatter to contrast the AWGN distortion.
%% ================================================================
fig4 = figure('Position', [100 100 800 500], 'Color', 'w');
nShow = 50; % fewer samples so individual bit transitions are visible

subplot(2,1,1);
stairs(1:nShow, txSymbols_bpsk(1:nShow), 'LineWidth', 1.8, 'Color', [0 0.4470 0.7410]);
title('BPSK Signal Before Noise', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('Sample Index'); ylabel('Amplitude');
ylim([-1.8 1.8]); xlim([1 nShow]); grid on;
yline(0, '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 0.5);

% SNR = 0 dB - noisy version as scatter
idx_0dB = find(snrValues == 0);
subplot(2,1,2);
stem(1:nShow, rxStore_bpsk{idx_0dB}(1:nShow), '.', 'MarkerSize', 10, 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 0.8);
hold on;
stairs(1:nShow, txSymbols_bpsk(1:nShow), '--', 'LineWidth', 1, 'Color', [0.6 0.6 0.6]);
title('Received Signal at SNR = 0 dB (with original shown dashed)', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('Sample Index'); ylabel('Amplitude');
ylim([-3 3]); xlim([1 nShow]); grid on;
legend('Received', 'Original', 'Location', 'northeast', 'FontSize', 8);

sgtitle('BPSK Signal: Before and After AWGN Channel', 'FontSize', 14, 'FontWeight', 'bold');
exportgraphics(fig4, fullfile(outputDir, 'waveform_clean_noisy.png'), 'Resolution', 300);
fprintf('Saved: waveform_clean_noisy.png\n');

%% ================================================================
fprintf('\n=== ALL FIGURES REGENERATED ===\n');
fprintf('Output directory: %s\n', outputDir);
