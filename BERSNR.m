%% Comparative Study of Digital Modulation Techniques for Satellite Communication
% Reference: Das et al., "Implementation of Modulation Techniques for Satellite
% Communication Using Matlab and Simulink", 2024 IEEE I2CT.
%
% Evaluates:
%   - M-FSK: BFSK (2), 4-FSK (4), 16-FSK (16), 32-FSK (32)
%   - M-PSK: BPSK (2), QPSK (4), 16-PSK (16), 32-PSK (32)
% Metrics:
%   1. Bit Error Rate (BER) vs. SNR (Eb/N0) over AWGN Channel
%   2. Time-Domain Modulated & Demodulated Waveforms
%   3. Power Spectral Density (PSD) & 99% Occupied Bandwidth

clear; clc; close all;

%% 1. BER vs. SNR (Eb/N0) Simulation (Reproducing Fig. 8)
EbNo_dB = 1:1:25;                  % SNR range from 1 dB to 25 dB
numSymbols = 5e4;                  % Number of symbols per Monte Carlo point
M_orders = [2, 4, 16, 32];         % Modulation orders

ber_PSK = zeros(length(M_orders), length(EbNo_dB));
ber_FSK = zeros(length(M_orders), length(EbNo_dB));

fprintf('Running BER vs. Eb/N0 simulations across all 8 schemes...\n');

for idx = 1:length(M_orders)
M = M_orders(idx);
k = log2(M);                   % Bits per symbol

% Generate random integer symbols [0, M-1]
txSym = randi([0 M-1], numSymbols, 1);
txBits = de2bi(txSym, k, 'left-msb');

% --- M-PSK Modulation ---
modPSK = pskmod(txSym, M, 0, 'gray');

% --- Orthogonal M-FSK Modulation ---
freqSep = 1;                   % Orthogonal frequency separation (Hz)
nSamp = M * 2;                 % Samples per symbol (satisfies Nyquist)
Fs_fsk = M * freqSep * 2;
modFSK = fskmod(txSym, M, freqSep, nSamp, Fs_fsk);

for s = 1:length(EbNo_dB)
    ebno = EbNo_dB(s);
    
    % 1. M-PSK over AWGN
    snr_psk = ebno + 10*log10(k);
    rxPSK = awgn(modPSK, snr_psk, 'measured');
    demodPSK = pskdemod(rxPSK, M, 0, 'gray');
    rxBitsPSK = de2bi(demodPSK, k, 'left-msb');
    ber_PSK(idx, s) = biterr(txBits, rxBitsPSK) / numel(txBits);
    
    % 2. M-FSK over AWGN (accounting for oversampling factor nSamp)
    snr_fsk = ebno + 10*log10(k) - 10*log10(nSamp);
    rxFSK = awgn(modFSK, snr_fsk, 'measured');
    demodFSK = fskdemod(rxFSK, M, freqSep, nSamp, Fs_fsk);
    rxBitsFSK = de2bi(demodFSK, k, 'left-msb');
    ber_FSK(idx, s) = biterr(txBits, rxBitsFSK) / numel(txBits);
end


end

% Plot BER vs. Eb/N0 Comparison
figure('Name', 'BER vs SNR Comparison', 'Color', 'w');
semilogy(EbNo_dB, ber_PSK(1,:), '-o', 'LineWidth', 1.5); hold on;
semilogy(EbNo_dB, ber_PSK(2,:), '-d', 'LineWidth', 1.5);
semilogy(EbNo_dB, ber_FSK(1,:), '-v', 'LineWidth', 1.5);
semilogy(EbNo_dB, ber_FSK(2,:), '-s', 'LineWidth', 1.5);
semilogy(EbNo_dB, ber_FSK(3,:), '-^', 'LineWidth', 1.5);
semilogy(EbNo_dB, ber_FSK(4,:), '->', 'LineWidth', 1.5);
semilogy(EbNo_dB, ber_PSK(3,:), '-<', 'LineWidth', 1.5);
semilogy(EbNo_dB, ber_PSK(4,:), '-p', 'LineWidth', 1.5);
grid on;
ylim([1e-5 1]);
xlim([0 25]);
xlabel('E_b/N_0 (dB)');
ylabel('Bit Error Rate (BER)');
title('BER vs. SNR (E_b/N_0) for Variants of FSK and PSK');
legend('BPSK', 'QPSK', 'BFSK', '4-FSK', '16-FSK', '32-FSK', '16-PSK', '32-PSK', ...
'Location', 'southwest');

%% 2. Time-Domain Waveform Visualization (Reproducing Figs. 4 - 7)
bits = [1 1 0 1 1 0 1 1 0 1];      % Sample 10-bit binary sequence
Tb = 1;                            % Bit duration (s)
fs_wave = 200;                     % Sampling rate for smooth waveform plotting
t_bit = 0:1/fs_wave:Tb-1/fs_wave;
t_total = 0:1/fs_wave:length(bits)*Tb - 1/fs_wave;

% Expand digital bits to time-domain rectangular pulse train
digital_sig = repelem(bits, fs_wave);

% --- BPSK Waveform Generation ---
fc_psk = 3;                        % Carrier frequency (Hz)
bpsk_wave = zeros(size(t_total));
for i = 1:length(bits)
    idx_range = (i - 1) * fs_wave + 1 : i * fs_wave;
    phase = (bits(i) == 1) * 0 + (bits(i) == 0) * pi; % 0 deg for 1, 180 deg for 0
    bpsk_wave(idx_range) = cos(2 * pi * fc_psk * t_bit + phase);
end
bpsk_noisy = awgn(bpsk_wave, 8, 'measured');

% Coherent BPSK Demodulation
bpsk_demod = zeros(size(digital_sig));
for i = 1:length(bits)
    idx_range = (i - 1) * fs_wave + 1 : i * fs_wave;
    corr = sum(bpsk_noisy(idx_range) .* cos(2 * pi * fc_psk * t_bit));
    bpsk_demod(idx_range) = corr > 0;
end

figure('Name', 'BPSK Time-Domain Waveforms', 'Color', 'w');
subplot(4,1,1); plot(t_total, digital_sig, 'LineWidth', 1.5); ylim([-0.5 1.5]);
title('Digital Signal of Binary Data'); ylabel('Amplitude'); grid on;

subplot(4,1,2); plot(t_total, bpsk_wave);
title('BPSK Modulated Signal (0^\circ and 180^\circ Phase Shifts)'); ylabel('Amplitude'); grid on;

subplot(4,1,3); plot(t_total, bpsk_noisy);
title('BPSK Signal Introduced to AWGN'); ylabel('Amplitude'); grid on;

subplot(4,1,4); plot(t_total, bpsk_demod, 'LineWidth', 1.5); ylim([-0.5 1.5]);
title('BPSK Demodulated Output'); xlabel('Time (s)'); ylabel('Amplitude'); grid on;

% --- BFSK Waveform Generation ---
f_space = 3;                       % Frequency for binary 0 (Hz)
f_mark  = 8;                       % Frequency for binary 1 (Hz)
bfsk_wave = zeros(size(t_total));
for i = 1:length(bits)
    idx_range = (i - 1) * fs_wave + 1 : i * fs_wave;
    freq = (bits(i) == 1) * f_mark + (bits(i) == 0) * f_space;
    bfsk_wave(idx_range) = cos(2 * pi * freq * t_bit);
end
bfsk_noisy = awgn(bfsk_wave, 8, 'measured');

% Non-coherent / Correlation BFSK Demodulation
bfsk_demod = zeros(size(digital_sig));
for i = 1:length(bits)
    idx_range = (i - 1) * fs_wave + 1 : i * fs_wave;
    seg = bfsk_noisy(idx_range);
    e_mark  = abs(sum(seg .* exp(-1j * 2 * pi * f_mark * t_bit)));
    e_space = abs(sum(seg .* exp(-1j * 2 * pi * f_space * t_bit)));
    bfsk_demod(idx_range) = e_mark > e_space;
end

figure('Name', 'BFSK Time-Domain Waveforms', 'Color', 'w');
subplot(4,1,1); plot(t_total, digital_sig, 'LineWidth', 1.5); ylim([-0.5 1.5]);
title('Digital Signal of Binary Data'); ylabel('Amplitude'); grid on;

subplot(4,1,2); plot(t_total, bfsk_wave);
title('BFSK Modulated Wave (High Freq = 1, Low Freq = 0)'); ylabel('Amplitude'); grid on;

subplot(4,1,3); plot(t_total, bfsk_noisy);
title('BFSK Signal Introduced to AWGN'); ylabel('Amplitude'); grid on;

subplot(4,1,4); plot(t_total, bfsk_demod, 'LineWidth', 1.5); ylim([-0.5 1.5]);
title('BFSK Demodulated Output'); xlabel('Time (s)'); ylabel('Amplitude'); grid on;

%% 3. Power Spectrum & 99% Occupied Bandwidth Analysis (Reproducing Figs. 9 - 16)
Rb = 1;                            % Fixed bit rate = 1 bps for fair bandwidth comparison
N_bits = 1e4;
rawBits = randi([0 1], N_bits, 1);

figure('Name', 'Power Spectrum & Occupied Bandwidth', 'Color', 'w');
fprintf('\n--- 99%% Occupied Bandwidth Comparison (Fixed Bit Rate = %.1f bps) ---\n', Rb);

for idx = 1:length(M_orders)
    M = M_orders(idx);
    k = log2(M);
    Rs = Rb / k;                   % Symbol rate decreases as M increases

    % Group bits into symbols
    numSym_psd = floor(N_bits / k);
    sym_psd = bi2de(reshape(rawBits(1:numSym_psd*k), k, numSym_psd)', 'left-msb');

    % M-PSK Baseband Signal (oversampled at 16 samples/symbol)
    sps = 16;
    Fs_psk = Rs * sps;
    tx_psk_bb = rectpulse(pskmod(sym_psd, M, 0, 'gray'), sps);
    bw_psk = obw(tx_psk_bb, Fs_psk);

    % M-FSK Baseband Signal (frequency separation = Rs)
    Fs_fsk_psd = M * Rs * 4;
    nSamp_psd = round(Fs_fsk_psd / Rs);
    tx_fsk_bb = fskmod(sym_psd, M, Rs, nSamp_psd, Fs_fsk_psd);
    bw_fsk = obw(tx_fsk_bb, Fs_fsk_psd);

    fprintf('M = %2d (%d bits/sym) | M-PSK OBW: %6.3f Hz | M-FSK OBW: %6.3f Hz\n', ...
            M, k, bw_psk, bw_fsk);
        
    % Plot M-PSK PSD
    subplot(2, 4, idx);
    [pxx_p, f_p] = pwelch(tx_psk_bb, [], [], [], Fs_psk, 'centered');
    plot(f_p, 10*log10(pxx_p), 'LineWidth', 1.2); grid on;
    title(sprintf('%d-PSK PSD\n(OBW: %.2f Hz)', M, bw_psk));
    xlabel('Freq (Hz)'); ylabel('PSD (dB/Hz)');
    xlim([-2 2]); ylim([-40 10]);

    % Plot M-FSK PSD
    subplot(2, 4, idx + 4);
    [pxx_f, f_f] = pwelch(tx_fsk_bb, [], [], [], Fs_fsk_psd, 'centered');
    plot(f_f, 10*log10(pxx_f), 'LineWidth', 1.2); grid on;
    title(sprintf('%d-FSK PSD\n(OBW: %.2f Hz)', M, bw_fsk));
    xlabel('Freq (Hz)'); ylabel('PSD (dB/Hz)');
    ylim([-40 10]);
end