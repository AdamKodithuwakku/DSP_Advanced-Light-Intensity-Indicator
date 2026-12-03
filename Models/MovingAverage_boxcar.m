% First-Order Backward Difference (Slope) FIR Filter Impulse Response
n = -2:5;                               % Time index range
h = (n == 0) - (n == 1);                % h[0] = +1, h[1] = -1, 0 otherwise

% Plot Impulse Response h[n]
figure;
stem(n, h, 'filled', 'LineWidth', 1.5, 'MarkerSize', 6);
grid on;
xlabel('Sample Index n');
ylabel('h[n]');
title('Impulse Response of First-Order Backward Difference (Slope) Filter');
xlim([-2 5]);
ylim([-1.5 1.5]);
yticks([-1 0 1]);