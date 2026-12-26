# Advanced Light Intensity Indicator (EE3024)

A complete **mixed-signal data acquisition and discrete-time Digital Signal Processing (DSP) system** built entirely from discrete analog and TTL/CMOS integrated circuits—with **no microcontrollers or software-based DSPs**.

Developed by **Group 8**, Department of Electrical Engineering, **University of Moratuwa**.

## Overview

This project realizes every stage of a real-time signal processing pipeline directly in hardware, from optical sensing and active analog filtering to 3-bit flash quantization, glitch suppression, and fixed-point digital filtering. Each subsystem was modeled and verified in **Proteus** before being built and tested on physical breadboards.

### System Pipeline

```text
Ambient Light --> [LDR + 2nd-Order Sallen-Key LPF] --> [3-Bit Flash ADC] --> x[n] (0-7)
                                                                               |
                 +--------------------------+--------------------------+-------+------------------+
                 v                          v                          v                          v
      [Instantaneous Display]    [3-Bit Stability Filter]    [8-Point Block Avg]    [8-Point Moving Avg FIR]
           (CD4511 + 7-Seg)       (NE555 + 74273 Latch)       (74LS283 + 74LS161)     (Recursive CIC-Style)
                                                                                                  |
                                                                                                  v
                                                                                     [Slope Calculator FIR]
                                                                                      (H(z) = 1 - z^-1 + LED)
```

## Hardware Modules

### 1. Analog Sensor & 2nd-Order Sallen-Key Low-Pass Filter

* **Purpose:** Converts ambient illumination into a clean DC voltage ($0\text{--}5\text{ V}$) while rejecting $50\text{ Hz}$ mains hum, $100\text{ Hz}$ artificial lighting flicker, and high-frequency switching noise prior to digitization.
* **Sensor Stage:** Light Dependent Resistor (`LDR1`) in a voltage divider with a $50\text{ k}\Omega$ calibration potentiometer (`RV1`).
* **Filter Topology:** Unity-gain 2nd-order Butterworth Sallen-Key active LPF built around an `LM358N` op-amp ($R_{16} = R_{17} = 10\text{ k}\Omega$, $C_1 = 4.7\ \mu\text{F}$, $C_2 = 2.2\ \mu\text{F}$, $R_{38} = 10\text{ k}\Omega$).
* **Performance:**
  * Cutoff frequency: $f_c \approx 4.95\text{--}5.11\text{ Hz}$ ($Q \approx 0.73$)
  * $50\text{ Hz}$ attenuation: $-40.2\text{ dB}$ ($>99\%$ ripple reduction)
  * $100\text{ Hz}$ attenuation: $-52.2\text{ dB}$ ($>99.7\%$ flicker reduction)

### 2. 3-Bit Flash ADC & Instantaneous Display

* **Purpose:** Quantizes the filtered analog voltage into a 3-bit discrete-time sequence $x[n] \in \{0, 1, \dots, 7\}$.
* **Reference Ladder:** Series resistor divider ($R_1 = 20\text{ k}\Omega$, $R_2\text{--}R_8 = 10\text{ k}\Omega$) establishing seven evenly spaced thresholds from $0.56\text{ V}$ **to** $3.89\text{ V}$ (scaled to stay comfortably within the `LM339` and `LM358` operating ranges).
* **Comparators & Encoding:** Seven open-collector comparators across two `LM339` ICs (with $10\text{ k}\Omega$ pull-ups) feeding a `74LS148` 8-to-3 priority encoder, driving a `CD4511` BCD-to-7-segment decoder.

### 3. 3-Bit Digital Stability Filter & Adjustable Timer

* **Purpose:** Prevents erratic display flicker by latching a new reading only after all three ADC bits remain unchanged for an adjustable window of $30\text{ s}$ **to** $300\text{ s}$.
* **Change Detection:** Each bit passes through an RC delay ($1\text{ k}\Omega$, $100\ \mu\text{F}$) into `74LS86` XOR gates, combined via `74LS32` OR gates to trigger a `2N2222` NPN transistor (`Q1`).
* **Adjustable NE555 Timer:** `Q1` discharges the $2.2\text{ mF}$ timing capacitor through a $22\ \Omega$ current-limiting resistor to restart the countdown. A $12\text{ k}\Omega$ series resistor combined with a $250\text{ k}\Omega$ potentiometer in parallel with $202.8\text{ k}\Omega$ bounds the delay cleanly across the full potentiometer travel:
  $$T = 1.1 \times (R_{\text{series}} + R_{\text{eq}}) \times C \quad \Rightarrow \quad 30\text{ s} \le T \le 300\text{ s}$$
* **Edge-Triggered Latching:** A spare `74LS86` gate inverts the `NE555` end-of-delay falling edge into a rising edge to clock a `74273` octal D flip-flop, keeping the `CD4511` display locked during subsequent input fluctuations.

### 4. 8-Point Block Average (Normal Average) Circuit

* **Purpose:** Accumulates 8 consecutive 3-bit samples and outputs the truncated arithmetic mean once per block:
  $$y_{\text{avg}} = \left\lfloor \frac{\sum_{k=0}^{7} x[k]}{8} \right\rfloor = \text{sum} \gg 3$$
* **Hardware:** Two cascaded `74LS283` 4-bit adders and a `74LS273` 6-bit accumulator (max sum $= 8 \times 7 = 56$). Hardware division by 8 is achieved by wiring accumulator bits `Q5:Q3` into an output `74LS273` register.
* **Control Logic:** An astable `NE555` sample clock, `74LS04` inverters, and a `74LS161` 4-bit counter automatically latch the quotient at count 8 and clear the accumulator for the next batch.

### 5. 8-Point Moving Average FIR Filter

* **Purpose:** Real-time linear-phase low-pass FIR filter that smooths step transitions and attenuates high-frequency variance.
* **Architecture:** Implemented as a hardware-efficient recursive **Cascaded Integrator-Comb (CIC-style)** structure rather than 7 parallel adders:
  $$H(z) = \frac{1}{8} \cdot \frac{1 - z^{-8}}{1 - z^{-1}}$$
  $$S[n] = S[n-1] + x[n] - x[n-8], \qquad y[n] = \left\lfloor \frac{S[n]}{8} \right\rfloor$$
* **Hardware:** `74LS273` shift registers (8-sample delay line) and accumulator, `74LS283` adders, `74LS04` inverters (for two's complement subtraction of $x[n-8]$), an `NE555` clock generator, and a `CD4511` display driver.

### 6. First-Order Backward Difference FIR Filter (Slope Calculator)

* **Purpose:** High-pass discrete-time differentiator that calculates the rate of change between consecutive samples:
  $$y[n] = x[n] - x[n-1], \qquad H(z) = 1 - z^{-1}$$
* **Hardware:** A `74LS273` register stores $x[n]$ and $x[n-1]$, while `74LS04` inverters and a `74LS283` adder compute the signed two's complement difference ($-7 \le y[n] \le +7$).
* **Magnitude & Polarity:** `74LS86` XOR gates and a second `74LS283` extract the absolute magnitude $|\Delta x / \Delta t|$ ($0\text{--}7$) for the 7-segment display, while the sign bit drives a dedicated red LED (`D1`) to indicate a falling (negative) slope.

## Key Components

| Category | Components Used |
| ----- | ----- |
| **Analog & Sensing** | LDR, `LM358N` Op-Amp, `LM339` Quad Comparator, `2N2222` NPN Transistor |
| **Timing & Clocking** | `NE555` Timer IC |
| **Digital Logic & DSP** | `74LS148` (Priority Encoder), `74LS283` (4-Bit Adder), `74LS273` / `74273` (Octal D Flip-Flop), `74LS161` (4-Bit Counter), `74LS86` (XOR), `74LS32` (OR), `74LS04` (NOT) |
| **Display** | `CD4511` (BCD-to-7-Segment Decoder), Common-Cathode 7-Segment Displays, Red Polarity LED |

## Testing & Verification

All subsystems were validated in two phases:

1. **Proteus Simulation:** Frequency response analysis of the Sallen-Key LPF, DC threshold sweeps of the Flash ADC, and dynamic logic-state testing of the stability, averaging, and slope circuits.
2. **Physical Breadboard Verification:**
   * **Analog & ADC:** Verified full $0\text{--}7$ range swing, $50/100\text{ Hz}$ ripple rejection on an oscilloscope, and flicker-free operation under lab fluorescent/LED lighting.
   * **Stability & Timer:** Verified $30\text{ s}$ minimum and $300\text{ s}$ maximum windows with a stopwatch, confirming rejection of mid-window fluctuations.
   * **Digital Filters:** Verified step responses (e.g., linear 8-step ramp $0 \to 0 \to 1 \to 2 \to 3 \to 4 \to 5 \to 6 \to 7$ on the moving average filter and signed step deltas on the slope calculator) using an **Arduino Uno** as a controlled parallel test-vector and clock harness.

---

*Department of Electrical Engineering, University of Moratuwa*