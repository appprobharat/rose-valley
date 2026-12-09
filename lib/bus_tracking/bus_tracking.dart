import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:async';

class ParentBusTrackingPage extends StatefulWidget {
  const ParentBusTrackingPage({super.key});

  @override
  State<ParentBusTrackingPage> createState() => _ParentBusTrackingPageState();
}

class _ParentBusTrackingPageState extends State<ParentBusTrackingPage> {
  final MapController mapController = MapController();
  Timer? demoTimer;

  int demoIndex = 0;

  final List<LatLng> demoLocations = [
    LatLng(25.6095, 85.1230), // Patna Junction
    LatLng(25.6105, 85.1260),
    LatLng(25.6115, 85.1290),
    LatLng(25.6125, 85.1320),
    LatLng(25.6135, 85.1350),
    LatLng(25.6145, 85.1380),
    LatLng(25.6155, 85.1410),
    LatLng(25.6165, 85.1440),
    LatLng(25.6175, 85.1470),
    LatLng(25.6185, 85.1500),
    LatLng(25.6195, 85.1530),
    LatLng(25.6205, 85.1560),
    LatLng(25.6215, 85.1590),
    LatLng(25.6225, 85.1620),
  ];

  @override
  void initState() {
    super.initState();

    busLocation = demoLocations.first;
    travelledRoute.add(busLocation);

    startDemoTracking();
  }

  void startDemoTracking() {
    demoTimer?.cancel();

    demoTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!mounted) return;

      if (demoIndex >= demoLocations.length - 1) {
        demoTimer?.cancel();

        setState(() {
          isLive = false;
          lastUpdated = 'Demo journey completed';
        });

        return;
      }

      demoIndex++;

      final newLocation = demoLocations[demoIndex];

      setState(() {
        busLocation = newLocation;
        travelledRoute.add(newLocation);
        currentSpeed = 25 + (demoIndex % 5) * 3;
        eta = '${(demoLocations.length - demoIndex) * 2} min';
        isLive = true;
        lastUpdated = 'Just now';
      });

      mapController.move(newLocation, 15.5);
    });
  }

  @override
  void dispose() {
    demoTimer?.cancel();
    super.dispose();
  }

  // DEMO LOCATION: API se actual bus coordinates set karna hai.
  LatLng busLocation = const LatLng(28.4089, 77.3178);

  final LatLng pickupLocation = LatLng(25.6225, 85.1620);

  // Actual GPS updates aane par route automatically build hoga.
  final List<LatLng> travelledRoute = [];

  double currentSpeed = 0;
  String eta = '--';
  String lastUpdated = 'Waiting for GPS update';
  bool isLive = false;
  bool isLoading = false;

  // Is method ko API/WebSocket se new GPS location milne par call karein.
  void updateBusLocation({
    required double latitude,
    required double longitude,
    required double speed,
    String? estimatedTime,
  }) {
    final newLocation = LatLng(latitude, longitude);

    if (!mounted) return;

    setState(() {
      busLocation = newLocation;
      currentSpeed = speed;
      eta = estimatedTime ?? '--';
      isLive = true;
      lastUpdated = 'Location received';

      // Duplicate coordinates add nahi honge.
      if (travelledRoute.isEmpty ||
          travelledRoute.last.latitude != latitude ||
          travelledRoute.last.longitude != longitude) {
        travelledRoute.add(newLocation);
      }
    });

    // Map ko new bus location par move karein.
    mapController.move(newLocation, 15.5);
  }

  Future<void> refreshLocation() async {
    setState(() => isLoading = true);

    // TODO: Yahan Laravel API se latest bus location fetch karein.
    // API response milne par updateBusLocation() call karein.

    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    setState(() => isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Connect the live tracking API to refresh location.'),
      ),
    );
  }

  void centerOnBus() {
    mapController.move(busLocation, 15.5);
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF1E40AF);
    const background = Color(0xFFF5F7FB);

    return Scaffold(
      backgroundColor: background,
      body: Stack(
        children: [
          // MAP
          FlutterMap(
            mapController: mapController,
            options: MapOptions(initialCenter: busLocation, initialZoom: 15),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.cbfpublicschool.apppro',
              ),

              // Travelled route
              if (travelledRoute.length >= 2)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: travelledRoute,
                      strokeWidth: 5,
                      color: primary,
                      borderStrokeWidth: 1.5,
                      borderColor: Colors.white,
                    ),
                  ],
                ),

              // Bus and pickup markers
              MarkerLayer(
                markers: [
                  Marker(
                    point: busLocation,
                    width: 65,
                    height: 65,
                    child: Container(
                      decoration: BoxDecoration(
                        color: primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: primary.withOpacity(0.3),
                            blurRadius: 12,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.directions_bus_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ),
                  Marker(
                    point: pickupLocation,
                    width: 55,
                    height: 65,
                    child: const Column(
                      children: [
                        Icon(Icons.location_on, color: Colors.red, size: 38),
                        Text(
                          'Pickup',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          // TOP HEADER
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 15,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 48,
                          width: 48,
                          decoration: BoxDecoration(
                            color: primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.person_rounded,
                            color: primary,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Vishal Raj',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Class 6 • Section A',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'BUS 12',
                            style: TextStyle(
                              color: primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // LIVE STATUS
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          height: 9,
                          width: 9,
                          decoration: BoxDecoration(
                            color: isLive ? Colors.green : Colors.orange,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isLive
                                ? 'Bus location is updating'
                                : 'Waiting for bus location',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          lastUpdated,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // MAP CONTROLS
          Positioned(
            top: 190,
            right: 16,
            child: Column(
              children: [
                _mapButton(icon: Icons.my_location_rounded, onTap: centerOnBus),
                const SizedBox(height: 10),
                _mapButton(
                  icon: Icons.refresh_rounded,
                  onTap: refreshLocation,
                  loading: isLoading,
                ),
              ],
            ),
          ),

          // DRAGGABLE BOTTOM SHEET
          DraggableScrollableSheet(
            initialChildSize: 0.43,
            minChildSize: 0.13,
            maxChildSize: 0.78,
            snap: true,
            snapSizes: const [0.13, 0.43, 0.78],
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 15,
                      offset: Offset(0, -3),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  controller: scrollController,
                  physics: const ClampingScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 25),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // DRAG HANDLE
                        Container(
                          height: 5,
                          width: 42,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // ETA SECTION
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Bus Arrival Estimate',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    eta == '--' ? 'Calculating...' : eta,
                                    style: const TextStyle(
                                      fontSize: 25,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF16834A),
                                    ),
                                  ),
                                  const Text(
                                    'At your pickup point',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(13),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF7EF),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Icon(
                                Icons.directions_bus_rounded,
                                color: Color(0xFF16834A),
                                size: 30,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),
                        Divider(color: Colors.grey.shade200),
                        const SizedBox(height: 12),

                        // BUS INFO
                        Row(
                          children: [
                            Expanded(
                              child: _infoItem(
                                Icons.directions_bus_rounded,
                                'Bus Number',
                                'BUS 12',
                              ),
                            ),
                            Expanded(
                              child: _infoItem(
                                Icons.person_outline,
                                'Driver',
                                'Ramesh',
                              ),
                            ),
                            Expanded(
                              child: _infoItem(
                                Icons.speed_rounded,
                                'Speed',
                                '${currentSpeed.toStringAsFixed(0)} km/h',
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        // DRIVER CARD
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F7FB),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const CircleAvatar(
                                backgroundColor: Color(0xFFE1EAFE),
                                child: Icon(
                                  Icons.person,
                                  color: Color(0xFF1E40AF),
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Ramesh Kumar',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                    SizedBox(height: 3),
                                    Text(
                                      'Your Bus Driver',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  showMessage(
                                    'Driver call feature coming soon.',
                                  );
                                },
                                style: IconButton.styleFrom(
                                  backgroundColor: const Color(0xFFE1F5E8),
                                ),
                                icon: const Icon(
                                  Icons.call_rounded,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // TRIP INFORMATION
                        Row(
                          children: [
                            const Icon(
                              Icons.route_rounded,
                              color: Color(0xFF1E40AF),
                              size: 19,
                            ),
                            const SizedBox(width: 7),
                            const Text(
                              'Trip Information',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              isLive ? 'ON ROUTE' : 'NOT CONNECTED',
                              style: TextStyle(
                                color: isLive ? Colors.green : Colors.orange,
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              color: Colors.red,
                              size: 19,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Your Pickup Point',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                            const Text(
                              'Waiting',
                              style: TextStyle(
                                color: Colors.orange,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        // TRACK BUTTON
                        SizedBox(
                          width: double.infinity,
                          height: 49,
                          child: ElevatedButton.icon(
                            onPressed: centerOnBus,
                            icon: const Icon(Icons.my_location_rounded),
                            label: const Text(
                              'Track Bus Live',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E40AF),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(13),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _mapButton({
    required IconData icon,
    required VoidCallback onTap,
    bool loading = false,
  }) {
    return Material(
      color: Colors.white,
      elevation: 4,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: onTap,
        child: SizedBox(
          height: 46,
          width: 46,
          child: Center(
            child: loading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(icon, color: const Color(0xFF1E40AF)),
          ),
        ),
      ),
    );
  }

  Widget _infoItem(IconData icon, String title, String value) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF1E40AF), size: 21),
        const SizedBox(height: 7),
        Text(title, style: const TextStyle(color: Colors.grey, fontSize: 10)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        ),
      ],
    );
  }
}
