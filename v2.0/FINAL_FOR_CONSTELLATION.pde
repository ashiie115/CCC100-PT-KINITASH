/*
 * Project Title: [Attendance Checker]
 * Group Name: ASHENDANCE
 * Members: [Mendoza, Ashlee Khan P]
 * Date: December 19, 2026
 * Description: [Interactive attendance checker for all students.]
 * How to Use: [The user will just check the attendance of those present, late, and absent.]
 * AI-Use Statement: [With the assistance of AI tools, we used gemini and claude.]
 */

String[] names = {"Ash", "Eun", "Dan", "Myke", "Shy", "Ken"};
int[] status   = {0, 0, 0, 0, 0, 0};   // 0 = Present, 1 = Late, 2 = Absent

void setup() {
  size(540, 460);                      
  textSize(18);
}

void draw() {
  background(240, 244, 248);          

//Title ni
  fill(20);
  textSize(25);
  text("Classroom Attendance Checker", 60, 40);

  int presentCount = countStatus(0);
  int lateCount    = countStatus(1);
  int absentCount  = countStatus(2);

  textSize(15);
  fill(50);
  text("Present: " + presentCount + "   Late: " + lateCount + "   Absent: " + absentCount, 30, 72);

  for (int i = 0; i < names.length; i++) {
    int y = 95 + i * 50;               

    if (status[i] == 0)      fill(190, 240, 200);
    else if (status[i] == 1) fill(255, 235, 160); 
    else fill(250, 190, 190);  

    rect(30, y, 480, 40, 6);

    fill(20);
    textSize(17);
    text((i + 1) + ". " + names[i], 45, y + 26);
    text(getStatusLabel(status[i]), 410, y + 26);
  }

  // 4. On-screen instructions
  fill(100);
  textSize(13);
  text("Click a student to change status | Press 'R' to reset all to Present", 30, 430);
}

// --- Custom Function 1: Counts how many students have a given status ---
int countStatus(int target) {
  int total = 0;
  for (int i = 0; i < status.length; i++) {
    if (status[i] == target) {
      total++;
    }
  }
  return total;
}

// --- Custom Function 2: Converts status number into a word ---
String getStatusLabel(int code) {
  if (code == 0)      return "Present";
  else if (code == 1) return "Late";
  else                return "Absent";
}

// --- Input 1: Mouse Click cycles status (0 -> 1 -> 2 -> 0) ---
void mousePressed() {
  for (int i = 0; i < names.length; i++) {
    int y = 95 + i * 50;
    if (mouseX >= 30 && mouseX <= 510 && mouseY >= y && mouseY <= y + 40) {
      if (status[i] < 2) status[i]++;
      else               status[i] = 0;
    }
  }
}

// --- Input 2: Keyboard 'R' resets everyone back to Present (0) ---
void keyPressed() {
  if (key == 'r' || key == 'R') {
    for (int i = 0; i < status.length; i++) {
      status[i] = 0;
    }
  }
}
