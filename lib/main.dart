import 'package:flutter/material.dart';

void main() {
  runApp(const MedicineReminderApp());
}

// ========== APP ROOT ==========
class MedicineReminderApp extends StatefulWidget {
  const MedicineReminderApp({super.key});
  static _MedicineReminderAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_MedicineReminderAppState>();

  @override
  State<MedicineReminderApp> createState() => _MedicineReminderAppState();
}

class _MedicineReminderAppState extends State<MedicineReminderApp> {
  bool isDarkMode = false;
  bool isUrdu = false;

  void toggleDark() => setState(() => isDarkMode = !isDarkMode);
  void toggleLang() => setState(() => isUrdu = !isUrdu);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Medicine Reminder',
      debugShowCheckedModeBanner: false,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: HomePage(isUrdu: isUrdu),
    );
  }
}

// ========== MEDICINE MODEL ==========
class Medicine {
  String name;
  String time;
  String dose;
  String category;
  bool taken;
  DateTime addedDate;

  Medicine({
    required this.name,
    required this.time,
    required this.dose,
    required this.category,
    this.taken = false,
    DateTime? addedDate,
  }) : addedDate = addedDate ?? DateTime.now();
}

// ========== HISTORY MODEL ==========
class HistoryEntry {
  final String medicineName;
  final String action;
  final DateTime time;

  HistoryEntry({
    required this.medicineName,
    required this.action,
    required this.time,
  });
}

// ========== HOME PAGE ==========
class HomePage extends StatefulWidget {
  final bool isUrdu;
  const HomePage({super.key, required this.isUrdu});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  List<Medicine> medicines = [];
  List<HistoryEntry> history = [];
  final nameController = TextEditingController();
  final timeController = TextEditingController();
  final doseController = TextEditingController();
  String selectedCategory = 'Morning';
  late TabController _tabController;
  int _bottomIndex = 0;

  final List<String> categories = [
    'All',
    'Morning',
    'Afternoon',
    'Evening',
    'Night'
  ];

  final Map<String, IconData> categoryIcons = {
    'Morning': Icons.wb_sunny,
    'Afternoon': Icons.wb_cloudy,
    'Evening': Icons.nights_stay,
    'Night': Icons.bedtime,
    'All': Icons.medication,
  };

  final Map<String, Color> categoryColors = {
    'Morning': Colors.orange,
    'Afternoon': Colors.blue,
    'Evening': Colors.purple,
    'Night': Colors.indigo,
    'All': Colors.teal,
  };

  // ===== TRANSLATIONS =====
  String t(String key) {
    final urdu = {
      'title': 'دوائی یاددہانی',
      'total': 'کل',
      'taken': 'لی گئی',
      'remaining': 'باقی',
      'add': 'شامل کریں',
      'cancel': 'منسوخ',
      'name': 'دوائی کا نام',
      'time': 'وقت',
      'dose': 'خوراک',
      'category': 'وقت کا زمرہ',
      'home': 'ہوم',
      'history': 'تاریخ',
      'settings': 'ترتیبات',
      'dark_mode': 'ڈارک موڈ',
      'language': 'زبان تبدیل کریں',
      'no_medicine': 'کوئی دوائی نہیں',
      'tap_add': '+ دبائیں دوائی شامل کرنے کے لیے',
      'no_history': 'کوئی تاریخ نہیں',
      'reminder': 'یاددہانی',
      'morning': 'صبح',
      'afternoon': 'دوپہر',
      'evening': 'شام',
      'night': 'رات',
      'all': 'سب',
      'taken_action': 'لی گئی ✓',
      'removed_action': 'ہٹائی گئی ✗',
    };
    final english = {
      'title': 'Medicine Reminder',
      'total': 'Total',
      'taken': 'Taken',
      'remaining': 'Remaining',
      'add': 'Add',
      'cancel': 'Cancel',
      'name': 'Medicine Name',
      'time': 'Time (e.g. 8:00 AM)',
      'dose': 'Dose (e.g. 1 tablet)',
      'category': 'Category',
      'home': 'Home',
      'history': 'History',
      'settings': 'Settings',
      'dark_mode': 'Dark Mode',
      'language': 'Switch Language',
      'no_medicine': 'No medicines added!',
      'tap_add': 'Tap + to add medicine',
      'no_history': 'No history yet',
      'reminder': 'Reminder',
      'morning': 'Morning',
      'afternoon': 'Afternoon',
      'evening': 'Evening',
      'night': 'Night',
      'all': 'All',
      'taken_action': 'Taken ✓',
      'removed_action': 'Removed ✗',
    };
    return widget.isUrdu ? (urdu[key] ?? key) : (english[key] ?? key);
  }

  String getCatName(String cat) {
    final map = {
      'Morning': t('morning'),
      'Afternoon': t('afternoon'),
      'Evening': t('evening'),
      'Night': t('night'),
      'All': t('all'),
    };
    return map[cat] ?? cat;
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: categories.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<Medicine> getFiltered(String category) {
    if (category == 'All') return medicines;
    return medicines.where((m) => m.category == category).toList();
  }

  void addMedicine() {
    if (nameController.text.isEmpty) return;
    final med = Medicine(
      name: nameController.text,
      time: timeController.text,
      dose: doseController.text,
      category: selectedCategory,
    );
    setState(() {
      medicines.add(med);
      history.insert(
        0,
        HistoryEntry(
          medicineName: med.name,
          action: 'Added ➕',
          time: DateTime.now(),
        ),
      );
      nameController.clear();
      timeController.clear();
      doseController.clear();
      selectedCategory = 'Morning';
    });
    Navigator.pop(context);
    _showReminder(med.name, med.time);
  }

  void deleteMedicine(Medicine med) {
    setState(() {
      medicines.remove(med);
      history.insert(
        0,
        HistoryEntry(
          medicineName: med.name,
          action: t('removed_action'),
          time: DateTime.now(),
        ),
      );
    });
  }

  void toggleTaken(Medicine med) {
    setState(() {
      med.taken = !med.taken;
      history.insert(
        0,
        HistoryEntry(
          medicineName: med.name,
          action: med.taken ? t('taken_action') : 'Undone ↩',
          time: DateTime.now(),
        ),
      );
    });
  }

  void _showReminder(String name, String time) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
        content: Row(
          children: [
            const Icon(Icons.notifications_active, color: Colors.white),
            const SizedBox(width: 10),
            Text(
              '🔔 ${t('reminder')}: $name ${widget.isUrdu ? 'بجے' : 'at'} $time',
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  void showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          title: Text(t('add')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: t('name'),
                    prefixIcon: const Icon(Icons.medication),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: timeController,
                  decoration: InputDecoration(
                    labelText: t('time'),
                    prefixIcon: const Icon(Icons.access_time),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: doseController,
                  decoration: InputDecoration(
                    labelText: t('dose'),
                    prefixIcon: const Icon(Icons.circle),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(t('category'),
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children:
                      ['Morning', 'Afternoon', 'Evening', 'Night'].map((cat) {
                    final isSel = selectedCategory == cat;
                    return ChoiceChip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(categoryIcons[cat],
                              size: 16,
                              color:
                                  isSel ? Colors.white : categoryColors[cat]),
                          const SizedBox(width: 4),
                          Text(getCatName(cat)),
                        ],
                      ),
                      selected: isSel,
                      selectedColor: categoryColors[cat],
                      labelStyle: TextStyle(color: isSel ? Colors.white : null),
                      onSelected: (_) {
                        setDialog(() => selectedCategory = cat);
                        setState(() => selectedCategory = cat);
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t('cancel')),
            ),
            ElevatedButton(
              onPressed: addMedicine,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child:
                  Text(t('add'), style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // ========== MEDICINE LIST TAB ==========
  Widget buildMedicineList(String category) {
    final list = getFiltered(category);
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(categoryIcons[category],
                size: 70, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(t('no_medicine'),
                style: const TextStyle(color: Colors.grey, fontSize: 16)),
            Text(t('tap_add'), style: const TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final med = list[index];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 10),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor:
                  med.taken ? Colors.green : categoryColors[med.category],
              child: Icon(
                med.taken ? Icons.check : categoryIcons[med.category],
                color: Colors.white,
              ),
            ),
            title: Text(
              med.name,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                decoration: med.taken ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: Row(
              children: [
                const Icon(Icons.access_time, size: 13, color: Colors.grey),
                const SizedBox(width: 3),
                Text(med.time, style: const TextStyle(fontSize: 12)),
                const SizedBox(width: 8),
                const Icon(Icons.medication, size: 13, color: Colors.grey),
                const SizedBox(width: 3),
                Text(med.dose, style: const TextStyle(fontSize: 12)),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    med.taken ? Icons.undo : Icons.check_circle_outline,
                    color: med.taken ? Colors.grey : Colors.green,
                  ),
                  onPressed: () => toggleTaken(med),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => deleteMedicine(med),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ========== HISTORY PAGE ==========
  Widget buildHistoryPage() {
    if (history.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 70, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(t('no_history'),
                style: const TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final h = history[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor:
                  h.action.contains('✓') || h.action.contains('Added')
                      ? Colors.green
                      : Colors.red,
              child: Icon(
                h.action.contains('✓') || h.action.contains('Added')
                    ? Icons.check
                    : Icons.close,
                color: Colors.white,
                size: 18,
              ),
            ),
            title: Text(h.medicineName,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(h.action),
            trailing: Text(
              '${h.time.hour}:${h.time.minute.toString().padLeft(2, '0')}',
              style: const TextStyle(color: Colors.grey),
            ),
          ),
        );
      },
    );
  }

  // ========== SETTINGS PAGE ==========
  Widget buildSettingsPage() {
    final appState = MedicineReminderApp.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: SwitchListTile(
            secondary: const Icon(Icons.dark_mode, color: Colors.indigo),
            title: Text(t('dark_mode')),
            value: appState?.isDarkMode ?? false,
            onChanged: (_) => appState?.toggleDark(),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: SwitchListTile(
            secondary: const Icon(Icons.language, color: Colors.green),
            title: Text(t('language')),
            subtitle: Text(widget.isUrdu ? 'اردو' : 'English'),
            value: widget.isUrdu,
            onChanged: (_) => appState?.toggleLang(),
          ),
        ),
        const SizedBox(height: 20),
        Card(
          color: Colors.blue.shade50,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Icon(Icons.medication, size: 40, color: Colors.blue),
                SizedBox(height: 8),
                Text('Medicine Reminder',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('Version 1.0.0', style: TextStyle(color: Colors.grey)),
                SizedBox(height: 4),
                Text('Stay healthy! 💊', style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ========== MAIN BUILD ==========
  @override
  Widget build(BuildContext context) {
    final appState = MedicineReminderApp.of(context);
    int takenCount = medicines.where((m) => m.taken).length;

    final pages = [
      // HOME TAB
      Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            color: Colors.blue.withOpacity(0.1),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _statCard(t('total'), '${medicines.length}', Colors.blue),
                _statCard(t('taken'), '$takenCount', Colors.green),
                _statCard(t('remaining'), '${medicines.length - takenCount}',
                    Colors.orange),
              ],
            ),
          ),
          TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: categories
                .map((cat) => Tab(
                      child: Row(
                        children: [
                          Icon(categoryIcons[cat], size: 16),
                          const SizedBox(width: 4),
                          Text(getCatName(cat)),
                        ],
                      ),
                    ))
                .toList(),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children:
                  categories.map((cat) => buildMedicineList(cat)).toList(),
            ),
          ),
        ],
      ),
      // HISTORY TAB
      buildHistoryPage(),
      // SETTINGS TAB
      buildSettingsPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Text(
          t('title'),
          style:
              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              (appState?.isDarkMode ?? false)
                  ? Icons.light_mode
                  : Icons.dark_mode,
              color: Colors.white,
            ),
            onPressed: () => appState?.toggleDark(),
          ),
        ],
      ),
      body: pages[_bottomIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _bottomIndex,
        onTap: (i) => setState(() => _bottomIndex = i),
        selectedItemColor: Colors.blue,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: t('home'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.history),
            label: t('history'),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: t('settings'),
          ),
        ],
      ),
      floatingActionButton: _bottomIndex == 0
          ? FloatingActionButton(
              onPressed: showAddDialog,
              backgroundColor: Colors.blue,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  Widget _statCard(String label, String value, Color color) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
