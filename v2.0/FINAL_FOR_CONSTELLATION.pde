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
  // ARIES: curved ram horns and head
  135, 165, 225, 255,
  // TAURUS: horns, head, and lower face
  365, 405, 465, 515, 545,
  // GEMINI: two upright twins
  635, 655, 675, 735, 755, 775,
  // CANCER: claws, shell, and legs
  145, 185, 225, 265, 305,
  // LEO: head, back, body, and tail
  395, 435, 475, 515, 535, 495,
  // SCORPIO: pincers at left, body across, raised tail at right
  655, 700, 745, 790, 835, 875
};

float[] starY = {
  205, 170, 170, 205,
  180, 215, 215, 180, 255,
  165, 215, 265, 265, 215, 165,
  385, 365, 385, 425, 455,
  405, 365, 355, 385, 425, 450,
  415, 390, 405, 415, 375, 335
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
  {4, 5, 6, 6},
  {9, 10, 11, 12, 13, 14, 10},
  {15, 16, 17, 18},
  {20, 21, 22, 23, 24},
  {26, 27, 28, 29, 30}
};

int[][] lineB = {
  {1, 2, 3},
  {5, 6, 7, 8},
  {10, 11, 12, 13, 14, 9, 13},
  {16, 17, 18, 19},
  {21, 22, 23, 24, 25},
  {27, 28, 29, 30, 31}
};

boolean[] discovered = new boolean[zodiacNames.length];
int activeFact = -1;
int selectedGuide = -1;
int hoveredStar = -1;

PFont headerFont;
PFont bodyFont;

int[] clickHistory = new int[300];
int historyCount = 0;
int historyPosition = 0;

void setup() {
  size(1040, 680);
  headerFont = createFont("Alex Brush", 22);
  bodyFont = createFont("SansSerif", 13);
  makeBgStars();
}
// MAO NI ANG MAIN DRAW LOOP PRA DILI NA MAG ERROR AFTERWARDS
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

  // Ipakita ang animals after sa connections like na discover.
  for (int i = 0; i < discovered.length; i++) {
    if (discovered[i]) {
      drawRealForm(i);
    }
  }

  drawStars();
  drawPreviewCards();
  drawFooter();
}

void makeBgStars() {
  for (int i = 0; i < bgStarCount; i++) {
    bgX[i] = random(width);
    bgY[i] = random(515);
    bgSize[i] = random(1.4, 3.5);
    bgSpeed[i] = random(0.2, 0.8);
  }
}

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

void drawSelectedGuide(int idx) {
  stroke(175, 215, 255, 75);
  strokeWeight(2);

  for (int i = 0; i < lineA[idx].length; i++) {
    int a = lineA[idx][i];
    int b = lineB[idx][i];

    line(starX[a], starY[a], starX[b], starY[b]);
  }
}

void drawPlayerLines() {
  stroke(160, 215, 255);
  strokeWeight(3);

  //Draw lng ang connection nga wapa na complete
  for (int i = 0; i < lineCount; i++) {
    int a = lineStart[i];
    int b = lineEnd[i];

    if (!belongsToDiscoveredZodiac(a) &&
        !belongsToDiscoveredZodiac(b)) {
      line(starX[a], starY[a], starX[b], starY[b]);
    }
  }
  //After ma finish og connect sa constellation ma draw ang correct niya
  stroke(255, 218, 145);
  strokeWeight(3);

  for (int z = 0; z < discovered.length; z++) {
    if (discovered[z]) {
      for (int i = 0; i < lineA[z].length; i++) {
        int a = lineA[z][i];
        int b = lineB[z][i];

        line(starX[a], starY[a], starX[b], starY[b]);
      }
    }
  }
}
//Check lng if na discover naba ni nga star
boolean belongsToDiscoveredZodiac(int star) {
  for (int z = 0; z < discovered.length; z++) {
    if (discovered[z]) {
      int[] list = zodiacStars[z];

      for (int i = 0; i < list.length; i++) {
        if (list[i] == star) {
          return true;
        }
      }
    }
  }

  return false;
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

  float x = minX - 18;
  float y = minY - 18;
  float w = max(maxX - minX + 36, 1);
  float h = max(maxY - minY + 36, 1);

  pushStyle();
  noFill();
  stroke(255, 218, 145, 205);
  strokeWeight(2.2);
  strokeJoin(ROUND);
  strokeCap(ROUND);

  if (idx == 0) {
    // ARIES: curled horns lead into a ram's face.
    drawFormPath(x,y,w,h,new float[] {
      0.50,0.48, 0.38,0.40, 0.25,0.28, 0.12,0.12,
      0.08,0.30, 0.20,0.48, 0.35,0.54,
      0.50,0.82, 0.65,0.54, 0.80,0.48,
      0.92,0.30, 0.88,0.12, 0.75,0.28,
      0.62,0.40, 0.50,0.48
    });
    drawFormLine(x,y,w,h,0.40,0.62,0.46,0.65);
    drawFormLine(x,y,w,h,0.54,0.65,0.60,0.62);
  } else if (idx == 1) {
    // TAURUS: wide horns, ears, and a strong bull face.
    drawFormPath(x,y,w,h,new float[] {
      0.50,0.42, 0.34,0.32, 0.20,0.10, 0.08,0.08,
      0.14,0.38, 0.30,0.48, 0.38,0.72,
      0.50,0.92, 0.62,0.72, 0.70,0.48,
      0.86,0.38, 0.92,0.08, 0.80,0.10,
      0.66,0.32, 0.50,0.42
    });
    drawFormLine(x,y,w,h,0.34,0.54,0.44,0.58);
    drawFormLine(x,y,w,h,0.56,0.58,0.66,0.54);
    drawFormLine(x,y,w,h,0.43,0.76,0.57,0.76);
  } else if (idx == 2) {
    // GEMINI: two upright twins with linked arms and long legs.
    drawFormPath(x,y,w,h,new float[] {
      0.18,0.26, 0.18,0.10, 0.30,0.04, 0.42,0.10,
      0.42,0.26, 0.34,0.36, 0.30,0.58,
      0.20,0.94, 0.38,0.94, 0.44,0.60, 0.48,0.42
    });
    drawFormPath(x,y,w,h,new float[] {
      0.52,0.42, 0.56,0.26, 0.56,0.10, 0.68,0.04,
      0.80,0.10, 0.80,0.26, 0.72,0.36,
      0.68,0.58, 0.62,0.94, 0.80,0.94,
      0.78,0.58, 0.74,0.36
    });
    drawFormLine(x,y,w,h,0.34,0.48,0.66,0.48);
  } else if (idx == 3) {
    // CANCER: broad shell, two claws, and four legs.
    drawFormPath(x,y,w,h,new float[] {
      0.28,0.38, 0.36,0.20, 0.50,0.14, 0.64,0.20,
      0.72,0.38, 0.68,0.62, 0.50,0.76,
      0.32,0.62, 0.28,0.38
    });
    drawFormPath(x,y,w,h,new float[] {
      0.30,0.40, 0.16,0.28, 0.06,0.12,
      0.18,0.08, 0.30,0.24
    });
    drawFormPath(x,y,w,h,new float[] {
      0.70,0.40, 0.84,0.28, 0.94,0.12,
      0.82,0.08, 0.70,0.24
    });
    drawFormLine(x,y,w,h,0.34,0.62,0.18,0.86);
    drawFormLine(x,y,w,h,0.44,0.70,0.38,0.98);
    drawFormLine(x,y,w,h,0.56,0.70,0.62,0.98);
    drawFormLine(x,y,w,h,0.66,0.62,0.82,0.86);
  } else if (idx == 4) {
    // LEO: mane and face at the front, long body and curved tail.
    drawFormPath(x,y,w,h,new float[] {
      0.18,0.40, 0.10,0.22, 0.24,0.08, 0.38,0.12,
      0.50,0.02, 0.64,0.12, 0.80,0.08,
      0.92,0.24, 0.84,0.44, 0.72,0.56,
      0.52,0.62, 0.32,0.58, 0.18,0.40
    });
    drawFormPath(x,y,w,h,new float[] {
      0.34,0.30, 0.42,0.22, 0.58,0.22,
      0.66,0.32, 0.62,0.48, 0.50,0.54,
      0.38,0.48, 0.34,0.30
    });
    drawFormLine(x,y,w,h,0.32,0.60,0.26,0.88);
    drawFormLine(x,y,w,h,0.44,0.62,0.42,0.92);
    drawFormLine(x,y,w,h,0.62,0.60,0.66,0.90);
    drawFormLine(x,y,w,h,0.72,0.56,0.82,0.82);
    drawFormPath(x,y,w,h,new float[] {
      0.78,0.60, 0.92,0.72, 0.98,0.56, 0.94,0.46
    });
  } else if (idx == 5) {
    // SCORPIO: horizontal scorpion, pincers on the left and raised stinger on the right.
    // Upper pincer
    drawFormPath(x,y,w,h,new float[] {
      0.27,0.48, 0.16,0.30, 0.05,0.18,
      0.10,0.08, 0.24,0.20, 0.34,0.42
    });
    // Lower pincer
    drawFormPath(x,y,w,h,new float[] {
      0.27,0.54, 0.16,0.72, 0.05,0.84,
      0.10,0.94, 0.24,0.82, 0.34,0.60
    });
    // Long segmented body
    drawFormPath(x,y,w,h,new float[] {
      0.28,0.42, 0.40,0.34, 0.54,0.34,
      0.68,0.40, 0.72,0.54, 0.68,0.68,
      0.54,0.74, 0.40,0.70, 0.28,0.62,
      0.28,0.42
    });
    drawFormLine(x,y,w,h,0.40,0.36,0.40,0.68);
    drawFormLine(x,y,w,h,0.53,0.35,0.53,0.72);
    drawFormLine(x,y,w,h,0.65,0.40,0.65,0.68);
    // Legs beneath the body
    drawFormLine(x,y,w,h,0.38,0.66,0.30,0.90);
    drawFormLine(x,y,w,h,0.48,0.72,0.45,0.98);
    drawFormLine(x,y,w,h,0.58,0.72,0.63,0.96);
    drawFormLine(x,y,w,h,0.67,0.64,0.78,0.86);
    // Curved tail rising over the right side
    drawFormPath(x,y,w,h,new float[] {
      0.68,0.44, 0.78,0.34, 0.86,0.22,
      0.90,0.08, 0.84,0.02
    });
    // Stinger tip
    drawFormLine(x,y,w,h,0.84,0.02,0.98,0.00);
  }

  popStyle();
}

void drawFormPath(float x, float y, float w, float h, float[] points) {
  beginShape();
  for (int i = 0; i < points.length; i += 2) {
    vertex(x + points[i] * w, y + points[i + 1] * h);
  }
  endShape();
}

void drawFormLine(float x, float y, float w, float h,
                  float x1, float y1, float x2, float y2) {
  line(x + x1 * w, y + y1 * h, x + x2 * w, y + y2 * h);
}

int findStarAt(float mx, float my) {
  for (int i = 0; i < starX.length; i++) {
    if (dist(mx, my, starX[i], starY[i]) < 18) {
      return i;
    }
  }

  return -1;
}

int countDiscovered() {
  int total = 0;

  for (int i = 0; i < discovered.length; i++) {
    if (discovered[i]) {
      total++;
    }
  }

  return total;
}

boolean allZodiacConnected(int idx) {
  int[] list = zodiacStars[idx];

  for (int i = 0; i < list.length; i++) {
    if (!connected[list[i]]) {
      return false;
    }
  }

  return true;
}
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

void checkMatches() {
  activeFact = -1;

  for (int i = 0; i < zodiacStars.length; i++) {

    if (allZodiacConnected(i)) {
      discovered[i] = true;
      activeFact = i;
    }
  }
}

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
  if (isStarLocked(clicked)) {
    lastClickedStar = -1;
  }
}

void recordClick(int clicked) {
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

  for (int i = 0; i < historyPosition; i++) {
    applyStarClick(clickHistory[i]);
  }
}

void undoMove() {
  if (historyPosition > 0) {
    historyPosition--;
    rebuildGameState();
  }
}

void redoMove() {
  if (historyPosition < historyCount) {
    historyPosition++;
    rebuildGameState();
  }
}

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

void resetAll() {
  clearLines();
  selectedGuide = -1;
}

void mousePressed() {

  // UNDO BUTTON
  if (mouseX >= 800 && mouseX <= 890 &&
      mouseY >= 490 && mouseY <= 520) {
    undoMove();
    return;
  }

  if (mouseX >= 900 && mouseX <= 990 &&
      mouseY >= 490 && mouseY <= 520) {
    redoMove();
    return;
  }

  int clicked = findStarAt(mouseX, mouseY);

  if (clicked != -1) {

    if (connected[clicked] || isStarLocked(clicked)) {
      return;
    }

    recordClick(clicked);
    return;
  }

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

void keyPressed() {

  if (key == 'c' || key == 'C') {
    clearLines();

  } else if (key == 'r' || key == 'R') {
    resetAll();
  }
}
