import 'package:flutter/material.dart';
import 'package:rose_valley/api_service.dart';

class StudentsPage extends StatefulWidget {
  const StudentsPage({super.key});

  @override
  State<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends State<StudentsPage> {
  static const Color primary = AppColors.primary;
  static const Color background = Color(0xffF5F7FB);

  final TextEditingController searchController = TextEditingController();

  String selectedStop = "All Stops";

  final List<String> stops = [
    "All Stops",
    "Patna Junction",
    "Kankarbagh",
    "Rajendra Nagar",
    "Boring Road",
    "Rose Valley Public School",
  ];

  List<StudentModel> students = [];
  List<StudentModel> filteredStudents = [];

  @override
  void initState() {
    super.initState();
    students = dummyStudents;
    filteredStudents = List.from(students);
    searchController.addListener(filterStudents);
  }

  void filterStudents() {
    final search = searchController.text.trim().toLowerCase();

    setState(() {
      filteredStudents = students.where((student) {
        final matchSearch =
            student.name.toLowerCase().contains(search) ||
            student.roll.toLowerCase().contains(search) ||
            student.studentClass.toLowerCase().contains(search);

        final matchStop =
            selectedStop == "All Stops" || student.stop == selectedStop;

        return matchSearch && matchStop;
      }).toList();
    });
  }

  void togglePickup(StudentModel student) {
    setState(() {
      student.picked = !student.picked;
    });
  }

  @override
  void dispose() {
    searchController.removeListener(filterStudents);
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = filteredStudents.length;
    final picked = filteredStudents.where((e) => e.picked).length;
    final waiting = total - picked;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: primary,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Students",
          style: TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.directions_bus, color: Colors.white, size: 14),
                    SizedBox(width: 4),
                    Text(
                      "BUS-01",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      body: Column(
        children: [
          // SUMMARY HEADER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
            decoration: BoxDecoration(
              color: primary,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _SummaryBox(
                        title: "Total",
                        value: "$total",
                        icon: Icons.groups_rounded,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _SummaryBox(
                        title: "Picked",
                        value: "$picked",
                        icon: Icons.check_circle_outline_rounded,
                        color: const Color(0xff9BF2C1),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _SummaryBox(
                        title: "Waiting",
                        value: "$waiting",
                        icon: Icons.schedule_rounded,
                        color: const Color(0xffffd28a),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 13),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Pickup Progress",
                      style: TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                    Text(
                      total == 0
                          ? "0%"
                          : "${((picked / total) * 100).round()}%",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : picked / total,
                    minHeight: 5,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation(Color(0xff9BF2C1)),
                  ),
                ),
              ],
            ),
          ),

          // SEARCH AND FILTER
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
            child: Column(
              children: [
                Container(
                  height: 45,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: TextField(
                    controller: searchController,
                    style: const TextStyle(fontSize: 12),
                    decoration: InputDecoration(
                      hintText: "Search name, class or roll number...",
                      hintStyle: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 11,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: primary,
                        size: 20,
                      ),
                      suffixIcon: searchController.text.isNotEmpty
                          ? IconButton(
                              onPressed: () => searchController.clear(),
                              icon: const Icon(Icons.close, size: 17),
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),

                const SizedBox(height: 9),

                Container(
                  height: 43,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: primary,
                        size: 18,
                      ),
                      const SizedBox(width: 9),
                      const Text(
                        "Stop",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedStop,
                            isExpanded: true,
                            icon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 20,
                            ),
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                            items: stops.map((stop) {
                              return DropdownMenuItem(
                                value: stop,
                                child: Text(
                                  stop,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value == null) return;
                              selectedStop = value;
                              filterStudents();
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // STUDENT LIST HEADING
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 7, 16, 9),
            child: Row(
              children: [
                const Text(
                  "Student List",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                Text(
                  "$total Students",
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // STUDENT LIST
          Expanded(
            child: filteredStudents.isEmpty
                ? const _EmptyStudents()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
                    itemCount: filteredStudents.length,
                    itemBuilder: (context, index) {
                      final student = filteredStudents[index];

                      return StudentCard(
                        student: student,
                        onChanged: () => togglePickup(student),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// SUMMARY BOX
// --------------------------------------------------

class _SummaryBox extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryBox({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(.12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 19),
          const SizedBox(width: 7),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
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
// STUDENT MODEL
// --------------------------------------------------

class StudentModel {
  final String name;
  final String roll;
  final String studentClass;
  final String phone;
  final String stop;

  bool picked;

  StudentModel({
    required this.name,
    required this.roll,
    required this.studentClass,
    required this.phone,
    required this.stop,
    this.picked = false,
  });
}

// --------------------------------------------------
// DUMMY DATA
// --------------------------------------------------

List<StudentModel> dummyStudents = [
  StudentModel(
    name: "Rahul Kumar",
    roll: "01",
    studentClass: "5-A",
    phone: "9876543210",
    stop: "Kankarbagh",
  ),
  StudentModel(
    name: "Aman Singh",
    roll: "02",
    studentClass: "6-B",
    phone: "9876501234",
    stop: "Rajendra Nagar",
    picked: true,
  ),
  StudentModel(
    name: "Priya Kumari",
    roll: "03",
    studentClass: "7-A",
    phone: "9876511111",
    stop: "Boring Road",
  ),
  StudentModel(
    name: "Ankit Raj",
    roll: "04",
    studentClass: "8-C",
    phone: "9876522222",
    stop: "Patna Junction",
    picked: true,
  ),
];

// --------------------------------------------------
// STUDENT CARD
// --------------------------------------------------

class StudentCard extends StatelessWidget {
  final StudentModel student;
  final VoidCallback onChanged;

  const StudentCard({
    super.key,
    required this.student,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final picked = student.picked;

    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.025),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(.09),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Center(
                  child: Text(
                    student.name.isNotEmpty
                        ? student.name[0].toUpperCase()
                        : "?",
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 11),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Class ${student.studentClass}  •  Roll ${student.roll}",
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 5),

              _StatusBadge(picked: picked),
            ],
          ),

          const SizedBox(height: 11),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xffF7F8FC),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _InfoTile(
                    icon: Icons.location_on_outlined,
                    text: student.stop,
                  ),
                ),
                Container(height: 18, width: 1, color: Colors.grey.shade300),
                Expanded(
                  child: _InfoTile(
                    icon: Icons.phone_outlined,
                    text: student.phone,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    // TODO: Add parent call functionality.
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: BorderSide(color: AppColors.primary.withOpacity(.35)),
                    minimumSize: const Size(0, 35),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  icon: const Icon(Icons.call_outlined, size: 15),
                  label: const Text(
                    "Call Parent",
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                  ),
                ),
              ),

              const SizedBox(width: 9),

              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onChanged,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: picked
                        ? Colors.orange.shade600
                        : Colors.green.shade600,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 35),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  icon: Icon(
                    picked ? Icons.undo_rounded : Icons.check_circle_outline,
                    size: 15,
                  ),
                  label: Text(
                    picked ? "Undo Pickup" : "Mark Picked",
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// STATUS BADGE
// --------------------------------------------------

class _StatusBadge extends StatelessWidget {
  final bool picked;

  const _StatusBadge({required this.picked});

  @override
  Widget build(BuildContext context) {
    final color = picked ? Colors.green : Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(.09),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            picked ? Icons.check_circle : Icons.schedule,
            size: 11,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            picked ? "Picked" : "Waiting",
            style: TextStyle(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------
// INFO TILE
// --------------------------------------------------

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoTile({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.primary),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

// --------------------------------------------------
// EMPTY STATE
// --------------------------------------------------

class _EmptyStudents extends StatelessWidget {
  const _EmptyStudents();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 65,
            width: 65,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_search_rounded,
              color: AppColors.primary,
              size: 30,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            "No Students Found",
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
          const SizedBox(height: 5),
          const Text(
            "Try another name or select a different stop",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
