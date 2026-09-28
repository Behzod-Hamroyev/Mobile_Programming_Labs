enum Priority {
  low(level: 1),
  medium(level: 2),
  high(level: 3);

  final int level;
  const Priority({required this.level});

  static Priority? fromLevel(int level) {
    for (final priority in Priority.values) {
      if (priority.level == level) return priority;
    }
    return null;
  }

  static T highest<T extends Enum>(List<T> values) => values.last;
}

void main() {
  print(Priority.fromLevel(2));
  print(Priority.highest(Priority.values));
}
