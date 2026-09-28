enum Day { monday, tuesday, wednesday, thursday, friday, saturday, sunday }

String displayName(Day day) {
  return switch (day) {
    Day.monday => 'Monday',
    Day.tuesday => 'Tuesday',
    Day.wednesday => 'Wednesday',
    Day.thursday => 'Thursday',
    Day.friday => 'Friday',
    Day.saturday => 'Saturday',
    Day.sunday => 'Sunday',
  };
}

void main() {
  print(displayName(Day.friday));
}
