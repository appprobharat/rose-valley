import 'package:flutter/material.dart';
import 'package:rose_valley/api_service.dart';

enum StopStatus { completed, current, pending }

class RouteDetailsPage extends StatelessWidget {
  const RouteDetailsPage({super.key});

  static const Color bg = Color(0xffF5F7FB);
  static const Color primary = AppColors.primary;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: primary,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Route Details",
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RouteHeaderCard(),
            SizedBox(height: 12),
            CurrentStopCard(),
            SizedBox(height: 12),
            RouteInfoRow(),
            SizedBox(height: 20),
            _SectionHeading(
              title: "Route Timeline",
              subtitle: "Your bus journey stops",
            ),
            SizedBox(height: 10),
            RouteTimeline(),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------
// HEADER CARD
// --------------------------------------------------

class RouteHeaderCard extends StatelessWidget {
  const RouteHeaderCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withOpacity(.82)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(.18),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.16),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.directions_bus_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Morning Route",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      "BUS-01  •  Driver: Rajesh Kumar",
                      style: TextStyle(color: Colors.white70, fontSize: 10),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.greenAccent),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, color: Colors.greenAccent, size: 7),
                    SizedBox(width: 5),
                    Text(
                      "ACTIVE",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: Colors.white70,
                size: 16,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  "Patna  →  Rose Valley Public School",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Text(
                "35%",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: const LinearProgressIndicator(
              value: .35,
              minHeight: 5,
              backgroundColor: Colors.white24,
              valueColor: AlwaysStoppedAnimation(Colors.white),
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: const [
              Expanded(
                child: _HeaderInfo(
                  icon: Icons.route_rounded,
                  title: "TOTAL DISTANCE",
                  value: "18 KM",
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _HeaderInfo(
                  icon: Icons.access_time_rounded,
                  title: "EST. DURATION",
                  value: "35 Min",
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderInfo extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _HeaderInfo({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.12),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 17),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.white70, fontSize: 8),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// CURRENT STOP
// --------------------------------------------------

class CurrentStopCard extends StatelessWidget {
  const CurrentStopCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Container(
            height: 39,
            width: 39,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(.09),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.my_location_rounded,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "CURRENT STOP",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: .5,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  "Kankarbagh",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 2),
                Text(
                  "Next: Rajendra Nagar",
                  style: TextStyle(fontSize: 10, color: Colors.black54),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(.07),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Column(
              children: [
                Text("ETA", style: TextStyle(color: Colors.grey, fontSize: 9)),
                SizedBox(height: 2),
                Text(
                  "08:25",
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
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
}

// --------------------------------------------------
// ROUTE INFORMATION
// --------------------------------------------------

class RouteInfoRow extends StatelessWidget {
  const RouteInfoRow({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: RouteInfoCard(
            icon: Icons.location_on_outlined,
            value: "Patna",
            label: "START",
          ),
        ),
        SizedBox(width: 7),
        Expanded(
          child: RouteInfoCard(
            icon: Icons.school_outlined,
            value: "School",
            label: "DESTINATION",
          ),
        ),
        SizedBox(width: 7),
        Expanded(
          child: RouteInfoCard(
            icon: Icons.route_outlined,
            value: "18 KM",
            label: "DISTANCE",
          ),
        ),
        SizedBox(width: 7),
        Expanded(
          child: RouteInfoCard(
            icon: Icons.schedule_rounded,
            value: "35 Min",
            label: "TIME",
          ),
        ),
      ],
    );
  }
}

class RouteInfoCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const RouteInfoCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 19),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 7,
                color: Colors.grey,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// SECTION HEADING
// --------------------------------------------------

class _SectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionHeading({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(.08),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            "5 STOPS",
            style: TextStyle(
              fontSize: 9,
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

// --------------------------------------------------
// ROUTE TIMELINE
// --------------------------------------------------

class RouteTimeline extends StatelessWidget {
  const RouteTimeline({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: const Column(
        children: [
          RouteStopTile(
            stopName: "Patna Junction",
            time: "07:35 AM",
            status: StopStatus.completed,
          ),
          RouteStopTile(
            stopName: "Kankarbagh",
            time: "07:55 AM",
            status: StopStatus.completed,
          ),
          RouteStopTile(
            stopName: "Rajendra Nagar",
            time: "08:20 AM",
            status: StopStatus.current,
          ),
          RouteStopTile(
            stopName: "Boring Road",
            time: "08:40 AM",
            status: StopStatus.pending,
          ),
          RouteStopTile(
            stopName: "Rose Valley Public School",
            time: "09:00 AM",
            status: StopStatus.pending,
            isLast: true,
          ),
        ],
      ),
    );
  }
}

class RouteStopTile extends StatelessWidget {
  final String stopName;
  final String time;
  final StopStatus status;
  final bool isLast;

  const RouteStopTile({
    super.key,
    required this.stopName,
    required this.time,
    required this.status,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool completed = status == StopStatus.completed;
    final bool current = status == StopStatus.current;

    final Color color = completed
        ? Colors.green
        : current
        ? AppColors.primary
        : Colors.grey.shade400;

    final String statusText = completed
        ? "Completed"
        : current
        ? "Current Stop"
        : "Upcoming";

    final IconData icon = completed
        ? Icons.check_rounded
        : current
        ? Icons.navigation_rounded
        : Icons.location_on_outlined;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 27,
            child: Column(
              children: [
                Container(
                  height: 25,
                  width: 25,
                  decoration: BoxDecoration(
                    color: color.withOpacity(.12),
                    shape: BoxShape.circle,
                    border: Border.all(color: color.withOpacity(.5), width: 1),
                  ),
                  child: Icon(icon, color: color, size: 14),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      color: completed
                          ? Colors.green.withOpacity(.35)
                          : Colors.grey.shade200,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 13),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: current
                    ? AppColors.primary.withOpacity(.055)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: current
                    ? Border.all(color: AppColors.primary.withOpacity(.12))
                    : null,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stopName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: current
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: current ? AppColors.primary : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          statusText,
                          style: TextStyle(
                            color: color,
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    time,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
