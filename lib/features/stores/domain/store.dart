import 'package:latlong2/latlong.dart';

class Store {
  const Store({
    required this.id,
    required this.name,
    required this.address,
    required this.phone,
    required this.location,
    required this.hours,
  });

  final String id;
  final String name;
  final String address;
  final String phone;
  final LatLng location;
  final String hours;
}
