const int PIN = A0;
const unsigned long SAMPLE_INTERVAL_US = 1000; // 1000 us = 1 ms (1000 Hz)
unsigned long lastSampleTime = 0;

void setup() {
  Serial.begin(115200);
}

void loop() {
  unsigned long currentTime = micros();
  
  if (currentTime - lastSampleTime >= SAMPLE_INTERVAL_US) {
    lastSampleTime += SAMPLE_INTERVAL_US; // Keeps exact 1 ms spacing without drift
    
    // Print elapsed microseconds and ADC value separated by a comma
    Serial.print(currentTime);
    Serial.print(",");
    Serial.println(analogRead(PIN));
  }
}
