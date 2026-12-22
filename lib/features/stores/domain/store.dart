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

// Fictional stores for testing; coordinates are approximate.
const sampleStores = <Store>[
  Store(
    id: 's1',
    name: 'Kart MI Road',
    address: 'MI Road, Jaipur',
    phone: '+91 00000 00001',
    hours: '10 AM - 9 PM',
    location: LatLng(26.9157, 75.8100),
  ),
  Store(
    id: 's2',
    name: 'Kart C-Scheme',
    address: 'C-Scheme, Jaipur',
    phone: '+91 00000 00002',
    hours: '10 AM - 9 PMstores ',
    location: LatLng(26.9090, 75.8000),
  ),
  Store(
    id: 's3',
    name: 'Kart Vaishali Nagar',
    address: 'Vaishali Nagar, Jaipur',
    phone: '+91 00000 00003',
    hours: '10 AM - 10 PM',
    location: LatLng(26.9110, 75.7430),
  ),
  Store(
    id: 's4',
    name: 'Kart Malviya Nagar',
    address: 'Malviya Nagar, Jaipur',
    phone: '+91 00000 00004',
    hours: '10 AM - 9 PM',
    location: LatLng(26.8530, 75.8050),
  ),
  Store(
    id: 's5',
    name: 'Kart Mansarovar',
    address: 'Mansarovar, Jaipur',
    phone: '+91 00000 00005',
    hours: '11 AM - 9 PM',
    location: LatLng(26.8500, 75.7640),
  ),
];
