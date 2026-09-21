String buildGreeting(String name, [String prefix = 'Mr.', String suffix = '']) {
  return '$prefix $name $suffix'.trim();
}

void main() {
  print(buildGreeting('Behzod'));
  print(buildGreeting('Behzod', 'Dr.'));
  print(buildGreeting('Behzod', 'Dr.', 'Jr.'));
}
