void main() {
  int target = 7;
  List<int> guesses = [3, 5, 7, 9];
  int index = 0;

  while (true) {
    int guess = guesses[index];
    print('Guess: $guess');

    if (guess == target) {
      print('Correct! The number was $target');
      break;
    }

    index++;
  }
}
