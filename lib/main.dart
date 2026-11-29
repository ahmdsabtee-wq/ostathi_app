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

// ================= ثوابت الفترات والحضور =================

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

// ================= نماذج البيانات =================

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

// ================= مخزن البيانات المحلي =================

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

  Future>> loadGradesMap() async {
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

// ================= الشاشة الرئيسية =================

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

// ================= تبويب الرئيسية =================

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
  