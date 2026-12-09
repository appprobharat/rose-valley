import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import 'package:rose_valley/api_service.dart';
import 'package:rose_valley/driver/driver_sidebar.dart';
import 'package:rose_valley/driver/students.dart';
import 'package:rose_valley/driver/route_detail.dart';

class DriverDashboard extends StatefulWidget {
  const DriverDashboard({super.key});

  @override
  State<DriverDashboard> createState() => _DriverDashboardState();
}

class _DriverDashboardState extends State<DriverDashboard> {
  bool tripStarted = false;
  bool gpsEnabled = false;
  bool isStartingTrip = false;

  double currentSpeed = 0;
  Position? currentPosition;

  StreamSubscription<Position>? positionSubscription;

  // Temporary demo values. Replace with API data later.
  int pickedStudents = 32;
  int totalStudents = 42;

  static const Color bgColor = Color(0xffF4F7FC);
  static const Color textColor = Color(0xff172B4D);
  static const Color mutedColor = Color(0xff718096);
  static const Color greenColor = Color(0xff16A36A);

  @override
  void dispose() {
    positionSubscription?.cancel();
    super.dispose();
  }

  // --------------------------------------------------
  // LOCATION PERMISSION
  // --------------------------------------------------

  Future<bool> _checkLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      if (!mounted) return false;

      _showMessage("Please turn on your GPS.");
      await Geolocator.openLocationSettings();
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      if (mounted) {
        _showMessage("Location permission is required to start the trip.");
      }
      return false;
    }

    if (permission == LocationPermission.deniedForever) {
      if (!mounted) return false;

      final openSettings = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text("Location Permission"),
          content: const Text(
            "Please allow location permission from app settings to start bus tracking.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text("Open Settings"),
            ),
          ],
        ),
      );

      if (openSettings == true) {
        await Geolocator.openAppSettings();
      }

      return false;
    }

    return true;
  }

  // --------------------------------------------------
  // START LOCATION TRACKING
  // --------------------------------------------------

  Future<void> _startLocationTracking() async {
    await positionSubscription?.cancel();

    positionSubscription =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 10,
          ),
        ).listen(
          (Position position) {
            if (!mounted) return;

            setState(() {
              currentPosition = position;
              currentSpeed = (position.speed * 3.6).clamp(0, 200).toDouble();
              gpsEnabled = true;
            });

            debugPrint("Driver Latitude: ${position.latitude}");
            debugPrint("Driver Longitude: ${position.longitude}");
            debugPrint("Driver Speed: $currentSpeed km/h");

            // TODO: Send latitude and longitude to Laravel API.
          },
          onError: (error) {
            debugPrint("GPS Stream Error: $error");

            if (mounted) {
              setState(() {
                gpsEnabled = false;
              });
            }
          },
        );
  }

  // --------------------------------------------------
  // START TRIP
  // --------------------------------------------------

  Future<void> _startTrip() async {
    if (isStartingTrip || tripStarted) return;

    setState(() => isStartingTrip = true);

    try {
      final permissionGranted = await _checkLocationPermission();

      if (!permissionGranted) return;

      await _startLocationTracking();

      if (!mounted) return;

      setState(() {
        tripStarted = true;
        gpsEnabled = false;
        currentSpeed = 0;
      });

      _showMessage("Trip started. GPS tracking is active.");
    } catch (e) {
      debugPrint("Start Trip Error: $e");

      if (mounted) {
        _showMessage("Unable to start trip. Please try again.");
      }
    } finally {
      if (mounted) {
        setState(() => isStartingTrip = false);
      }
    }
  }

  // --------------------------------------------------
  // END TRIP
  // --------------------------------------------------

  Future<void> _endTrip() async {
    await positionSubscription?.cancel();
    positionSubscription = null;

    if (!mounted) return;

    setState(() {
      tripStarted = false;
      gpsEnabled = false;
      currentSpeed = 0;
      currentPosition = null;
    });

    _showMessage("Trip ended. GPS tracking stopped.");
  }

  Future<void> _confirmEndTrip() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text("End Trip?"),
        content: const Text(
          "Are you sure you want to end this trip? Bus location tracking will stop.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("Continue Trip"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("End Trip"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _endTrip();
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _openStudents() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => StudentsPage()));
  }

  void _openRoute() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RouteDetailsPage()),
    );
  }

  // --------------------------------------------------
  // MAIN UI
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final remainingStudents = totalStudents - pickedStudents;
    final progress = totalStudents == 0
        ? 0.0
        : (pickedStudents / totalStudents).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: bgColor,
      drawer: const DriverSidebar(),

      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Driver Dashboard",
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 2),
            Text(
              "Manage your daily trip",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
        children: [
          // DRIVER PROFILE
          _buildDriverHeader(),

          const SizedBox(height: 14),

          // STATUS
          Row(
            children: [
              Expanded(
                child: _buildStatusCard(
                  icon: Icons.gps_fixed_rounded,
                  title: "GPS STATUS",
                  value: !tripStarted
                      ? "Standby"
                      : gpsEnabled
                      ? "Connected"
                      : "Searching",
                  color: !tripStarted
                      ? Colors.orange
                      : gpsEnabled
                      ? greenColor
                      : Colors.orange,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _buildStatusCard(
                  icon: Icons.speed_rounded,
                  title: "SPEED",
                  value: "${currentSpeed.toStringAsFixed(0)} km/h",
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: _buildStatusCard(
                  icon: Icons.groups_rounded,
                  title: "STUDENTS",
                  value: "$totalStudents",
                  color: const Color(0xff8B5CF6),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ROUTE CARD
          _buildRouteCard(),

          const SizedBox(height: 14),

          // QUICK ACTIONS
          _buildSectionHeading("Quick Actions", "Easy access"),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: Icons.groups_rounded,
                  title: "Students",
                  subtitle: "View & pickup",
                  color: const Color(0xff2563EB),
                  onTap: _openStudents,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.route_rounded,
                  title: "Route Details",
                  subtitle: "Stops & timing",
                  color: const Color(0xff0D9488),
                  onTap: _openRoute,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // PICKUP PROGRESS
          _buildPickupCard(
            progress: progress,
            remainingStudents: remainingStudents,
          ),

          const SizedBox(height: 14),

          // GPS INFORMATION
          _buildGpsInfoCard(),

          const SizedBox(height: 10),
        ],
      ),

      // FIXED START / END BUTTON
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.07),
                blurRadius: 14,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SizedBox(
            height: 55,
            child: ElevatedButton(
              onPressed: isStartingTrip
                  ? null
                  : tripStarted
                  ? _confirmEndTrip
                  : _startTrip,
              style: ElevatedButton.styleFrom(
                backgroundColor: tripStarted
                    ? const Color(0xffDC3545)
                    : AppColors.primary,
                disabledBackgroundColor: Colors.grey.shade400,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isStartingTrip) ...[
                    const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "STARTING TRIP...",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ] else ...[
                    Icon(
                      tripStarted
                          ? Icons.stop_circle_rounded
                          : Icons.play_circle_fill_rounded,
                      size: 25,
                    ),
                    const SizedBox(width: 9),
                    Text(
                      tripStarted ? "END TRIP" : "START TRIP",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // DRIVER HEADER
  // --------------------------------------------------

  Widget _buildDriverHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withOpacity(.82)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(.20),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const CircleAvatar(
              radius: 26,
              backgroundColor: Color(0xffEAF0FF),
              child: Icon(
                Icons.person_rounded,
                color: Color(0xff2454A6),
                size: 30,
              ),
            ),
          ),

          const SizedBox(width: 12),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Welcome, Driver",
                  style: TextStyle(color: Colors.white70, fontSize: 11),
                ),
                SizedBox(height: 3),
                Text(
                  "Vishal Raj",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.directions_bus_rounded,
                      color: Colors.white70,
                      size: 14,
                    ),
                    SizedBox(width: 5),
                    Text(
                      "BUS-01  •  Morning Route",
                      style: TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.16),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.circle,
                  color: tripStarted ? Colors.greenAccent : Colors.orangeAccent,
                  size: 8,
                ),
                const SizedBox(width: 5),
                Text(
                  tripStarted ? "ON TRIP" : "READY",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // STATUS CARD
  // --------------------------------------------------

  Widget _buildStatusCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xffE8EDF5)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(height: 7),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            maxLines: 1,
            style: const TextStyle(
              color: mutedColor,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // ROUTE CARD
  // --------------------------------------------------

  Widget _buildRouteCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xffE8EDF5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.alt_route_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  "Assigned Route",
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: tripStarted
                      ? const Color(0xffE7F8EF)
                      : const Color(0xffFFF4E5),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  tripStarted ? "IN PROGRESS" : "NOT STARTED",
                  style: TextStyle(
                    color: tripStarted ? greenColor : const Color(0xffC47A13),
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              Column(
                children: [
                  const Icon(
                    Icons.radio_button_checked,
                    color: greenColor,
                    size: 19,
                  ),
                  Container(height: 28, width: 2, color: Colors.grey.shade300),
                  const Icon(
                    Icons.location_on_rounded,
                    color: AppColors.primary,
                    size: 21,
                  ),
                ],
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Patna",
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      "Starting Point",
                      style: TextStyle(color: mutedColor, fontSize: 10),
                    ),
                    SizedBox(height: 17),
                    Text(
                      "Rose Valley Public School",
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      "Destination",
                      style: TextStyle(color: mutedColor, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.directions_bus_filled_rounded,
                color: AppColors.primary,
                size: 30,
              ),
            ],
          ),

          if (tripStarted) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xffF1F5FF),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.near_me_rounded,
                    color: AppColors.primary,
                    size: 17,
                  ),
                  const SizedBox(width: 7),
                  const Expanded(
                    child: Text(
                      "GPS tracking is active",
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    gpsEnabled ? "Live" : "Waiting",
                    style: TextStyle(
                      color: gpsEnabled ? greenColor : Colors.orange,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // --------------------------------------------------
  // SECTION HEADING
  // --------------------------------------------------

  Widget _buildSectionHeading(String title, String subtitle) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: textColor,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),
        Text(subtitle, style: const TextStyle(color: mutedColor, fontSize: 10)),
      ],
    );
  }

  // --------------------------------------------------
  // QUICK ACTION BUTTON
  // --------------------------------------------------

  Widget _buildActionButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xffE8EDF5)),
          ),
          child: Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: textColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: mutedColor, fontSize: 9),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: mutedColor,
                size: 19,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // PICKUP PROGRESS
  // --------------------------------------------------

  Widget _buildPickupCard({
    required double progress,
    required int remainingStudents,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xffE8EDF5)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.groups_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  "Student Pickup",
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                "${(progress * 100).toStringAsFixed(0)}%",
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 9,
              backgroundColor: const Color(0xffE9EEF5),
              color: greenColor,
            ),
          ),

          const SizedBox(height: 13),

          Row(
            children: [
              Expanded(
                child: _pickupCount("Picked", pickedStudents, greenColor),
              ),
              Expanded(
                child: _pickupCount(
                  "Remaining",
                  remainingStudents,
                  Colors.orange,
                ),
              ),
              Expanded(
                child: _pickupCount("Total", totalStudents, AppColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pickupCount(String title, int value, Color color) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: TextStyle(
            color: color,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          title,
          style: const TextStyle(
            color: mutedColor,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // GPS INFORMATION
  // --------------------------------------------------

  Widget _buildGpsInfoCard() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xffEAF2FF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.location_searching_rounded,
            color: AppColors.primary,
            size: 21,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tripStarted
                      ? gpsEnabled
                            ? "Location is updating"
                            : "Waiting for GPS signal"
                      : "GPS is ready for your trip",
                  style: const TextStyle(
                    color: textColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  currentPosition == null
                      ? "Location will appear after tracking starts."
                      : "Lat: ${currentPosition!.latitude.toStringAsFixed(5)}, "
                            "Lng: ${currentPosition!.longitude.toStringAsFixed(5)}",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: mutedColor, fontSize: 9),
                ),
              ],
            ),
          ),
          Icon(
            gpsEnabled ? Icons.check_circle : Icons.info_outline,
            color: gpsEnabled ? greenColor : AppColors.primary,
            size: 20,
          ),
        ],
      ),
    );
  }
}
