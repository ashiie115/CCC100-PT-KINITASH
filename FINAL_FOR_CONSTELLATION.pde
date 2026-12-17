/*
 * Project Title: [Constellations]
 * Group Name: KINITASH
 * Members: [Rodriguez, Kenneth R. & Mendoza, Ashlee Khan P]
 * Date: December 15, 2026
 * Description: [Interactive learning about the stars.]
 * How to Use: [A user picks a constellation or zodiac sign by clicking one of the previews at the bottom,
 follow the previews and after following the preview it reads the origin/fun-fact about that particular constellation
 or zodiac.]
 * AI-Use Statement: [With the assistance of AI tools, we used gemini and claude.]
 */


String titleText = "Click a zodiac preview for a guide, then connect the stars!";
String helpText = "Click preview for guide  |  Click stars to connect  |  [C] Clear  |  [R] Reset";

float[] starX = {
  115, 195, 245, 275,
  360, 425, 375, 485, 545,
  635, 620, 645, 745, 765, 730,
  145, 205, 185, 255, 305,
  395, 525, 515, 465, 485, 535,
  655, 725, 765, 815, 875, 895
};

float[] starY = {
  165, 180, 200, 235,
  155, 210, 245, 245, 280,
  155, 215, 265, 255, 205, 165,
  340, 405, 475, 425, 445,
  455, 435, 385, 375, 335, 345,
  340, 365, 415, 455, 450, 415
};

boolean[] connected = new boolean[starX.length];
int[] lineStart = new int[300];
int[] lineEnd = new int[300];
int lineCount = 0;
int lastClickedStar = -1;

// Background stars
int bgStarCount = 130;
float[] bgX = new float[bgStarCount];
float[] bgY = new float[bgStarCount];
float[] bgSize = new float[bgStarCount];
float[] bgSpeed = new float[bgStarCount];

String[] zodiacNames = {
  "Aries",
  "Taurus",
  "Gemini",
  "Cancer",
  "Leo",
  "Scorpio"
};

String[] zodiacFacts = {
  "Fun Fact: Known as the Ram in Greek myth, Aries sits between Pisces and Taurus and holds the spot where the sun once marked the spring equinox.",
  "Fun Fact: Taurus represents the white bull and features the famous V-shaped horns and bright reddish star Aldebaran near the Pleiades star cluster.",
  "Fun Fact: Named after twin brothers Castor and Pollux, Gemini's two bright stars sit close together and are easy to spot during winter nights.",
  "Fun Fact: Cancer is the faintest of the twelve zodiac signs, but it hides the Beehive Cluster—a bright group of stars visible with binoculars.",
  "Fun Fact: Leo looks like a crouching lion with a curved 'sickle' for its head and mane, led by the bright star Regulus along the ecliptic.",
  "Fun Fact: Scorpio traces a long curved tail ending in a stinger near the southern sky, anchored by bright red Antares, which means 'rival of Mars.'"
};

int[][] zodiacStars = {
  {0, 1, 2, 3},
  {4, 5, 6, 7, 8},
  {9, 10, 11, 12, 13, 14},
  {15, 16, 17, 18, 19},
  {20, 21, 22, 23, 24, 25},
  {26, 27, 28, 29, 30, 31}
};

int[][] lineA = {
  {0, 1, 2},
  {4, 6, 5, 7},
  {9, 10, 11, 12, 13, 14, 10},
  {15, 16, 16, 18},
  {20, 21, 22, 22, 23, 24},
  {26, 27, 28, 29, 30}
};

int[][] lineB = {
  {1, 2, 3},
  {5, 5, 7, 8},
  {10, 11, 12, 13, 14, 9, 13},
  {16, 17, 18, 19},
  {21, 22, 20, 23, 24, 25},
  {27, 28, 29, 30, 31}
};

boolean[] discovered = new boolean[zodiacNames.length];
int activeFact = -1;
int selectedGuide = -1;
int hoveredStar = -1;

PFont headerFont;
PFont bodyFont;

// UNDO AND REDO VARIABLES
int[] clickHistory = new int[300];
int historyCount = 0;
int historyPosition = 0;


// SETUP
void setup() {
  size(1040, 680);
  headerFont = createFont("Georgia Italic", 22);
  bodyFont = createFont("SansSerif", 13);
  makeBgStars();
}


// MAIN DRAW LOOP
void draw() {
  background(12, 17, 42);
  hoveredStar = findStarAt(mouseX, mouseY);

  drawBgStars();
  drawHeader();
  drawFactBanner();

  if (selectedGuide != -1) {
    drawSelectedGuide(selectedGuide);
  }

  drawPlayerLines();

  // Show the real-world animal/person outline after discovery.
  for (int i = 0; i < discovered.length; i++) {
    if (discovered[i]) {
      drawRealForm(i);
    }
  }

  drawStars();
  drawPreviewCards();
  drawFooter();
}


// GENERATE BACKGROUND STARS
void makeBgStars() {
  for (int i = 0; i < bgStarCount; i++) {
    bgX[i] = random(width);
    bgY[i] = random(515);
    bgSize[i] = random(1.4, 3.5);
    bgSpeed[i] = random(0.2, 0.8);
  }
}


// DRAW MOVING BACKGROUND STARS
void drawBgStars() {
  noStroke();

  for (int i = 0; i < bgStarCount; i++) {

    if (i % 3 == 0) {
      fill(195, 220, 255, 135);
    } else {
      fill(255, 247, 215, 115);
    }

    ellipse(bgX[i], bgY[i], bgSize[i], bgSize[i]);

    bgX[i] += bgSpeed[i];

    if (bgX[i] > width) {
      bgX[i] = 0;
      bgY[i] = random(515);
    }
  }
}


// DRAW HEADER
void drawHeader() {
  noStroke();
  fill(235, 225, 255);
  textFont(headerFont);
  textAlign(CENTER, TOP);
  text(titleText, width / 2, 16);

  fill(255, 232, 165);
  textFont(bodyFont);
  textAlign(RIGHT, TOP);
  text("Discovered: " + countDiscovered() + "/" + zodiacNames.length, width - 24, 20);
  textAlign(LEFT, BASELINE);
}


// DRAW FACT BANNER
void drawFactBanner() {
  if (activeFact == -1) {
    return;
  }

  fill(22, 32, 72, 240);
  stroke(255, 232, 165);
  strokeWeight(1.5);
  rect(110, 52, width - 220, 82, 10);

  noStroke();
  fill(255, 232, 165);
  textFont(bodyFont);
  textSize(16);
  text(zodiacNames[activeFact], 128, 74);

  fill(235, 242, 255);
  textSize(13);
  text(zodiacFacts[activeFact], 128, 95, width - 256, 34);
}


// DRAW SELECTED CONSTELLATION GUIDE
void drawSelectedGuide(int idx) {
  stroke(175, 215, 255, 75);
  strokeWeight(2);

  for (int i = 0; i < lineA[idx].length; i++) {
    int a = lineA[idx][i];
    int b = lineB[idx][i];

    line(starX[a], starY[a], starX[b], starY[b]);
  }
}


// DRAW PLAYER CONNECTIONS
void drawPlayerLines() {
  stroke(160, 215, 255);
  strokeWeight(3);

  for (int i = 0; i < lineCount; i++) {
    int a = lineStart[i];
    int b = lineEnd[i];

    line(starX[a], starY[a], starX[b], starY[b]);
  }
}


// DRAW MAIN STARS
void drawStars() {
  for (int i = 0; i < starX.length; i++) {
    noStroke();

    if (connected[i]) {
      fill(150, 220, 255, 85);
      ellipse(starX[i], starY[i], 30, 30);

      fill(205, 242, 255);
      ellipse(starX[i], starY[i], 14, 14);
    } else if (i == hoveredStar) {
      fill(255, 235, 160, 95);
      ellipse(starX[i], starY[i], 28, 28);

      fill(255, 248, 210);
      ellipse(starX[i], starY[i], 13, 13);
    } else {
      fill(255, 244, 195, 50);
      ellipse(starX[i], starY[i], 22, 22);

      fill(255, 248, 215);
      ellipse(starX[i], starY[i], 11, 11);
    }
  }
}


// DRAW ZODIAC PREVIEW CARDS
void drawPreviewCards() {
  int count = zodiacNames.length;
  float gap = 12;
  float cardW = (width - 40 - gap * (count - 1)) / count;
  float cardH = 88;
  float cardY = 532;

  textFont(bodyFont);

  for (int i = 0; i < count; i++) {
    float x = 20 + i * (cardW + gap);

    if (i == selectedGuide) {
      fill(38, 56, 112, 245);
      stroke(255, 232, 165);
      strokeWeight(2);
    } else if (discovered[i]) {
      fill(24, 42, 76, 230);
      stroke(150, 235, 205);
      strokeWeight(1.5);
    } else {
      fill(18, 26, 56, 215);
      stroke(110, 140, 200, 140);
      strokeWeight(1);
    }

    rect(x, cardY, cardW, cardH, 8);

    noStroke();
    fill(discovered[i] ? color(175, 245, 215) : color(230, 238, 255));
    textSize(13);
    text(zodiacNames[i], x + 9, cardY + 19);

    fill(i == selectedGuide ? color(255, 232, 165) : color(165, 185, 220));
    textSize(10);

    if (i == selectedGuide) {
      text("Guide shown", x + 9, cardY + 35);
    } else if (discovered[i]) {
      text("Discovered", x + 9, cardY + 35);
    } else {
      text("Click for guide", x + 9, cardY + 35);
    }

    drawMiniPattern(i, x + 12, cardY + 45, cardW - 24, 32);
  }
}


// DRAW MINIATURE CONSTELLATION PATTERN
void drawMiniPattern(int idx, float bx, float by, float bw, float bh) {
  int[] list = zodiacStars[idx];

  float minX = starX[list[0]];
  float maxX = starX[list[0]];
  float minY = starY[list[0]];
  float maxY = starY[list[0]];

  for (int i = 1; i < list.length; i++) {
    float sx = starX[list[i]];
    float sy = starY[list[i]];

    if (sx < minX) minX = sx;
    if (sx > maxX) maxX = sx;
    if (sy < minY) minY = sy;
    if (sy > maxY) maxY = sy;
  }

  float spanX = max(maxX - minX, 1);
  float spanY = max(maxY - minY, 1);

  stroke(160, 210, 255, 185);
  strokeWeight(1.4);

  for (int i = 0; i < lineA[idx].length; i++) {
    int s1 = lineA[idx][i];
    int s2 = lineB[idx][i];

    float x1 = bx + ((starX[s1] - minX) / spanX) * bw;
    float y1 = by + ((starY[s1] - minY) / spanY) * bh;

    float x2 = bx + ((starX[s2] - minX) / spanX) * bw;
    float y2 = by + ((starY[s2] - minY) / spanY) * bh;

    line(x1, y1, x2, y2);
  }

  noStroke();
  fill(255, 246, 200);

  for (int i = 0; i < list.length; i++) {
    int s = list[i];

    float px = bx + ((starX[s] - minX) / spanX) * bw;
    float py = by + ((starY[s] - minY) / spanY) * bh;

    ellipse(px, py, 4, 4);
  }
}


// DRAW FOOTER AND UNDO/REDO BUTTONS
void drawFooter() {
  noStroke();
  fill(180, 200, 235);
  textFont(bodyFont);
  textSize(12);
  text(helpText, 20, height - 16);

  // Undo button
  if (historyPosition > 0) {
    fill(50, 75, 125);
  } else {
    fill(35, 42, 65);
  }

  stroke(130, 165, 210);
  strokeWeight(1);
  rect(800, 490, 90, 30, 6);

  fill(255);
  textAlign(CENTER, CENTER);
  text("Undo", 845, 505);

  // Redo button
  if (historyPosition < historyCount) {
    fill(50, 75, 125);
  } else {
    fill(35, 42, 65);
  }

  stroke(130, 165, 210);
  rect(900, 490, 90, 30, 6);

  fill(255);
  text("Redo", 945, 505);

  textAlign(LEFT, BASELINE);
}



// DRAW THE REAL-WORLD CONSTELLATION FORM AFTER DISCOVERY
void drawRealForm(int idx) {
  int[] list = zodiacStars[idx];

  float minX = starX[list[0]];
  float maxX = starX[list[0]];
  float minY = starY[list[0]];
  float maxY = starY[list[0]];

  for (int i = 1; i < list.length; i++) {
    minX = min(minX, starX[list[i]]);
    maxX = max(maxX, starX[list[i]]);
    minY = min(minY, starY[list[i]]);
    maxY = max(maxY, starY[list[i]]);
  }

  // Add room around the star pattern for the illustration.
  float x = minX - 12;
  float y = minY - 12;
  float w = max(maxX - minX + 24, 1);
  float h = max(maxY - minY + 24, 1);

  pushStyle();
  noFill();
  stroke(255, 218, 145, 190);
  strokeWeight(2.2);
  strokeJoin(ROUND);
  strokeCap(ROUND);

  // Each path uses coordinates from 0 to 1 within the constellation area.
  if (idx == 0) {
    // ARIES: ram head, curled horns, ears.
    drawFormPath(x, y, w, h, new float[] {
      0.28, 0.25, 0.20, 0.12, 0.12, 0.04, 0.25, 0.10,
      0.38, 0.22, 0.50, 0.34, 0.62, 0.22, 0.75, 0.10,
      0.88, 0.04, 0.88, 0.13, 0.80, 0.25, 0.70, 0.30,
      0.68, 0.55, 0.58, 0.75, 0.50, 0.88, 0.42, 0.75,
      0.32, 0.55, 0.28, 0.25
      });
    drawFormLine(x, y, w, h, 0.30, 0.38, 0.12, 0.48);
    drawFormLine(x, y, w, h, 0.70, 0.38, 0.88, 0.48);
    drawFormLine(x, y, w, h, 0.40, 0.55, 0.46, 0.58);
    drawFormLine(x, y, w, h, 0.54, 0.58, 0.60, 0.55);
  } else if (idx == 1) {
    // TAURUS: bull head, horns, ears, and broad face.
    drawFormPath(x, y, w, h, new float[] {
      0.30, 0.30, 0.18, 0.12, 0.08, 0.08, 0.15, 0.34,
      0.28, 0.43, 0.35, 0.72, 0.50, 0.92, 0.65, 0.72,
      0.72, 0.43, 0.85, 0.34, 0.92, 0.08, 0.82, 0.12,
      0.70, 0.30, 0.50, 0.38, 0.30, 0.30
      });
    drawFormLine(x, y, w, h, 0.28, 0.43, 0.12, 0.52);
    drawFormLine(x, y, w, h, 0.72, 0.43, 0.88, 0.52);
    drawFormLine(x, y, w, h, 0.38, 0.56, 0.44, 0.58);
    drawFormLine(x, y, w, h, 0.56, 0.58, 0.62, 0.56);
    drawFormLine(x, y, w, h, 0.43, 0.75, 0.57, 0.75);
  } else if (idx == 2) {
    // GEMINI: two simplified standing twin figures.
    drawFormPath(x, y, w, h, new float[] {
      0.18, 0.25, 0.18, 0.10, 0.30, 0.04, 0.42, 0.10,
      0.42, 0.25, 0.34, 0.34, 0.30, 0.48, 0.20, 0.62,
      0.12, 0.90, 0.30, 0.90, 0.36, 0.64, 0.42, 0.48
      });
    drawFormPath(x, y, w, h, new float[] {
      0.58, 0.25, 0.58, 0.10, 0.70, 0.04, 0.82, 0.10,
      0.82, 0.25, 0.74, 0.34, 0.70, 0.48, 0.60, 0.62,
      0.52, 0.90, 0.70, 0.90, 0.76, 0.64, 0.82, 0.48
      });
    drawFormLine(x, y, w, h, 0.34, 0.45, 0.66, 0.45);
    drawFormLine(x, y, w, h, 0.34, 0.60, 0.66, 0.60);
  } else if (idx == 3) {
    // CANCER: crab shell, claws, and legs.
    drawFormPath(x, y, w, h, new float[] {
      0.28, 0.35, 0.35, 0.20, 0.50, 0.16, 0.65, 0.20,
      0.72, 0.35, 0.70, 0.58, 0.60, 0.72, 0.40, 0.72,
      0.30, 0.58, 0.28, 0.35
      });
    drawFormPath(x, y, w, h, new float[] {
      0.28, 0.38, 0.12, 0.25, 0.06, 0.12, 0.18, 0.10,
      0.30, 0.28
      });
    drawFormPath(x, y, w, h, new float[] {
      0.72, 0.38, 0.88, 0.25, 0.94, 0.12, 0.82, 0.10,
      0.70, 0.28
      });
    drawFormLine(x, y, w, h, 0.36, 0.65, 0.20, 0.88);
    drawFormLine(x, y, w, h, 0.46, 0.70, 0.40, 0.96);
    drawFormLine(x, y, w, h, 0.64, 0.65, 0.80, 0.88);
    drawFormLine(x, y, w, h, 0.54, 0.70, 0.60, 0.96);
  } else if (idx == 4) {
    // LEO: lion's mane, face, body, legs, and tail.
    drawFormPath(x, y, w, h, new float[] {
      0.18, 0.34, 0.12, 0.18, 0.25, 0.08, 0.38, 0.12,
      0.50, 0.04, 0.62, 0.12, 0.76, 0.08, 0.88, 0.22,
      0.82, 0.38, 0.72, 0.50, 0.62, 0.58, 0.38, 0.58,
      0.28, 0.50, 0.18, 0.34
      });
    drawFormPath(x, y, w, h, new float[] {
      0.34, 0.32, 0.42, 0.22, 0.58, 0.22, 0.66, 0.32,
      0.62, 0.48, 0.50, 0.54, 0.38, 0.48, 0.34, 0.32
      });
    drawFormLine(x, y, w, h, 0.30, 0.58, 0.25, 0.82);
    drawFormLine(x, y, w, h, 0.42, 0.58, 0.42, 0.88);
    drawFormLine(x, y, w, h, 0.62, 0.58, 0.66, 0.88);
    drawFormLine(x, y, w, h, 0.72, 0.55, 0.82, 0.78);
    drawFormPath(x, y, w, h, new float[] {
      0.72, 0.58, 0.90, 0.68, 0.96, 0.56, 0.92, 0.48
      });
  } else if (idx == 5) {
    // SCORPIO: pincers, segmented body, curved tail, and stinger.
    drawFormPath(x, y, w, h, new float[] {
      0.22, 0.38, 0.10, 0.24, 0.04, 0.10, 0.20, 0.16,
      0.32, 0.34
      });
    drawFormPath(x, y, w, h, new float[] {
      0.78, 0.38, 0.90, 0.24, 0.96, 0.10, 0.80, 0.16,
      0.68, 0.34
      });
    drawFormPath(x, y, w, h, new float[] {
      0.28, 0.42, 0.40, 0.32, 0.58, 0.32, 0.72, 0.42,
      0.66, 0.62, 0.50, 0.72, 0.34, 0.62, 0.28, 0.42
      });
    drawFormPath(x, y, w, h, new float[] {
      0.62, 0.55, 0.76, 0.68, 0.84, 0.78, 0.82, 0.90,
      0.70, 0.98
      });
    drawFormLine(x, y, w, h, 0.36, 0.58, 0.20, 0.82);
    drawFormLine(x, y, w, h, 0.44, 0.68, 0.38, 0.94);
    drawFormLine(x, y, w, h, 0.58, 0.68, 0.64, 0.94);
    drawFormLine(x, y, w, h, 0.66, 0.58, 0.82, 0.82);
  }

  popStyle();
}

// DRAW ONE CONNECTED OUTLINE PATH USING NORMALIZED COORDINATES.
void drawFormPath(float x, float y, float w, float h, float[] points) {
  beginShape();
  for (int i = 0; i < points.length; i += 2) {
    vertex(x + points[i] * w, y + points[i + 1] * h);
  }
  endShape();
}

// DRAW ONE DETAIL LINE USING NORMALIZED COORDINATES.
void drawFormLine(float x, float y, float w, float h,
  float x1, float y1, float x2, float y2) {
  line(x + x1 * w, y + y1 * h, x + x2 * w, y + y2 * h);
}


// FIND STAR UNDER MOUSE POINTER
int findStarAt(float mx, float my) {
  for (int i = 0; i < starX.length; i++) {
    if (dist(mx, my, starX[i], starY[i]) < 18) {
      return i;
    }
  }

  return -1;
}


// COUNT DISCOVERED CONSTELLATIONS
int countDiscovered() {
  int total = 0;

  for (int i = 0; i < discovered.length; i++) {
    if (discovered[i]) {
      total++;
    }
  }

  return total;
}


// CHECK IF ALL STARS OF A ZODIAC ARE CONNECTED
boolean allZodiacConnected(int idx) {
  int[] list = zodiacStars[idx];

  for (int i = 0; i < list.length; i++) {
    if (!connected[list[i]]) {
      return false;
    }
  }

  return true;
}


// CHECK IF A STAR BELONGS TO AN ALREADY DISCOVERED ZODIAC
boolean isStarLocked(int star) {
  for (int i = 0; i < zodiacStars.length; i++) {

    if (discovered[i]) {
      int[] list = zodiacStars[i];

      for (int j = 0; j < list.length; j++) {
        if (list[j] == star) {
          return true;
        }
      }
    }
  }

  return false;
}


// CHECK CONSTELLATION DISCOVERIES
void checkMatches() {
  activeFact = -1;

  for (int i = 0; i < zodiacStars.length; i++) {

    if (allZodiacConnected(i)) {
      discovered[i] = true;
      activeFact = i;
    }
  }
}


// APPLY ONE STAR CLICK
void applyStarClick(int clicked) {

  if (connected[clicked] || isStarLocked(clicked)) {
    return;
  }

  connected[clicked] = true;

  if (lastClickedStar != -1 &&
    lastClickedStar != clicked &&
    lineCount < lineStart.length) {

    lineStart[lineCount] = lastClickedStar;
    lineEnd[lineCount] = clicked;
    lineCount++;
  }

  lastClickedStar = clicked;

  checkMatches();

  // Stop the connection chain when its constellation is discovered.
  if (isStarLocked(clicked)) {
    lastClickedStar = -1;
  }
}


// RECORD PLAYER ACTION
void recordClick(int clicked) {

  // Remove redo history when a new action is performed.
  if (historyPosition < historyCount) {
    historyCount = historyPosition;
  }

  if (historyCount < clickHistory.length) {
    clickHistory[historyPosition] = clicked;

    historyPosition++;
    historyCount = historyPosition;

    applyStarClick(clicked);
  }
}


// REBUILD GAME STATE AFTER UNDO/REDO
void rebuildGameState() {

  for (int i = 0; i < connected.length; i++) {
    connected[i] = false;
  }

  for (int i = 0; i < discovered.length; i++) {
    discovered[i] = false;
  }

  lineCount = 0;
  lastClickedStar = -1;
  activeFact = -1;

  // Replay all remaining player actions.
  for (int i = 0; i < historyPosition; i++) {
    applyStarClick(clickHistory[i]);
  }
}


// UNDO LAST ACTION
void undoMove() {
  if (historyPosition > 0) {
    historyPosition--;
    rebuildGameState();
  }
}


// REDO LAST UNDONE ACTION
void redoMove() {
  if (historyPosition < historyCount) {
    historyPosition++;
    rebuildGameState();
  }
}


// CLEAR ALL CONNECTIONS
void clearLines() {
  lineCount = 0;
  lastClickedStar = -1;
  activeFact = -1;

  historyCount = 0;
  historyPosition = 0;

  for (int i = 0; i < connected.length; i++) {
    connected[i] = false;
  }

  for (int i = 0; i < discovered.length; i++) {
    discovered[i] = false;
  }
}


// RESET ENTIRE APPLICATION PROGRESS
void resetAll() {
  clearLines();
  selectedGuide = -1;
}


// MOUSE CLICK INTERACTION
void mousePressed() {

  // UNDO BUTTON
  if (mouseX >= 800 && mouseX <= 890 &&
    mouseY >= 490 && mouseY <= 520) {
    undoMove();
    return;
  }

  // REDO BUTTON
  if (mouseX >= 900 && mouseX <= 990 &&
    mouseY >= 490 && mouseY <= 520) {
    redoMove();
    return;
  }

  // MAIN STAR CLICK
  int clicked = findStarAt(mouseX, mouseY);

  if (clicked != -1) {

    // Do not allow clicking an already connected or completed star.
    if (connected[clicked] || isStarLocked(clicked)) {
      return;
    }

    recordClick(clicked);
    return;
  }

  // ZODIAC PREVIEW CARD CLICK
  int count = zodiacNames.length;
  float gap = 12;
  float cardW = (width - 40 - gap * (count - 1)) / count;
  float cardH = 88;
  float cardY = 532;

  for (int i = 0; i < count; i++) {
    float x = 20 + i * (cardW + gap);

    if (mouseX >= x && mouseX <= x + cardW &&
      mouseY >= cardY && mouseY <= cardY + cardH) {

      selectedGuide = i;

      if (discovered[i]) {
        activeFact = i;
      }

      return;
    }
  }
}


// KEYBOARD CONTROLS
void keyPressed() {

  if (key == 'c' || key == 'C') {
    clearLines();
  } else if (key == 'r' || key == 'R') {
    resetAll();
  }
}
