/*
 * Project Title: [Weather smth]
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

void setup() {
  size(870, 650);
}

void draw() {
  background(15, 20, 45);
  drawConstellationLines();
  drawAllStars();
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
  }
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

void mousePressed() {
  int idx = findClickedStar(mouseX, mouseY);
  if (idx != -1) {
    connected[idx] = true;
    order.append(idx);
  }
}
