void main(List<String> arguments) {
	if (arguments.isNotEmpty) {
		print('Number of arguments passed: ${arguments.length}');
	}
  else {
    print('No command line arguments passed.');
  }
}
