// embroidery parameters
float pixelSize = 5;
float letterSize = 5;
float embroideryScale = 1.0; // <— change this to make embroidery bigger or smaller

String inputText = ""; // starts empty -> input from user

HashMap<Character, int[][]> patternMap_0 = new HashMap<Character, int[][]>();
HashMap<Character, int[][]> patternMap_45 = new HashMap<Character, int[][]>();

PFont courier;

// background image
PImage bgImage;
boolean imageLoaded = false;

void setup() {
  size(700, 700);
  setupPatterns_0(patternMap_0);
  setupPatterns_45(patternMap_45);

  courier = createFont("Courier", 32);
  textFont(courier);
  textAlign(CENTER, CENTER);
  textSize(20);
}

void draw() {
  if (imageLoaded && bgImage != null) {
    image(bgImage, 0, 0, width, height);  // draw BW + cropped background image
  } else {
    background(0);
    fill(250);
    text("PRESS '0' TO LOAD AN IMAGE", width/2, height/2);
    textSize(15);
    text("press 'TAB' to restart", 107, height-20);
    text("press 'ENTER' to save the result", 152, height-40);
    text("press '+' or '-' to resize embroidery", 175, height-60);
    textSize(20);
    return;
  }

  // draw embroidery on top of background
  drawEmbroidery(inputText.toUpperCase());

  // draw current text input
  textSize(20);
  textAlign(CENTER, BOTTOM);

  int tx = width / 2;
  int ty = height - 20;
  color bgCol = bgImage.get(tx, ty);
  float b = brightness(bgCol);

  if (b > 128) fill(0);
  else fill(255);
  text(": " + inputText, width/2, height - 10);
}

//user input 
void folderSelected(File folder) {
  if (folder == null) {
    println("No folder selected.");
    return;
  }
  selectInput("Select an image:", "fileSelected", folder);
}

void keyPressed() {
  if (key == '0') {
    selectFolder("Select the Desktop folder:", "folderSelected");
  } else if (key == ENTER || key == RETURN) {
    String safeText = inputText.trim().replaceAll("[^a-zA-Z0-9_-]", "_"); //saves file name with the input text
    if (safeText.equals("")) safeText = "EMPTY";
    String filename = "result-" + safeText.toUpperCase() + ".png";
    save(filename);
    println("Saved result as: " + filename);
  } else if (key == BACKSPACE) {
    if (inputText.length() > 0) inputText = inputText.substring(0, inputText.length() - 1);
  } else if (key == ' ') {
    inputText += " ";
  } else if (key == TAB) {
    resetSketch();
  } else if (key == '+') { //embroidery scaling
    embroideryScale += 0.5;
    println("Scale: " + embroideryScale);
  } else if (key == '-') {
    embroideryScale = max(0.5, embroideryScale - 0.5);
    println("Scale: " + embroideryScale);
  } else {
    if (Character.isLetter(key)) {
      inputText += key;
    }
  }
}

void resetSketch() {
  inputText = "";
  imageLoaded = false;
  bgImage = null;
  background(0);
  fill(250);
  textAlign(CENTER, CENTER);
  text("Press '0' to load an image", width/2, height/2);
  println("Sketch restarted.");
}

void fileSelected(File selection) {
  if (selection == null) {
    println("No file selected");
    return;
  }
  PImage temp = loadImage(selection.getAbsolutePath());
  if (temp != null) {
    int minDim = min(temp.width, temp.height);
    int startX = (temp.width  - minDim) / 2;
    int startY = (temp.height - minDim) / 2;
    bgImage = temp.get(startX, startY, minDim, minDim);
    bgImage.resize(width, height);
    bgImage.filter(GRAY);
    imageLoaded = true;
  }
}

// embroidery drawing
void drawEmbroidery(String text) {
  pushMatrix();
  translate(width / 2, height / 2);
  scale(embroideryScale);   // <— this scales the entire embroidery
  translate(-width / 2, -height / 2);

  int centerX = width / 2;
  int centerY = height / 2;
  int layer = 0;
  boolean colorToggle = true;

  for (int i = 0; i < text.length(); i++) {
    char letter = text.charAt(i);
    if (!patternMap_0.containsKey(letter)) {
      println("No pattern for " + letter);
      continue;
    }

    color fillColor = colorToggle ? color(255, 0, 0) : color(0);
    float intial_offset = 2 * pixelSize;

    if (layer % 2 == 1) {
      int[][] pattern = patternMap_45.get(letter);
      float offset = (layer + 1) / 2 * (letterSize * (pixelSize - 3));
      drawLetter(pattern, centerX - offset, centerY - offset, fillColor, 270);
      drawLetter(pattern, centerX + offset, centerY - offset, fillColor, 0);
      drawLetter(pattern, centerX + offset, centerY + offset, fillColor, 90);
      drawLetter(pattern, centerX - offset, centerY + offset, fillColor, 180);
    } else {
      int[][] pattern = patternMap_0.get(letter);
      float offset = (layer + 1) / 2 * (letterSize * (pixelSize - 2)) + intial_offset;
      drawLetter(pattern, centerX, centerY - offset, fillColor, 0);
      drawLetter(pattern, centerX + offset, centerY, fillColor, 90);
      drawLetter(pattern, centerX, centerY + offset, fillColor, 180);
      drawLetter(pattern, centerX - offset, centerY, fillColor, 270);
    }

    colorToggle = !colorToggle;
    layer++;
  }

  popMatrix();
}

void drawCross(float x, float y, float size, color c) {
  stroke(c);
  strokeWeight(size / 3.0);
  line(x, y, x + size, y + size);
  line(x + size, y, x, y + size);
}

void drawLetter(int[][] pattern, float x, float y, color c, float rotationDegrees) {
  pushMatrix();
  translate(x, y);
  rotate(radians(rotationDegrees));
  float x_offset = pixelSize * letterSize * -0.5;
  float y_offset = pixelSize * letterSize * -0.5;
  translate(x_offset, y_offset);

  for (int i = 0; i < pattern.length; i++) {
    for (int j = 0; j < pattern[i].length; j++) {
      if (pattern[i][j] == 1) {
        drawCross(j * pixelSize, i * pixelSize, pixelSize, c);
      }
    }
  }
  popMatrix();
}
