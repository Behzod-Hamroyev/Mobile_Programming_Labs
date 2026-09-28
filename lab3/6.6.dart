class Coordinates {
  final double latitude;
  final double longitude;

  const Coordinates(this.latitude, this.longitude);
}

void main() {
  const location = Coordinates(41.2995, 69.2401);
  print('${location.latitude}, ${location.longitude}');
}
