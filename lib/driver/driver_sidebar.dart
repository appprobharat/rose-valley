import 'package:rose_valley/api_service.dart';
import 'package:rose_valley/driver/bus_information.dart';
import 'package:rose_valley/driver/route_detail.dart';
import 'package:rose_valley/driver/students.dart';
import 'package:flutter/material.dart';

class DriverSidebar extends StatelessWidget {
  const DriverSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 285,
      backgroundColor: const Color(0xffF8FAFD),
      elevation: 8,
      child: SafeArea(
        child: Column(
          children: [
            // HEADER
            Container(
              margin: const EdgeInsets.fromLTRB(14, 14, 14, 18),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withOpacity(.85),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(.20),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const CircleAvatar(
                      radius: 25,
                      backgroundColor: Color(0xffEAF0FF),
                      child: Icon(
                        Icons.person_rounded,
                        size: 29,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Rajesh Kumar",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          "Bus Driver",
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.directions_bus_rounded,
                              color: Colors.white,
                              size: 15,
                            ),
                            SizedBox(width: 5),
                            Text(
                              "BUS-01",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(
                              Icons.circle,
                              color: Colors.greenAccent,
                              size: 8,
                            ),
                            SizedBox(width: 4),
                            Text(
                              "Active",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // MENU TITLE
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "MAIN MENU",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  menu(
                    context,
                    Icons.dashboard_rounded,
                    "Dashboard",
                    () => Navigator.pop(context),
                    selected: true,
                  ),

                  menu(
                    context,
                    Icons.alt_route_rounded,
                    "Route Details",
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RouteDetailsPage(),
                      ),
                    ),
                  ),

                  menu(
                    context,
                    Icons.groups_rounded,
                    "Students",
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const StudentsPage()),
                    ),
                  ),

                  menu(
                    context,
                    Icons.directions_bus_rounded,
                    "Bus Information",
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const BusInformationPage(),
                      ),
                    ),
                  ),

                  menu(context, Icons.history_rounded, "Trip History", () {
                    Navigator.pop(context);
                  }),

                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(height: 1),
                  ),

                  menu(context, Icons.logout_rounded, "Logout", () {
                    Navigator.pop(context);
                  }, isLogout: true),
                ],
              ),
            ),

            // FOOTER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Colors.grey.shade200)),
              ),
              child: const Column(
                children: [
                  Text(
                    "Rose Valley Transport",
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget menu(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap, {
    bool selected = false,
    bool isLogout = false,
  }) {
    final Color iconColor = isLogout
        ? Colors.red
        : selected
        ? AppColors.primary
        : Colors.blueGrey.shade600;

    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Material(
        color: selected
            ? AppColors.primary.withOpacity(.09)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: selected
                  ? Border.all(color: AppColors.primary.withOpacity(.12))
                  : null,
            ),
            child: Row(
              children: [
                Icon(icon, size: 21, color: iconColor),
                const SizedBox(width: 13),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: isLogout
                          ? Colors.red
                          : selected
                          ? AppColors.primary
                          : const Color(0xff334155),
                      fontSize: 13,
                      fontWeight: selected || isLogout
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
                if (selected)
                  Container(
                    width: 5,
                    height: 20,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  )
                else
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 19,
                    color: Colors.grey.shade400,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
