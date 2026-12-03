% Magnitude Response of 8-Point Moving Average Filter:
% H(z) = (1/8) * (1 - z^-8) / (1 - z^-1)
b = ones(1, 8) / 8;                     % Expanded FIR coefficients (avoids 0/0 NaN at DC)
a = 1;

[H, w] = freqz(b, a, 512);              % Evaluate H(e^jw) from 0 to pi
mag = abs(H);                           % Linear magnitude |H(e^jw)|

figure;
plot(w/pi, mag, 'LineWidth', 1.8);
grid on;
xlabel('Normalized Frequency (\times\pi rad/sample)');
ylabel('|H(e^{j\omega})|');
title('Magnitude Response of 8-Point Moving Average FIR Filter');
xlim([0 1]);
ylim([0 1.1]);
xticks([0 0.25 0.5 0.75 1]);
xticklabels({'0 (DC)', '0.25\pi', '0.5\pi', '0.75\pi', '\pi (Nyquist)'});z