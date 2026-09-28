final class Config {
  final String environment;
  Config(this.environment);
}

base class Service {
  void run() {
    print('Running service');
  }
}

base class ApiService extends Service {
  @override
  void run() {
    print('Running API service');
  }
}

void main() {
  final service = ApiService();
  service.run();
}
