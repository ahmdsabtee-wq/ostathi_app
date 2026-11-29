import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const OstathiApp());
}

class OstathiApp extends StatelessWidget {
  const OstathiApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF0B5D3B);
    const lightBg = Color(0xFFF4F7F5);

    return MaterialApp(
      title: 'أستاذي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryGreen,
          primary: primaryGreen,
          surface: lightBg,
        ),
        scaffoldBackgroundColor: lightBg,
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const MainShellScreen(),
    );
  }
}

const List<String> kGradingPeriods = [
  'فصل 1 - الشهر الأول',
  'فصل 1 - الشهر الثاني',
  'فصل 1 - الشهر الثالث',
  'امتحان نصف السنة',
  'فصل 2 - الشهر الأول',
  'فصل 2 - الشهر الثاني',
  'فصل 2 - الشهر الثالث',
  'الامتحان النهائي الوزاري/المدرسي',
  'النشاط اليومي والشفوي',
];

const List<String> kAttendanceStatuses = [
  'حاضر',
  'غائب',
  'مجاز',
  'متأخر',
];

String formatDigits(String input, {required bool arabicDigits}) {
  if (!arabicDigits) return input;
  const western = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const eastern = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  var out = input;
  for (var i = 0; i < western.length; i++) {
    out = out.replaceAll(western[i], eastern[i]);
  }
  return out;
}

class StudentModel {
  final String id;
  final String name;
  final String? guardianPhone;
  final String? notes;

  StudentModel({
    required this.id,
    required this.name,
    this.guardianPhone,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'guardianPhone': guardianPhone,
        'notes': notes,
      };

  factory StudentModel.fromJson(Map<String, dynamic> json) => StudentModel(
        id: json['id'] as String,
        name: json['name'] as String,
        guardianPhone: json['guardianPhone'] as String?,
        notes: json['notes'] as String?,
      );
}

class SectionModel {
  final String id;
  final String name;
  final List<StudentModel> students;

  SectionModel({
    required this.id,
    required this.name,
    List<StudentModel>? students,
  }) : students = students ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'students': students.map((e) => e.toJson()).toList(),
      };

  factory SectionModel.fromJson(Map<String, dynamic> json) => SectionModel(
        id: json['id'] as String,
        name: json['name'] as String,
        students: (json['students'] as List<dynamic>? ?? [])
            .map((e) => StudentModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class GradeClassModel {
  final String id;
  final String name;
  final List<SectionModel> sections;

  GradeClassModel({
    required this.id,
    required this.name,
    List<SectionModel>? sections,
  }) : sections = sections ?? [];

  int get totalStudents =>
      sections.fold(0, (sum, sec) => sum + sec.students.length);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'sections': sections.map((e) => e.toJson()).toList(),
      };

  factory GradeClassModel.fromJson(Map<String, dynamic> json) => GradeClassModel(
        id: json['id'] as String,
        name: json['name'] as String,
        sections: (json['sections'] as List<dynamic>? ?? [])
            .map((e) => SectionModel.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class TeacherProfileModel {
  String teacherName;
  String schoolName;
  String subjectName;
  String academicYear;
  String stageLabel;
  bool useArabicDigits;

  TeacherProfileModel({
    this.teacherName = 'المدرس',
    this.schoolName = 'المدرسة الرئيسية',
    this.subjectName = 'التربية الإسلامية، اللغة العربية',
    this.academicYear = '2026 - 2027',
    this.stageLabel = 'نظام عراقي معتمد • العام: 2026 - 2027',
    this.useArabicDigits = false,
  });

  Map<String, dynamic> toJson() => {
        'teacherName': teacherName,
        'schoolName': schoolName,
        'subjectName': subjectName,
        'academicYear': academicYear,
        'stageLabel': stageLabel,
        'useArabicDigits': useArabicDigits,
      };

  factory TeacherProfileModel.fromJson(Map<String, dynamic> json) =>
      TeacherProfileModel(
        teacherName: json['teacherName'] as String? ?? 'المدرس',
        schoolName: json['schoolName'] as String? ?? 'المدرسة الرئيسية',
        subjectName: json['subjectName'] as String? ?? 'المادة الدراسية',
        academicYear: json['academicYear'] as String? ?? '2026 - 2027',
        stageLabel: json['stageLabel'] as String? ??
            'نظام عراقي معتمد • العام: 2026 - 2027',
        useArabicDigits: json['useArabicDigits'] as bool? ?? false,
      );
}

class AttendanceRecordModel {
  final String id;
  final String classId;
  final String className;
  final String sectionId;
  final String sectionName;
  final String dateLabel;
  final Map<String, String> studentStatus;

  AttendanceRecordModel({
    required this.id,
    required this.classId,
    required this.className,
    required this.sectionId,
    required this.sectionName,
    required this.dateLabel,
    required this.studentStatus,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'classId': classId,
        'className': className,
        'sectionId': sectionId,
        'sectionName': sectionName,
        'dateLabel': dateLabel,
        'studentStatus': studentStatus,
      };

  factory AttendanceRecordModel.fromJson(Map<String, dynamic> json) =>
      AttendanceRecordModel(
        id: json['id'] as String,
        classId: json['classId'] as String,
        className: json['className'] as String,
        sectionId: json['sectionId'] as String,
        sectionName: json['sectionName'] as String,
        dateLabel: json['dateLabel'] as String,
        studentStatus: Map<String, String>.from(
            json['studentStatus'] as Map<dynamic, dynamic>? ?? {}),
      );
}

class LocalStorageService {
  static const _classesKey = 'ostathi_classes_v1';
  static const _profileKey = 'ostathi_profile_v1';
  static const _gradesKey = 'ostathi_grades_v1';
  static const _attendanceKey = 'ostathi_attendance_v1';

  Future<List<GradeClassModel>> loadClasses() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_classesKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => GradeClassModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveClasses(List<GradeClassModel> classes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _classesKey, jsonEncode(classes.map((e) => e.toJson()).toList()));
  }

  Future<TeacherProfileModel> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw == null || raw.isEmpty) return TeacherProfileModel();
    try {
      return TeacherProfileModel.fromJson(
          jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return TeacherProfileModel();
    }
  }

  Future<void> saveProfile(TeacherProfileModel profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  Future<dynamic> loadGradesMap() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_gradesKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((sheetKey, studentsObj) {
        final map = Map<String, dynamic>.from(studentsObj as Map);
        final parsed = map.map(
          (stId, val) => MapEntry(stId, (val as num).toDouble()),
        );
        return MapEntry(sheetKey, parsed);
      });
    } catch (_) {
      return {};
    }
  }

  Future<void> saveGradesMap(Map<String, Map<String, double>> grades) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_gradesKey, jsonEncode(grades));
  }

  Future<List<AttendanceRecordModel>> loadAttendanceRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_attendanceKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) =>
              AttendanceRecordModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAttendanceRecords(List<AttendanceRecordModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _attendanceKey, jsonEncode(list.map((e) => e.toJson()).toList()));
  }
}

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  final LocalStorageService _storage = LocalStorageService();
  int _currentIndex = 0;
  bool _isLoading = true;

  TeacherProfileModel _profile = TeacherProfileModel();
  List<GradeClassModel> _classes = [];
  Map<String, Map<String, double>> _gradesMap = {};
  List<AttendanceRecordModel> _attendanceRecords = [];

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    final loadedProfile = await _storage.loadProfile();
    final loadedClasses = await _storage.loadClasses();
    final loadedGrades = await _storage.loadGradesMap();
    final loadedAttendance = await _storage.loadAttendanceRecords();
    if (!mounted) return;
    setState(() {
      _profile = loadedProfile;
      _classes = loadedClasses;
      _gradesMap = loadedGrades;
      _attendanceRecords = loadedAttendance;
      _isLoading = false;
    });
  }

  Future<void> _updateClasses(List<GradeClassModel> updated) async {
    setState(() => _classes = updated);
    await _storage.saveClasses(_classes);
  }

  Future<void> _updateProfile(TeacherProfileModel updated) async {
    setState(() => _profile = updated);
    await _storage.saveProfile(_profile);
  }

  Future<void> _updateGradesSheet(
      String sheetKey, Map<String, double> scores) async {
    final next = Map<String, Map<String, double>>.from(_gradesMap)
      ..[sheetKey] = scores;
    setState(() => _gradesMap = next);
    await _storage.saveGradesMap(_gradesMap);
  }

  Future<void> _addAttendanceRecord(AttendanceRecordModel record) async {
    final next = [record, ..._attendanceRecords];
    setState(() => _attendanceRecords = next);
    await _storage.saveAttendanceRecords(_attendanceRecords);
  }

  int get _totalSections =>
      _classes.fold(0, (sum, c) => sum + c.sections.length);

  int get _totalStudents =>
      _classes.fold(0, (sum, c) => sum + c.totalStudents);

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final screens = [
      HomeDashboardTab(
        profile: _profile,
        classesCount: _classes.length,
        sectionsCount: _totalSections,
        studentsCount: _totalStudents,
        onOpenClassesTab: () => setState(() => _currentIndex = 1),
        onOpenAttendanceTab: () => setState(() => _currentIndex = 2),
        onEditProfile: _showEditProfileDialog,
        onQuickAddClass: () async {
          setState(() => _currentIndex = 1);
          await _showAddClassDialog();
        },
      ),
      ClassesManagementTab(
        classes: _classes,
        profile: _profile,
        gradesMap: _gradesMap,
        onClassesChanged: _updateClasses,
        onAddClassPressed: _showAddClassDialog,
        onSaveGradeSheet: _updateGradesSheet,
      ),
      AttendanceTab(
        classes: _classes,
        records: _attendanceRecords,
        useArabicDigits: _profile.useArabicDigits,
        onSaveRecord: _addAttendanceRecord,
      ),
      const PlaceholderFeatureTab(
        title: 'دفتر الخطة التربوية اليومية',
        subtitle: 'سيتم إضافته في المرحلة القادمة مع الترويسة والطباعة.',
        icon: Icons.menu_book_outlined,
      ),
      const PlaceholderFeatureTab(
        title: 'التقارير وأولياء الأمور',
        subtitle: 'سيتم إضافته في المرحلة القادمة مع تصدير PDF والمشاركة.',
        icon: Icons.groups_outlined,
      ),
    ];

    return Scaffold(
      body: SafeArea(child: screens[_currentIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.book_outlined),
            selectedIcon: Icon(Icons.book),
            label: 'الصفوف',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer),
            label: 'التعداد',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'الخطة',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'التقارير',
          ),
        ],
      ),
    );
  }

  Future<void> _showAddClassDialog() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة صف جديد'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'مثال: الاول متوسط أو السادس ابتدائي',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      final next = List<GradeClassModel>.from(_classes)
        ..add(
          GradeClassModel(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            name: result,
          ),
        );
      await _updateClasses(next);
    }
  }

  Future<void> _showEditProfileDialog() async {
    final teacherCtrl = TextEditingController(text: _profile.teacherName);
    final schoolCtrl = TextEditingController(text: _profile.schoolName);
    final subjectCtrl = TextEditingController(text: _profile.subjectName);
    final yearCtrl = TextEditingController(text: _profile.academicYear);
    var arabicDigits = _profile.useArabicDigits;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: const Text('تعديل بيانات المدرس'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: teacherCtrl,
                  decoration: const InputDecoration(labelText: 'اسم المدرس'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: schoolCtrl,
                  decoration: const InputDecoration(labelText: 'اسم المدرسة'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: subjectCtrl,
                  decoration: const InputDecoration(labelText: 'المواد الدراسية'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: yearCtrl,
                  decoration: const InputDecoration(labelText: 'العام الدراسي'),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('أرقام عربية (١٢٣)'),
                  value: arabicDigits,
                  onChanged: (v) => setLocal(() => arabicDigits = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      final yearText =
          yearCtrl.text.trim().isEmpty ? '2026 - 2027' : yearCtrl.text.trim();
      await _updateProfile(
        TeacherProfileModel(
          teacherName: teacherCtrl.text.trim().isEmpty
              ? 'المدرس'
              : teacherCtrl.text.trim(),
          schoolName: schoolCtrl.text.trim().isEmpty
              ? 'المدرسة الرئيسية'
              : schoolCtrl.text.trim(),
          subjectName: subjectCtrl.text.trim().isEmpty
              ? 'المادة الدراسية'
              : subjectCtrl.text.trim(),
          academicYear: yearText,
          stageLabel: 'نظام عراقي معتمد • العام: $yearText',
          useArabicDigits: arabicDigits,
        ),
      );
    }
  }
}

class HomeDashboardTab extends StatelessWidget {
  final TeacherProfileModel profile;
  final int classesCount;
  final int sectionsCount;
  final int studentsCount;
  final VoidCallback onOpenClassesTab;
  final VoidCallback onOpenAttendanceTab;
  final VoidCallback onEditProfile;
  final Future<void> Function() onQuickAddClass;

  const HomeDashboardTab({
    super.key,
    required this.profile,
    required this.classesCount,
    required this.sectionsCount,
    required this.studentsCount,
    required this.onOpenClassesTab,
    required this.onOpenAttendanceTab,
    required this.onEditProfile,
    required this.onQuickAddClass,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final ar = profile.useArabicDigits;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: primary,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'مرحباً، ${profile.teacherName}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${profile.schoolName} • ${profile.subjectName}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onEditProfile,
                    icon: const Icon(Icons.edit, color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                formatDigits(profile.stageLabel, arabicDigits: ar),
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'الصفوف',
                value: formatDigits('$classesCount', arabicDigits: ar),
                icon: Icons.class_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                label: 'الشُعب',
                value: formatDigits('$sectionsCount', arabicDigits: ar),
                icon: Icons.view_quilt_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                label: 'الطلاب',
                value: formatDigits('$studentsCount', arabicDigits: ar),
                icon: Icons.people_outline,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => onQuickAddClass(),
          icon: const Icon(Icons.add),
          label: const Text('إضافة صف دراسي جديد'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: onOpenClassesTab,
          icon: const Icon(Icons.book),
          label: const Text('إدارة الصفوف والدرجات'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: onOpenAttendanceTab,
          icon: const Icon(Icons.timer),
          label: const Text('تسجيل الحضور والتعداد'),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class ClassesManagementTab extends StatelessWidget {
  final List<GradeClassModel> classes;
  final TeacherProfileModel profile;
  final Map<String, Map<String, double>> gradesMap;
  final Future<void> Function(List<GradeClassModel>) onClassesChanged;
  final Future<void> Function() onAddClassPressed;
  final Future<void> Function(String sheetKey, Map<String, double> scores)
      onSaveGradeSheet;

  const ClassesManagementTab({
    super.key,
    required this.classes,
    required this.profile,
    required this.gradesMap,
    required this.onClassesChanged,
    required this.onAddClassPressed,
    required this.onSaveGradeSheet,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الصفوف والشُعب والطلاب'),
        actions: [
          IconButton(
            onPressed: () => onAddClassPressed(),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: classes.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('لم يتم إضافة أي صف بعد.'),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => onAddClassPressed(),
                    icon: const Icon(Icons.add),
                    label: const Text('إضافة صف جديد'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: classes.length,
              itemBuilder: (context, index) {
                final grade = classes[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(grade.name),
                    subtitle: Text(
                      formatDigits(
                        'الشُعب: ${grade.sections.length} • الطلاب: ${grade.totalStudents}',
                        arabicDigits: profile.useArabicDigits,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ClassSectionsScreen(
                            gradeIndex: index,
                            classes: classes,
                            profile: profile,
                            gradesMap: gradesMap,
                            onClassesChanged: onClassesChanged,
                            onSaveGradeSheet: onSaveGradeSheet,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

class ClassSectionsScreen extends StatefulWidget {
  final int gradeIndex;
  final List<GradeClassModel> classes;
  final TeacherProfileModel profile;
  final Map<String, Map<String, double>> gradesMap;
  final Future<void> Function(List<GradeClassModel>) onClassesChanged;
  final Future<void> Function(String sheetKey, Map<String, double> scores)
      onSaveGradeSheet;

  const ClassSectionsScreen({
    super.key,
    required this.gradeIndex,
    required this.classes,
    required this.profile,
    required this.gradesMap,
    required this.onClassesChanged,
    required this.onSaveGradeSheet,
  });

  @override
  State<ClassSectionsScreen> createState() => _ClassSectionsScreenState();
}

class _ClassSectionsScreenState extends State<ClassSectionsScreen> {
  late List<GradeClassModel> _localClasses;

  @override
  void initState() {
    super.initState();
    _localClasses = List<GradeClassModel>.from(widget.classes);
  }

  GradeClassModel get _grade => _localClasses[widget.gradeIndex];

  Future<void> _addSection() async {
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة شعبة'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'مثال: أ أو ب أو 1'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty) {
      final updatedSections = List<SectionModel>.from(_grade.sections)
        ..add(
          SectionModel(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            name: name,
          ),
        );
      _localClasses[widget.gradeIndex] = GradeClassModel(
        id: _grade.id,
        name: _grade.name,
        sections: updatedSections,
      );
      setState(() {});
      await widget.onClassesChanged(_localClasses);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_grade.name),
        actions: [
          IconButton(onPressed: _addSection, icon: const Icon(Icons.add)),
        ],
      ),
      body: _grade.sections.isEmpty
          ? Center(
              child: FilledButton.icon(
                onPressed: _addSection,
                icon: const Icon(Icons.add),
                label: const Text('إضافة شعبة'),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _grade.sections.length,
              itemBuilder: (context, secIdx) {
                final sec = _grade.sections[secIdx];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text('شعبة ${sec.name}'),
                    subtitle: Text(
                      formatDigits(
                        'عدد الطلاب: ${sec.students.length}',
                        arabicDigits: widget.profile.useArabicDigits,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SectionStudentsAndGradesScreen(
                            gradeIndex: widget.gradeIndex,
                            sectionIndex: secIdx,
                            classes: _localClasses,
                            profile: widget.profile,
                            gradesMap: widget.gradesMap,
                            onClassesChanged: (updated) async {
                              _localClasses = List<GradeClassModel>.from(updated);
                              setState(() {});
                              await widget.onClassesChanged(_localClasses);
                            },
                            onSaveGradeSheet: widget.onSaveGradeSheet,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

class SectionStudentsAndGradesScreen extends StatefulWidget {
  final int gradeIndex;
  final int sectionIndex;
  final List<GradeClassModel> classes;
  final TeacherProfileModel profile;
  final Map<String, Map<String, double>> gradesMap;
  final Future<void> Function(List<GradeClassModel>) onClassesChanged;
  final Future<void> Function(String sheetKey, Map<String, double> scores)
      onSaveGradeSheet;

  const SectionStudentsAndGradesScreen({
    super.key,
    required this.gradeIndex,
    required this.sectionIndex,
    required this.classes,
    required this.profile,
    required this.gradesMap,
    required this.onClassesChanged,
    required this.onSaveGradeSheet,
  });

  @override
  State<SectionStudentsAndGradesScreen> createState() =>
      _SectionStudentsAndGradesScreenState();
}

class _SectionStudentsAndGradesScreenState
    extends State<SectionStudentsAndGradesScreen> {
  late List<GradeClassModel> _localClasses;
  String _selectedPeriod = kGradingPeriods.first;
  late String _selectedSubject;
  late Map<String, double> _currentScores;

  @override
  void initState() {
    super.initState();
    _localClasses = List<GradeClassModel>.from(widget.classes);
    final subjects = widget.profile.subjectName
        .split('،')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    _selectedSubject = subjects.isNotEmpty ? subjects.first : 'المادة الدراسية';
    _loadScoresForSelection();
  }

  GradeClassModel get _grade => _localClasses[widget.gradeIndex];
  SectionModel get _section => _grade.sections[widget.sectionIndex];

  String get _sheetKey =>
      '${_section.id}|$_selectedSubject|$_selectedPeriod';

  void _loadScoresForSelection() {
    _currentScores = Map<String, double>.from(widget.gradesMap[_sheetKey] ?? {});
  }

  Future<void> _addStudent() async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة طالب'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'اسم الطالب'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: phoneCtrl,
              decoration:
                  const InputDecoration(labelText: 'هاتف ولي الأمر (اختياري)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );

    if (ok == true && nameCtrl.text.trim().isNotEmpty) {
      final nextStudents = List<StudentModel>.from(_section.students)
        ..add(
          StudentModel(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            name: nameCtrl.text.trim(),
            guardianPhone:
                phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim(),
          ),
        );
      final nextSections = List<SectionModel>.from(_grade.sections);
      nextSections[widget.sectionIndex] = SectionModel(
        id: _section.id,
        name: _section.name,
        students: nextStudents,
      );
      _localClasses[widget.gradeIndex] = GradeClassModel(
        id: _grade.id,
        name: _grade.name,
        sections: nextSections,
      );
      setState(() {});
      await widget.onClassesChanged(_localClasses);
    }
  }

  Future<void> _editStudentGrade(StudentModel student) async {
    final initial = _currentScores[student.id]?.toString() ?? '';
    final ctrl = TextEditingController(text: initial);
    final val = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('درجة ${student.name}'),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: const InputDecoration(labelText: 'الدرجة'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              final parsed = double.tryParse(ctrl.text.trim());
              if (parsed != null) Navigator.pop(ctx, parsed);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );

    if (val != null) {
      setState(() => _currentScores[student.id] = val);
      await widget.onSaveGradeSheet(_sheetKey, _currentScores);
    }
  }

  @override
  Widget build(BuildContext context) {
    final subjects = widget.profile.subjectName
        .split('،')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (subjects.isEmpty) subjects.add('المادة الدراسية');
    if (!subjects.contains(_selectedSubject)) {
      _selectedSubject = subjects.first;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${_grade.name} - شعبة ${_section.name}'),
        actions: [
          IconButton(onPressed: _addStudent, icon: const Icon(Icons.person_add)),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  value: _selectedPeriod,
                  decoration: const InputDecoration(
                    labelText: 'الفترة / الامتحان',
                    border: OutlineInputBorder(),
                  ),
                  items: kGradingPeriods
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() {
                      _selectedPeriod = v;
                      _loadScoresForSelection();
                    });
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _selectedSubject,
                  decoration: const InputDecoration(
                    labelText: 'المادة الدراسية',
                    border: OutlineInputBorder(),
                  ),
                  items: subjects
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() {
                      _selectedSubject = v;
                      _loadScoresForSelection();
                    });
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _section.students.isEmpty
                ? Center(
                    child: FilledButton.icon(
                      onPressed: _addStudent,
                      icon: const Icon(Icons.person_add),
                      label: const Text('إضافة أول طالب'),
                    ),
                  )
                : ListView.builder(
                    itemCount: _section.students.length,
                    itemBuilder: (context, idx) {
                      final st = _section.students[idx];
                      final score = _currentScores[st.id];
                      return ListTile(
                        title: Text(st.name),
                        subtitle: Text(st.guardianPhone ?? 'بدون رقم ولي أمر'),
                        trailing: Chip(
                          label: Text(
                            score == null
                                ? '—'
                                : formatDigits(
                                    score.toString(),
                                    arabicDigits: widget.profile.useArabicDigits,
                                  ),
                          ),
                        ),
                        onTap: () => _editStudentGrade(st),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class AttendanceTab extends StatefulWidget {
  final List<GradeClassModel> classes;
  final List<AttendanceRecordModel> records;
  final bool useArabicDigits;
  final Future<void> Function(AttendanceRecordModel record) onSaveRecord;

  const AttendanceTab({
    super.key,
    required this.classes,
    required this.records,
    required this.useArabicDigits,
    required this.onSaveRecord,
  });

  @override
  State<AttendanceTab> createState() => _AttendanceTabState();
}

class _AttendanceTabState extends State<AttendanceTab> {
  String? _selectedClassId;
  String? _selectedSectionId;
  final Map<String, String> _statusByStudent = {};

  GradeClassModel? get _selectedClass {
    for (final c in widget.classes) {
      if (c.id == _selectedClassId) return c;
    }
    return widget.classes.isNotEmpty ? widget.classes.first : null;
  }

  SectionModel? get _selectedSection {
    final cls = _selectedClass;
    if (cls == null || cls.sections.isEmpty) return null;
    for (final s in cls.sections) {
      if (s.id == _selectedSectionId) return s;
    }
    return cls.sections.first;
  }

  Future<void> _saveCurrentAttendance() async {
    final cls = _selectedClass;
    final sec = _selectedSection;
    if (cls == null || sec == null || sec.students.isEmpty) return;

    final map = <String, String>{};
    for (final st in sec.students) {
      map[st.id] = _statusByStudent[st.id] ?? 'حاضر';
    }

    final now = DateTime.now();
    final dateLabel =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    await widget.onSaveRecord(
      AttendanceRecordModel(
        id: now.microsecondsSinceEpoch.toString(),
        classId: cls.id,
        className: cls.name,
        sectionId: sec.id,
        sectionName: sec.name,
        dateLabel: dateLabel,
        studentStatus: map,
      ),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ سجل الحضور بنجاح')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cls = _selectedClass;
    final sec = _selectedSection;

    return Scaffold(
      appBar: AppBar(title: const Text('التعداد والحضور اليومي')),
      body: cls == null || sec == null
          ? const Center(
              child: Text('أضف صفاً وشعبة وطلاباً أولاً من تبويب الصفوف.'),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: cls.id,
                          decoration: const InputDecoration(
                            labelText: 'الصف',
                            border: OutlineInputBorder(),
                          ),
                          items: widget.classes
                              .map((c) => DropdownMenuItem(
                                    value: c.id,
                                    child: Text(c.name),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            setState(() {
                              _selectedClassId = v;
                              _selectedSectionId = null;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: sec.id,
                          decoration: const InputDecoration(
                            labelText: 'الشعبة',
                            border: OutlineInputBorder(),
                          ),
                          items: cls.sections
                              .map((s) => DropdownMenuItem(
                                    value: s.id,
                                    child: Text(s.name),
                                  ))
                              .toList(),
                          onChanged: (v) =>
                              setState(() => _selectedSectionId = v),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: sec.students.length,
                    itemBuilder: (context, index) {
                      final st = sec.students[index];
                      final status = _statusByStudent[st.id] ?? 'حاضر';
                      return ListTile(
                        title: Text(st.name),
                        trailing: DropdownButton<String>(
                          value: status,
                          items: kAttendanceStatuses
                              .map((a) =>
                                  DropdownMenuItem(value: a, child: Text(a)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _statusByStudent[st.id] = val);
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _saveCurrentAttendance,
                      icon: const Icon(Icons.check),
                      label: Text(
                        formatDigits(
                          'حفظ الحضور (${widget.records.length} سجل سابق)',
                          arabicDigits: widget.useArabicDigits,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class PlaceholderFeatureTab extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const PlaceholderFeatureTab({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 54),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
