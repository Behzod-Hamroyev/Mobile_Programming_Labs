class Repository<T> {
  final List<T> _items = [];

  void add(T item) => _items.add(item);

  List<T> getAll() => _items;
}

void main() {
  final intRepo = Repository<int>();
  intRepo.add(1);
  intRepo.add(2);
  print(intRepo.getAll());

  final stringRepo = Repository<String>();
  stringRepo.add('Behzod');
  print(stringRepo.getAll());
}
