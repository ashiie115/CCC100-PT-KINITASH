/*
 * Project Title: [Attendance Checker]
 * Group Name: ASHENDANCE
 * Members: [Mendoza, Ashlee Khan P.
 Virtudes, Zyril James C.
 Garcia, David
 Alvia, April Mae S.]
 * Date: December 19, 2026
 * Description: [Interactive attendance checker with MSU-IIT red-and-white theme and scrolling for 40+ students.]
 * How to Use: [Click a student row to cycle Present/Late/Absent. Scroll with mouse wheel, scrollbar, or Up/Down buttons. Press 'R' to reset all to Present.]
 * AI-Use Statement: [With the assistance of AI tools, we used gemini and claude.]
 */

String[] names = {
  "Ash", "Eun", "Dan", "Myke", "Shy", "Ken", "Mae", "Leo", "Joy", "Sam",
  "Ria", "Carl", "Nina", "Paul", "Bea", "Ian", "Zoe", "Marc", "Ivy", "Noel",
  "Kyla", "Seth", "Ara", "Owen", "Lia", "Jules", "Tia", "Gabe", "Mika", "Dean",
  "Celine", "Rico", "Hana", "Vince", "Chloe", "Evan", "Jade", "Troy", "Nora", "Liam"
};
int[] status = new int[names.length]; // 0 = Present, 1 = Late, 2 = Absent

// Layout & Scroll state
int listTop = 112;
int listBottom = 414;
int rowHeight = 40;
int rowGap = 8;
int rowStep = rowHeight + rowGap;

float scrollOffset = 0;     // Current scroll in pixels
float maxScroll = 0;        // Max scrollable distance

// Scrollbar & button bounds
int trackX = 548;
int trackY = 140;
int trackW = 14;
int trackH = 246;
boolean draggingThumb = false;
float dragOffsetY = 0;

// MSU-IIT inspired palette (Red & White + clean neutral slate)
color msuRed       = color(158, 27, 50);
color msuRedDark   = color(112, 16, 33);
color msuRedSoft   = color(252, 238, 241);
color bgCanvas     = color(246, 247, 249);
color cardWhite    = color(255, 255, 255);
color borderLight  = color(218, 222, 228);
color textDark     = color(28, 32, 38);
color textMuted    = color(95, 103, 115);

color presentBg    = color(232, 247, 238);
color presentText  = color(20, 110, 58);
color lateBg       = color(255, 246, 214);
color lateText     = color(148, 98, 0);
color absentBg     = color(253, 228, 232);
color absentText   = color(158, 27, 50);

void setup() {
  size(580, 470);
  textFont(createFont("SansSerif", 16));
  computeScrollBounds();
}

void computeScrollBounds() {
  int totalContentHeight = names.length * rowStep - rowGap;
  int viewportHeight = listBottom - listTop;
  maxScroll = max(0, totalContentHeight - viewportHeight);
  scrollOffset = constrain(scrollOffset, 0, maxScroll);
}

void draw() {
  computeScrollBounds();
  background(bgCanvas);

  drawHeader();
  drawSummaryBar();
  drawStudentViewport();
  drawScrollControls();
  drawFooter();
}

void drawHeader() {
  // Top MSU-IIT red banner
  fill(msuRed);
  noStroke();
  rect(0, 0, width, 64);

  // Subtle gold/white accent line
  fill(255, 255, 255, 220);
  rect(0, 61, width, 3);

  fill(255);
  textSize(20);
  textAlign(LEFT, CENTER);
  text("MSU-IIT  |  ASHENDANCE", 22, 24);

  fill(255, 225, 230);
  textSize(12);
  text("Classroom Attendance Checker  (" + names.length + " students)", 22, 46);
  textAlign(LEFT, BASELINE);
}

void drawSummaryBar() {
  int presentCount = countStatus(0);
  int lateCount    = countStatus(1);
  int absentCount  = countStatus(2);

  fill(cardWhite);
  stroke(borderLight);
  strokeWeight(1);
  rect(20, 74, 516, 30, 6);

  noStroke();
  textSize(13);
  textAlign(LEFT, CENTER);

  fill(presentText);
  text("Present: " + presentCount, 34, 89);

  fill(lateText);
  text("Late: " + lateCount, 155, 89);

  fill(absentText);
  text("Absent: " + absentCount, 265, 89);

  fill(textMuted);
  textSize(12);
  textAlign(RIGHT, CENTER);
  text("Scroll: " + int(scrollOffset) + " / " + int(maxScroll) + " px", 524, 89);
  textAlign(LEFT, BASELINE);
}

void drawStudentViewport() {
  // Viewport container card
  fill(cardWhite);
  stroke(borderLight);
  strokeWeight(1);
  rect(20, listTop - 4, 516, (listBottom - listTop) + 8, 8);

  // Clip drawing strictly to the student list viewport
  clip(21, listTop, 514, listBottom - listTop);

  for (int i = 0; i < names.length; i++) {
    float y = listTop + i * rowStep - scrollOffset;

    // Skip rows completely outside viewport for performance
    if (y + rowHeight < listTop || y > listBottom) continue;

    boolean hovered = (mouseX >= 28 && mouseX <= 528 &&
                       mouseY >= listTop && mouseY <= listBottom &&
                       mouseY >= y && mouseY <= y + rowHeight);

    // Row card background
    if (hovered) {
      fill(msuRedSoft);
      stroke(msuRed);
      strokeWeight(1.2);
    } else {
      fill(252, 253, 254);
      stroke(borderLight);
      strokeWeight(1);
    }
    rect(28, y, 500, rowHeight, 6);

    // Left MSU-IIT red stripe indicator
    noStroke();
    fill(status[i] == 0 ? presentText : (status[i] == 1 ? lateText : msuRed));
    rect(28, y, 5, rowHeight, 6, 0, 0, 6);

    // Student number & name
    fill(textDark);
    textSize(15);
    textAlign(LEFT, CENTER);
    text((i + 1) + ".  " + names[i], 44, y + rowHeight / 2.0);

    // Status pill badge
    color badgeBg = (status[i] == 0) ? presentBg : ((status[i] == 1) ? lateBg : absentBg);
    color badgeFg = (status[i] == 0) ? presentText : ((status[i] == 1) ? lateText : absentText);

    fill(badgeBg);
    noStroke();
    rect(432, y + 8, 84, rowHeight - 16, 12);

    fill(badgeFg);
    textSize(13);
    textAlign(CENTER, CENTER);
    text(getStatusLabel(status[i]), 474, y + rowHeight / 2.0);
  }

  noClip();
  textAlign(LEFT, BASELINE);
}

void drawScrollControls() {
  // Up button
  boolean upHover = (mouseX >= trackX && mouseX <= trackX + trackW && mouseY >= listTop - 4 && mouseY <= listTop + 20);
  fill(upHover ? msuRedDark : msuRed);
  noStroke();
  rect(trackX, listTop - 4, trackW, 24, 4);
  fill(255);
  textAlign(CENTER, CENTER);
  textSize(11);
  text("^", trackX + trackW / 2.0, listTop + 9);

  // Scroll track
  fill(232, 235, 240);
  rect(trackX, trackY, trackW, trackH, 6);

  // Scroll thumb
  float thumbH = trackH;
  float thumbY = trackY;
  if (maxScroll > 0) {
    int totalContentHeight = names.length * rowStep - rowGap;
    int viewportHeight = listBottom - listTop;
    thumbH = max(36, (float(viewportHeight) / totalContentHeight) * trackH);
    thumbY = trackY + (scrollOffset / maxScroll) * (trackH - thumbH);
  }

  boolean thumbHover = (mouseX >= trackX && mouseX <= trackX + trackW && mouseY >= thumbY && mouseY <= thumbY + thumbH);
  fill(draggingThumb || thumbHover ? msuRedDark : msuRed);
  rect(trackX, thumbY, trackW, thumbH, 6);

  // Down button
  int downY = listBottom - 20;
  boolean downHover = (mouseX >= trackX && mouseX <= trackX + trackW && mouseY >= downY && mouseY <= listBottom + 4);
  fill(downHover ? msuRedDark : msuRed);
  rect(trackX, downY, trackW, 24, 4);
  fill(255);
  text("v", trackX + trackW / 2.0, downY + 12);

  textAlign(LEFT, BASELINE);
}

void drawFooter() {
  fill(textMuted);
  textSize(12);
  textAlign(LEFT, CENTER);
  text("Click row to cycle status  |  Mouse wheel / buttons / scrollbar to scroll  |  Press 'R' to reset", 22, 446);
  textAlign(LEFT, BASELINE);
}

int countStatus(int target) {
  int total = 0;
  for (int i = 0; i < status.length; i++) {
    if (status[i] == target) {
      total++;
    }
  }
  return total;
}

String getStatusLabel(int code) {
  if (code == 0)      return "Present";
  else if (code == 1) return "Late";
  else return "Absent";
}

void mouseWheel(MouseEvent event) {
  float e = event.getCount();
  scrollOffset = constrain(scrollOffset + e * 44, 0, maxScroll);
}

void mousePressed() {
  // Check Up button
  if (mouseX >= trackX && mouseX <= trackX + trackW && mouseY >= listTop - 4 && mouseY <= listTop + 20) {
    scrollOffset = constrain(scrollOffset - rowStep * 2, 0, maxScroll);
    return;
  }

  // Check Down button
  int downY = listBottom - 20;
  if (mouseX >= trackX && mouseX <= trackX + trackW && mouseY >= downY && mouseY <= listBottom + 4) {
    scrollOffset = constrain(scrollOffset + rowStep * 2, 0, maxScroll);
    return;
  }

  // Check Scrollbar thumb / track
  float thumbH = trackH;
  float thumbY = trackY;
  if (maxScroll > 0) {
    int totalContentHeight = names.length * rowStep - rowGap;
    int viewportHeight = listBottom - listTop;
    thumbH = max(36, (float(viewportHeight) / totalContentHeight) * trackH);
    thumbY = trackY + (scrollOffset / maxScroll) * (trackH - thumbH);
  }

  if (mouseX >= trackX && mouseX <= trackX + trackW && mouseY >= trackY && mouseY <= trackY + trackH) {
    if (mouseY >= thumbY && mouseY <= thumbY + thumbH) {
      draggingThumb = true;
      dragOffsetY = mouseY - thumbY;
    } else {
      float targetThumbY = constrain(mouseY - thumbH / 2.0, trackY, trackY + trackH - thumbH);
      scrollOffset = ((targetThumbY - trackY) / max(1, (trackH - thumbH))) * maxScroll;
      draggingThumb = true;
      dragOffsetY = thumbH / 2.0;
    }
    return;
  }

  // Check Student rows inside viewport (adjusted for scrollOffset)
  if (mouseX >= 28 && mouseX <= 528 && mouseY >= listTop && mouseY <= listBottom) {
    for (int i = 0; i < names.length; i++) {
      float y = listTop + i * rowStep - scrollOffset;
      if (mouseY >= y && mouseY <= y + rowHeight) {
        if (status[i] < 2) status[i]++;
        else status[i] = 0;
        break;
      }
    }
  }
}

void mouseDragged() {
  if (draggingThumb && maxScroll > 0) {
    int totalContentHeight = names.length * rowStep - rowGap;
    int viewportHeight = listBottom - listTop;
    float thumbH = max(36, (float(viewportHeight) / totalContentHeight) * trackH);
    float newThumbY = constrain(mouseY - dragOffsetY, trackY, trackY + trackH - thumbH);
    scrollOffset = ((newThumbY - trackY) / (trackH - thumbH)) * maxScroll;
  }
}

void mouseReleased() {
  draggingThumb = false;
}

void keyPressed() {
  if (key == 'r' || key == 'R') {
    for (int i = 0; i < status.length; i++) {
      status[i] = 0;
    }
  } else if (keyCode == DOWN) {
    scrollOffset = constrain(scrollOffset + rowStep * 2, 0, maxScroll);
  } else if (keyCode == UP) {
    scrollOffset = constrain(scrollOffset - rowStep * 2, 0, maxScroll);
  }
}
