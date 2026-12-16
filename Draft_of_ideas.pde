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

void setup() {
  size(700, 450);
}

void draw() {
  background(15, 20, 45);
  drawAllStars();
}

void drawAllStars() {
  for (int i = 0; i < starX.length; i++) {
    noStroke();
    fill(255, 248, 210);
    ellipse(starX[i], starY[i], 10, 10);
  }
}
