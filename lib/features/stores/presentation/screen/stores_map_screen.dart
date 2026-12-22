import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../data/stores_repository.dart';
import '../../application/location_controller.dart';
import '../../domain/store.dart';

class StoresMapScreen extends ConsumerStatefulWidget {
  const StoresMapScreen({super.key});

  @override
  ConsumerState<StoresMapScreen> createState() => _StoresMapScreenState();
}

class _StoresMapScreenState extends ConsumerState<StoresMapScreen> {
  // Demo locations can later be replaced by store data from the API.

  final _mapController = MapController();
  Store? _selectedStore;

  List<_StoreDistance> _rankedStores(LatLng origin, List<Store> stores) {
    const distance = Distance();
    return stores
        .map(
          (s) => _StoreDistance(
            s,
            distance.as(LengthUnit.Meter, origin, s.location) / 1000,
          ),
        )
        .toList()
      ..sort((a, b) => a.kilometers.compareTo(b.kilometers));
  }

  void _selectStore(Store store) {
    setState(() => _selectedStore = store);
    _mapController.move(store.location, 15);
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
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
    final stores = ref.watch(realStoresProvider).value ?? sampleStores;
    final ranked = _rankedStores(origin, stores);
    final userLocation =
        locationState is LocationGranted ? locationState.location : null;
    final nearest = userLocation == null
        ? <Store>{}
        : ranked.take(3).map((item) => item.store).toSet();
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
              if (userLocation != null)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: [
                        userLocation,
                        (_selectedStore ?? ranked.first.store).location,
                      ],
                      strokeWidth: 4,
                      color: const Color(0xFF8065E8),
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  if (userLocation != null)
                    Marker(
                      point: origin,
                      width: 46,
                      height: 46,
                      child: const Icon(
                        Icons.person_pin_circle,
                        color: Colors.blue,
                        size: 42,
                      ),
                    ),
                  for (final item in ranked)
                    Marker(
                      point: item.store.location,
                      width: 54,
                      height: 62,
                      child: GestureDetector(
                        onTap: () => _selectStore(item.store),
                        child: Icon(
                          nearest.contains(item.store)
                              ? Icons.location_on
                              : Icons.location_on_outlined,
                          color: nearest.contains(item.store)
                              ? const Color(0xFF9B83FF)
                              : Colors.white,
                          size: nearest.contains(item.store) ? 50 : 42,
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
          if (userLocation != null)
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
                      child: Text(
                        store.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close details',
                      onPressed: onClose,
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                Text(
                  store.address,
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Text(store.hours),
                const SizedBox(height: 4),
                Text(
                  store.phone,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ),
      );
}
