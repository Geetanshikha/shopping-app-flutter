import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../application/location_controller.dart';
import '../../domain/store.dart';

class StoresMapScreen extends ConsumerStatefulWidget {
  const StoresMapScreen({super.key});

  @override
  ConsumerState<StoresMapScreen> createState() => _StoresMapScreenState();
}

class _StoresMapScreenState extends ConsumerState<StoresMapScreen> {
  // Demo locations can later be replaced by store data from the API.
  static const _stores = [
    Store(
      id: 'mg-road',
      name: 'Kart MG Road',
      address: '24 MG Road, Bengaluru',
      phone: '+91 80 4012 2200',
      location: LatLng(12.9758, 77.6055),
      hours: 'Open today · 9:00 AM – 10:00 PM',
    ),
    Store(
      id: 'indiranagar',
      name: 'Kart Indiranagar',
      address: '100 Feet Road, Indiranagar',
      phone: '+91 80 4123 7811',
      location: LatLng(12.9784, 77.6408),
      hours: 'Open today · 9:00 AM – 9:30 PM',
    ),
    Store(
      id: 'koramangala',
      name: 'Kart Koramangala',
      address: '5th Block, Koramangala',
      phone: '+91 80 4987 1133',
      location: LatLng(12.9352, 77.6245),
      hours: 'Open today · 10:00 AM – 9:00 PM',
    ),
    Store(
      id: 'malleshwaram',
      name: 'Kart Malleshwaram',
      address: 'Sampige Road, Malleshwaram',
      phone: '+91 80 4234 9090',
      location: LatLng(13.0035, 77.5702),
      hours: 'Open today · 9:30 AM – 9:00 PM',
    ),
  ];

  final _mapController = MapController();
  Store? _selectedStore;

  List<_StoreDistance> _rankedStores(LatLng origin) {
    final distance = const Distance();
    return _stores
        .map((store) => _StoreDistance(
              store,
              distance.as(LengthUnit.Kilometer, origin, store.location),
            ))
        .toList()
      ..sort((a, b) => a.kilometers.compareTo(b.kilometers));
  }

  void _selectStore(Store store) {
    setState(() => _selectedStore = store);
    _mapController.move(store.location, 15);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<LocationState>>(
      locationControllerProvider,
      (previous, next) {
        final location = next.value;
        if (location is LocationGranted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _mapController.move(location.location, 13.5);
          });
        }
      },
    );
    final locationValue = ref.watch(locationControllerProvider);
    final locationState = switch (locationValue) {
      AsyncData<LocationState>(:final value) => value,
      _ => null,
    };
    final origin = locationState?.mapCenter ?? defaultJaipurLocation;
    final ranked = _rankedStores(origin);
    final isLoadingLocation =
        locationValue.isLoading || locationState is LocationLoading;
    final locationMessage = switch (locationState) {
      LocationPermissionDenied() =>
        'Location permission is denied. Allow location access, then tap retry.',
      LocationPermissionDeniedForever() =>
        'Location permission is permanently denied. Open app settings to allow it.',
      LocationServiceDisabled() =>
        'Location services are disabled. Turn on GPS, then tap retry.',
      LocationError(:final message) => 'Unable to read location: $message',
      _ => null,
    };
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby stores'),
        actions: [
          IconButton(
            tooltip: 'Use my location',
            onPressed: isLoadingLocation
                ? null
                : () => ref.read(locationControllerProvider.notifier).retry(),
            icon: isLoadingLocation
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: origin,
              initialZoom: 12.5,
              onTap: (_, __) => setState(() => _selectedStore = null),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.kart.shopping',
              ),
              PolylineLayer(
                polylines: [
                  for (final item in ranked.take(3))
                    Polyline(
                      points: [origin, item.store.location],
                      strokeWidth: item == ranked.first ? 4 : 2,
                      color: item == ranked.first
                          ? const Color(0xFF8065E8)
                          : Colors.white38,
                    ),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: origin,
                    width: 46,
                    height: 46,
                    child: const Icon(Icons.person_pin_circle,
                        color: Colors.blue, size: 42),
                  ),
                  for (final item in ranked)
                    Marker(
                      point: item.store.location,
                      width: 54,
                      height: 62,
                      child: GestureDetector(
                        onTap: () => _selectStore(item.store),
                        child: Icon(
                          item == ranked.first
                              ? Icons.location_on
                              : Icons.location_on_outlined,
                          color: item == ranked.first
                              ? const Color(0xFF9B83FF)
                              : Colors.white,
                          size: item == ranked.first ? 50 : 42,
                        ),
                      ),
                    ),
                ],
              ),
              SimpleAttributionLayer.singleLink(
                text: 'OpenStreetMap contributors',
              ),
            ],
          ),
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.near_me, color: Color(0xFF9B83FF)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Nearest store: ${ranked.first.store.name}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text('${ranked.first.kilometers.toStringAsFixed(1)} km'),
                  ],
                ),
              ),
            ),
          ),
          if (locationMessage != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: _selectedStore == null ? 24 : 190,
              child: Card(
                color: const Color(0xFF292331),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                  child: Row(
                    children: [
                      Expanded(child: Text(locationMessage)),
                      TextButton(
                        onPressed: isLoadingLocation
                            ? null
                            : () => ref
                                .read(locationControllerProvider.notifier)
                                .retry(),
                        child: const Text('Retry'),
                      ),
                      if (locationState is LocationPermissionDeniedForever)
                        TextButton(
                          onPressed: () => ref
                              .read(locationControllerProvider.notifier)
                              .openAppSettings(),
                          child: const Text('Settings'),
                        ),
                      if (locationState is LocationServiceDisabled)
                        TextButton(
                          onPressed: () => ref
                              .read(locationControllerProvider.notifier)
                              .openLocationSettings(),
                          child: const Text('Location settings'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          if (_selectedStore != null)
            _StoreDetailsCard(
              store: _selectedStore!,
              onClose: () => setState(() => _selectedStore = null),
            ),
        ],
      ),
    );
  }
}

class _StoreDistance {
  const _StoreDistance(this.store, this.kilometers);
  final Store store;
  final double kilometers;
}

class _StoreDetailsCard extends StatelessWidget {
  const _StoreDetailsCard({required this.store, required this.onClose});
  final Store store;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Positioned(
        left: 12,
        right: 12,
        bottom: 12,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(store.name,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    IconButton(
                      tooltip: 'Close details',
                      onPressed: onClose,
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                Text(store.address,
                    style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 8),
                Text(store.hours),
                const SizedBox(height: 4),
                Text(store.phone,
                    style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),
        ),
      );
}
