void main(List<String> arguments) {
	if (arguments.isNotEmpty) {
    //used AI for this part
		final numbers = arguments.map(double.parse).toList();
		final sum = numbers.reduce((first, second) => first + second);
		final average = sum / numbers.length;
		print('Arithmetic average: $average');
	}
  else {
    print('No command line arguments passed.');
  }
}
