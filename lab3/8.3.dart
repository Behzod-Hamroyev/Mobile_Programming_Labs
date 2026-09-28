class Vehicle {
  final String brand;
  Vehicle(this.brand);
}

class ElectricCar extends Vehicle {
  final int batteryCapacity;
  ElectricCar(super.brand, this.batteryCapacity);
}

void main() {
  final car = ElectricCar('Tesla', 75);
  print('${car.brand} with ${car.batteryCapacity} kWh battery');
}
