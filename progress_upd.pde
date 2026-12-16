/*
 * Project Title: [Constellations]
 * Group Name: KINITASH
 * Members: [Rodriguez, Kenneth R. & Mendoza, Ashlee Khan P]
 * Date: December 15, 2026
 * Description: [smth smth]
 * How to Use: [smthhh]
 * AI-Use Statement: [With the assistance of AI tools, we used gemini and claude.]
 */

float[] starX = {140, 250, 340, 460, 540, 390};
float[] starY = {160, 120, 210, 140, 250, 310};

boolean[] connected = new boolean[starX.length];
IntList order = new IntList();

boolean showLabels = true;
void setup() {
  size(870, 650);
}
void draw() {
  background(15, 20, 45);
  drawConstellationLines();
  drawAllStars();
  drawControlsHint();
}
void drawConstellationLines() {
  if (order.size() >= 2) {
    stroke(130, 190, 255);
    strokeWeight(2);
    for (int i = 0; i < order.size() - 1; i++) {
      int a = order.get(i);
      int b = order.get(i + 1);
      line(starX[a], starY[a], starX[b], starY[b]);
    }
  }
}
void drawAllStars() {
  for (int i = 0; i < starX.length; i++) {
    noStroke();
    if (connected[i]) {
      fill(150, 220, 255);
      ellipse(starX[i], starY[i], 16, 16);
    } else {
      fill(255, 248, 210);
      ellipse(starX[i], starY[i], 10, 10);
    }

    if (showLabels) {
      fill(210, 225, 255);
      textSize(12);
      text("S" + i, starX[i] + 8, starY[i] - 6);
    }
  }
}
void drawControlsHint() {
  fill(180, 195, 230);
  textSize(13);
  text("Click stars to connect  |  [C] Clear lines  |  [L] Toggle labels  |  [R] Reset", 20, height - 20);
}
int findClickedStar(float mx, float my) {
  for (int i = 0; i < starX.length; i++) {
    float d = dist(mx, my, starX[i], starY[i]);
    if (d < 15) {
      return i;
    }
  }
  return -1;
}
void clearConstellation() {
  order.clear();
  for (int i = 0; i < connected.length; i++) {
    connected[i] = false;
  }
}
void mousePressed() {
  int idx = findClickedStar(mouseX, mouseY);
  if (idx != -1) {
    connected[idx] = true;
    order.append(idx);
  }
}
void keyPressed() {
  if (key == 'c' || key == 'C') {
    clearConstellation();
  } else if (key == 'l' || key == 'L') {
    showLabels = !showLabels;
  } else if (key == 'r' || key == 'R') {
    clearConstellation();
    showLabels = true;
  }
}
