% Magnitude Response of First-Order Backward Difference Filter: H(z) = 1 - z^-1
b = [1, -1];                            % Filter coefficients
a = 1;

[H, w] = freqz(b, a, 512);              % Evaluate H(e^jw) from 0 to pi
mag = abs(H);                           % Linear magnitude |H(e^jw)| = 2|sin(w/2)|

figure;
plot(w/pi, mag, 'LineWidth', 1.8);
grid on;
xlabel('Normalized Frequency (\times\pi rad/sample)');
ylabel('|H(e^{j\omega})|');
title('Magnitude Response of First-Order Backward Difference (Slope) Filter');
xlim([0 1]);
ylim([0 2.2]);
xticks([0 0.25 0.5 0.75 1]);
xticklabels({'0 (DC)', '0.25\pi', '0.5\pi', '0.75\pi', '\pi (Nyquist)'});