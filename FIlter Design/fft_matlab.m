% 1. Load the data 
% readtable automatically uses the first row as variable (column) names
data = readtable('sketch_261117b/noise_samples.csv'); 

% 2. Extract time and signal values
% Use the exact exact name of your first column heading if it's not 'Time'
% For example, if it's named 'Time', use: t = data.Time; 
% Or use column indexing to grab the first column regardless of its name:
t = data{:, 1};       

% Extract the A0 column using the heading name
y = data.A0_Value;          

% 3. Define signal parameters
% 1 ms sample time = 0.001 seconds -> Fs = 1000 Hz
Fs = 1000;            
L = length(y);        

% 4. Compute the FFT
Y = fft(y);

% 5. Compute the two-sided amplitude spectrum P2
P2 = abs(Y/L);

% 6. Compute the single-sided amplitude spectrum P1
P1 = P2(1:floor(L/2)+1);
P1(2:end-1) = 2*P1(2:end-1);

% 7. Define the frequency domain vector
f = Fs*(0:floor(L/2))/L;

% 8. Plot the results
figure;

% Time Domain Plot
subplot(2,1,1);
plot(t, y);
title('Time Domain Signal (A0)');
xlabel('Time');
ylabel('Amplitude');
grid on;

% Frequency Domain Plot
subplot(2,1,2);
plot(f, P1);
title('Single-Sided Amplitude Spectrum');
xlabel('Frequency (Hz)');
ylabel('|P1(f)|');
grid on;