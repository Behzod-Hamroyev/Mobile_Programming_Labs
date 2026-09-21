void main(List<String> arguments) {
	String? name;
	if (arguments.isNotEmpty) {
		name = arguments.first;
	}

	final String displayName = name ?? 'Guest';

	print('Nullable name: $name');
	print('Name with fallback: $displayName');
}
