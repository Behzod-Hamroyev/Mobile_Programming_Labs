void main() {
  int n = 5;

  int factorial = 1;
  for (int i = 1; i <= n; i++) {
    factorial *= i;
  }
  print('Factorial of $n using for loop: $factorial');

  int factorial2 = 1;
  for (final i in List.generate(n, (index) => index + 1)) {
    factorial2 *= i;
  }
  print('Factorial of $n using for-in loop: $factorial2');
}
