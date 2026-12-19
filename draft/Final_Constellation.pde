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

int bgStarCount = 130;
float[] bgX = new float[bgStarCount];
float[] bgY = new float[bgStarCount];
float[] bgSize = new float[bgStarCount];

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

void setup() {
  size(1040, 680);
  headerFont = createFont("Georgia Italic", 22);
  bodyFont = createFont("SansSerif", 13);
  makeBgStars();
}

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
  drawStars();
  drawPreviewCards();
  drawFooter();
}

void makeBgStars() {
  for (int i = 0; i < bgStarCount; i++) {
    bgX[i] = random(width);
    bgY[i] = random(515);
    bgSize[i] = random(1.4, 3.5);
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
  for (int i = 0; i < lineCount; i++) {
    int a = lineStart[i];
    int b = lineEnd[i];
    line(starX[a], starY[a], starX[b], starY[b]);
  }
}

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

void drawFooter() {
  noStroke();
  fill(180, 200, 235);
  textFont(bodyFont);
  textSize(12);
  text(helpText, 20, height - 16);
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

void checkMatches() {
  activeFact = -1;
  for (int i = 0; i < zodiacStars.length; i++) {
    if (allZodiacConnected(i)) {
      discovered[i] = true;
      activeFact = i;
    }
  }
}
void clearLines() {
  lineCount = 0;
  lastClickedStar = -1;
  activeFact = -1;
  for (int i = 0; i < connected.length; i++) {
    connected[i] = false;
  }
}
void resetAll() {
  clearLines();
  selectedGuide = -1;
  for (int i = 0; i < discovered.length; i++) {
    discovered[i] = false;
  }
}

void mousePressed() {
  int clicked = findStarAt(mouseX, mouseY);
  if (clicked != -1) {
    connected[clicked] = true;
    if (lastClickedStar != -1 && lastClickedStar != clicked && lineCount < lineStart.length) {
      lineStart[lineCount] = lastClickedStar;
      lineEnd[lineCount] = clicked;
      lineCount++;
    }
    lastClickedStar = clicked;
    checkMatches();
    return;
  }

  int count = zodiacNames.length;
  float gap = 12;
  float cardW = (width - 40 - gap * (count - 1)) / count;
  float cardH = 88;
  float cardY = 532;

  for (int i = 0; i < count; i++) {
    float x = 20 + i * (cardW + gap);
    if (mouseX >= x && mouseX <= x + cardW && mouseY >= cardY && mouseY <= cardY + cardH) {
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
