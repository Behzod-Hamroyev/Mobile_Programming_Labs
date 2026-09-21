void main(List<String> arguments) {
	final flags = <String, String>{};

	for (final argument in arguments) {
		if (!argument.startsWith('--') || !argument.contains('=')) {
			print('Invalid flag: $argument');
			continue;
		}

		final separatorIndex = argument.indexOf('=');
		final key = argument.substring(2, separatorIndex);
		final value = argument.substring(separatorIndex + 1);
		flags[key] = value;
	}

	for (final entry in flags.entries) {
		print('${entry.key}: ${entry.value}');
	}
}
//this one is fully AI-generated, couldn't do it myself, but I understand the code and it works fine