import processing.serial.*;

Serial myPort;
PrintWriter output;
String fileName = "noise_samples.csv";
long sampleCount = 0;

void setup() {
  size(350, 150);
  
  printArray(Serial.list());
  String portName = Serial.list()[0]; // Change [0] to your Arduino's port index
  
  myPort = new Serial(this, portName, 115200);
  myPort.clear();
  myPort.bufferUntil('\n');
  
  // Open a fast file stream directly to your sketch folder
  output = createWriter(fileName);
  output.println("Arduino_us,A0_Value"); // Write CSV header once
}

void draw() {
  background(30);
  fill(255);
  textAlign(CENTER, CENTER);
  text("Recording at 1 kHz to " + fileName + "\nSamples captured: " + sampleCount + "\n\nPress ANY KEY to stop & save", width/2, height/2);
}

void serialEvent(Serial p) {
  String inString = trim(p.readStringUntil('\n'));
  
  if (inString != null && inString.length() > 0) {
    // Skip any partial first line that lacks a comma
    if (inString.indexOf(',') > 0) {
      output.println(inString);
      sampleCount++;
    }
  }
}

void keyPressed() {
  output.flush(); // Write remaining buffered data to disk
  output.close(); // Close the file cleanly
  println("Saved " + sampleCount + " samples to " + fileName);
  exit();
}
