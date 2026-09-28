Future<String> fetchUserData() async {
  await Future.delayed(const Duration(seconds: 2));
  return 'User: Behzod';
}

void main() async {
  print('Fetching user...');
  final data = await fetchUserData();
  print(data);
}
