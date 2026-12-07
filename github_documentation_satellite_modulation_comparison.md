# Comparative Analysis of Digital Modulation Techniques for Satellite Communication

This repository provides a comprehensive breakdown and MATLAB implementation based on the 2024 IEEE I2CT research paper: **"Implementation of Modulation Techniques for Satellite Communication Using Matlab and Simulink"** *(Das et al., 2024)*.

The project evaluates eight digital modulation schemes across **Frequency Shift Keying ($M$-FSK)** and **Phase Shift Keying ($M$-PSK)** families over an Additive White Gaussian Noise (AWGN) channel to determine optimal trade-offs for space and satellite applications.

---

## 📡 Overview of Evaluated Modulation Schemes

In satellite communications, selecting a modulation scheme requires balancing **Bit Error Rate (BER)** reliability against **Occupied Bandwidth (OBW)** and **Power Efficiency**. Higher-order $M$-ary signaling allows transmitting $k = \log_2(M)$ bits per symbol simultaneously.

### 1. Frequency Shift Keying ($M$-FSK)
Information is encoded by shifting the carrier frequency among $M$ discrete orthogonal tones:
* **BFSK ($M=2$):** $1\text{ bit/symbol}$ using two distinct frequencies (Mark and Space).
* **4-FSK ($M=4$):** $2\text{ bits/symbol}$ across 4 carrier deviations.
* **16-FSK ($M=16$):** $4\text{ bits/symbol}$ across 16 carrier frequencies.
* **32-FSK ($M=32$):** $5\text{ bits/symbol}$ across 32 carrier frequencies.

### 2. Phase Shift Keying ($M$-PSK)
Information is encoded by shifting the phase of a constant-frequency carrier wave:
* **BPSK ($M=2$):** $1\text{ bit/symbol}$ with $180^\circ$ ($\pi$) phase separation.
* **QPSK ($M=4$):** $2\text{ bits/symbol}$ with $90^\circ$ ($\pi/2$) phase separation.
* **16-PSK ($M=16$):** $4\text{ bits/symbol}$ with $22.5^\circ$ ($\pi/8$) phase separation.
* **32-PSK ($M=32$):** $5\text{ bits/symbol}$ with $11.25^\circ$ ($\pi/16$) phase separation.

---

## 📊 Comparative Simulation Results

The MATLAB script (`modulation_comparison.m`) reproduces the baseband modulators, AWGN channel, time-domain waveforms, and 99% occupied bandwidth measurements at a normalized bit rate ($R_b = 1\text{ bps}$), alongside the IEEE paper's Simulink benchmarks.

| Modulation Scheme | Order ($M$) | Bits / Symbol ($k$) | Required $E_b/N_0$ for $\text{BER} = 10^{-4}$ *(MATLAB)* | Paper Simulink BER at $5\text{ dB}$ | MATLAB Simulated 99% OBW ($R_b = 1\text{ bps}$) | Paper Simulink 99% OBW |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **BPSK** | 2 | 1 | $\approx 10.0\text{ dB}$ | **0.0059** *(Best)* | $11.11\text{ Hz}$ | $199.13\text{ mHz}$ |
| **QPSK** | 4 | 2 | $\approx 10.0\text{ dB}$ | 0.0518 | $5.56\text{ Hz}$ | $99.12\text{ mHz}$ |
| **16-PSK** | 16 | 4 | $\approx 16.5\text{ dB}$ | 0.2301 | $2.78\text{ Hz}$ | $49.49\text{ mHz}$ |
| **32-PSK** | 32 | 5 | $\approx 21.5\text{ dB}$ | 0.2622 | **$2.22\text{ Hz}$** *(Narrowest)* | **$39.30\text{ mHz}$** *(Narrowest)* |
| **BFSK** | 2 | 1 | $\approx 12.6\text{ dB}$ | 0.1091 | $2.21\text{ Hz}$ | $8.07\text{ Hz}$ |
| **4-FSK** | 4 | 2 | $\approx 9.8\text{ dB}$ | 0.1353* | $2.15\text{ Hz}$ | $18.89\text{ Hz}$ |
| **16-FSK** | 16 | 4 | $\approx 7.8\text{ dB}$ | 0.2267 | $4.03\text{ Hz}$ | $79.56\text{ Hz}$ |
| **32-FSK** | 32 | 5 | **$\approx 6.8\text{ dB}$** *(Lowest)* | 0.2685 | $6.38\text{ Hz}$ | $81.63\text{ Hz}$ |

*\*Note: Reported in paper Section V as `1FSK` (typographical reference to `4-FSK`).*

---

## 🧠 Key Engineering Insights & Theoretical Notes

### 1. BER vs. $E_b/N_0$ Trade-offs
* **BPSK & QPSK Equivalence:** BPSK and QPSK curves overlap at $\approx 10\text{ dB}$ for $\text{BER} = 10^{-4}$. QPSK doubles throughput over BPSK with zero $E_b/N_0$ penalty because its In-Phase ($I$) and Quadrature ($Q$) channels act as two orthogonal BPSK streams.
* **High-Order PSK Penalty:** Packing 16 or 32 points onto a single circle shrinks angular spacing to $22.5^\circ$ and $11.25^\circ$, causing an $\approx 11.5\text{ dB}$ power penalty for **32-PSK** ($\approx 21.5\text{ dB}$) relative to BPSK/QPSK.
* **Why Coherent $M$-FSK Diverges from the IEEE Paper:** In our MATLAB simulation, **32-FSK** ($\approx 6.8\text{ dB}$) and **16-FSK** ($\approx 7.8\text{ dB}$) outperform BPSK above $4\text{ dB}$. In true orthogonal $M$-FSK, symbols occupy $M$ mutually perpendicular frequency dimensions, increasing Euclidean distance per bit energy and approaching the Shannon limit ($E_b/N_0 \to -1.59\text{ dB}$ as $M \to \infty$). In the IEEE paper's Simulink model, channel noise bandwidth was held constant without scaling per-symbol energy, causing their $M$-FSK curves to shift right instead of left.

### 2. Spectral Efficiency ($M$-PSK Compression vs. $M$-FSK Expansion)
* **$M$-PSK Compresses Bandwidth:** Because all phase states share a single carrier frequency, bandwidth scales inversely with bits per symbol ($\text{OBW} \propto R_b / k$). Moving from BPSK to **32-PSK** reduces occupied bandwidth by **80%** ($11.11\text{ Hz} \rightarrow 2.22\text{ Hz}$).
* **$M$-FSK Expands Bandwidth:** Each symbol requires a dedicated orthogonal carrier tone spaced in frequency, expanding occupied bandwidth from $2.21\text{ Hz}$ (BFSK) to $6.38\text{ Hz}$ (32-FSK).

### 3. Satellite Link Recommendations
* **Power-Limited Links (Deep Space / CubeSats / Telemetry):** Use **BPSK**, **QPSK**, or **Orthogonal $M$-FSK** for maximum noise immunity under low link margins.
* **Bandwidth-Limited Links (High-Throughput Satellites / Broadcasting):** Use **16-PSK** or **32-PSK** when link SNR exceeds $21.5\text{ dB}$ to maximize spectral efficiency ($\text{bits/s/Hz}$).

---

## 💻 Repository Structure & Usage

```text
├── README.md                  # Comparative documentation & simulation analysis
└── modulation_comparison.m    # MATLAB script for BER, Time-Domain & PSD plots
```

### Running the Simulation
1. Open MATLAB (R2021a or newer with **Communications Toolbox** and **Signal Processing Toolbox**).
2. Run `modulation_comparison.m` to generate:
   * **Figure 1:** Monte Carlo BER vs. $E_b/N_0$ ($1\text{ dB}$ to $25\text{ dB}$) across all 8 modulation schemes.
   * **Figures 2 & 3:** Time-domain modulated, AWGN-corrupted, and demodulated waveforms for BPSK and BFSK.
   * **Figure 4:** Power Spectral Density (PSD) and 99% Occupied Bandwidth (`obw`) comparison across all 8 schemes.