class AppConfig {
  AppConfig._internal();

  static final AppConfig _instance = AppConfig._internal();

  factory AppConfig() {
    return _instance;
  }
}

void main() {
  final config1 = AppConfig();
  final config2 = AppConfig();
  print(identical(config1, config2));
}
