enum Status { active, inactive, pending }

void main() {
  final input = 'active';

  try {
    final status = Status.values.byName(input);
    print('Parsed status: $status');
  } on ArgumentError {
    print('Invalid status: $input');
  }
}
