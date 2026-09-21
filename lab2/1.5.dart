void main(List<String> arguments) {
	if (arguments.isNotEmpty) {
    if (arguments.length == 2) {
      print("Okay");
    }
    else {
      print('Number of arguments is ${arguments.length}. Please provide exactly 2 arguments.');
    }
	}
  else {
    print('No command line arguments passed.');
  }
}
