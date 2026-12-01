import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../state/app_state.dart';
import '../../../state/farm_operations_state.dart';
import '../../crop_health/presentation/crop_health_page.dart';
import '../../irrigation/presentation/farmer_irrigation_view.dart';
import '../../irrigation/presentation/government_irrigation_view.dart';

/// Unified Farm Operations & Agronomy Hub
/// Features the executive OS layout with panoramic hero banner,
/// top search/weather bar, role-based tabs, and rich Inputs & Inventory Ledger.
class FarmOperationsPage extends ConsumerStatefulWidget {
  const FarmOperationsPage({super.key});

  @override
  ConsumerState<FarmOperationsPage> createState() => _FarmOperationsPageState();
}

class _FarmOperationsPageState extends ConsumerState<FarmOperationsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  static const _green = Color(0xFF16A34A);
  static const _dark = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);
  static const _bg = Color(0xFFF8FAFC);
  static const _cardBorder = Color(0xFFE2E8F0);
  static const _amber = Color(0xFFD97706);
  static const _blue = Color(0xFF2563EB);
  static const _red = Color(0xFFEF4444);

  @override
  void initState() {
    super.initState();
    // Default to tab 4: Inputs & Inventory as requested
    _tabController = TabController(length: 6, vsync: this, initialIndex: 4);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddLivestockDialog() {
    final tagCtrl = TextEditingController();
    final breedCtrl = TextEditingController();
    final weightCtrl = TextEditingController(text: '350');
    final enclosureCtrl = TextEditingController(text: 'Paddock 1');
    final vaccineCtrl = TextEditingController(text: 'Anthrax & Blackquarter');
    final yieldCtrl = TextEditingController(text: '0');
    final notesCtrl = TextEditingController();
    LivestockType selectedType = LivestockType.cattle;
    String selectedGender = 'Female';
    String selectedHealth = 'Healthy';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.pets_rounded, color: _green),
              const SizedBox(width: 8),
              Text('Add Digital Livestock Record', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<LivestockType>(
                  value: selectedType,
                  decoration: const InputDecoration(labelText: 'Species / Animal Type', border: OutlineInputBorder()),
                  items: LivestockType.values
                      .map((t) => DropdownMenuItem(
                            value: t,
                            child: Text(t.name.toUpperCase()),
                          ))
                      .toList(),
                  onChanged: (v) => setDlgState(() => selectedType = v!),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: tagCtrl,
                  decoration: const InputDecoration(labelText: 'Tag / ID Number (e.g. ZW-BR-9901)', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: breedCtrl,
                  decoration: const InputDecoration(labelText: 'Breed or Flock Name', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedGender,
                        decoration: const InputDecoration(labelText: 'Gender', border: OutlineInputBorder()),
                        items: ['Female', 'Male', 'Castrated']
                            .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                            .toList(),
                        onChanged: (v) => setDlgState(() => selectedGender = v!),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: weightCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Weight (kg)', border: OutlineInputBorder()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: selectedHealth,
                  decoration: const InputDecoration(labelText: 'Health Status', border: OutlineInputBorder()),
                  items: ['Healthy', 'Vaccinated', 'Under Treatment', 'Quarantine']
                      .map((h) => DropdownMenuItem(value: h, child: Text(h)))
                      .toList(),
                  onChanged: (v) => setDlgState(() => selectedHealth = v!),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: enclosureCtrl,
                  decoration: const InputDecoration(labelText: 'Paddock / Enclosure Location', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: vaccineCtrl,
                  decoration: const InputDecoration(labelText: 'Last Vaccine Administered', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: yieldCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Daily Output / Yield (Milk L or Eggs/day)', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(labelText: 'Veterinary / Feeding Notes', border: OutlineInputBorder()),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (tagCtrl.text.trim().isEmpty) return;
                ref.read(farmOperationsProvider.notifier).addLivestock(
                      LivestockRecord(
                        id: 'LST-${DateTime.now().millisecondsSinceEpoch}',
                        tagNumber: tagCtrl.text.trim(),
                        nameOrBreed: breedCtrl.text.trim().isEmpty ? 'Livestock' : breedCtrl.text.trim(),
                        type: selectedType,
                        gender: selectedGender,
                        birthOrAcquiredDate: DateTime.now().toIso8601String().split('T').first,
                        weightKg: double.tryParse(weightCtrl.text.trim()) ?? 350.0,
                        healthStatus: selectedHealth,
                        lastVaccinationDate: DateTime.now().toIso8601String().split('T').first,
                        lastVaccineName: vaccineCtrl.text.trim(),
                        dailyYield: double.tryParse(yieldCtrl.text.trim()) ?? 0.0,
                        yieldUnit: selectedType == LivestockType.dairy ? 'L/day' : 'units',
                        enclosureOrPaddock: enclosureCtrl.text.trim(),
                        notes: notesCtrl.text.trim(),
                      ),
                    );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Livestock digital tag registered.'), backgroundColor: _green),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: _green, foregroundColor: Colors.white),
              child: const Text('Save Record'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddInventoryDialog() {
    final nameCtrl = TextEditingController();
    final stockCtrl = TextEditingController(text: '50');
    final threshCtrl = TextEditingController(text: '15');
    final unitCtrl = TextEditingController(text: 'bags (50kg)');
    final costCtrl = TextEditingController(text: '35.00');
    final locCtrl = TextEditingController(text: 'Main Fertilizer Shed A');
    String selectedCat = 'Fertilizer';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.inventory_2_rounded, color: _green),
              const SizedBox(width: 8),
              Text('Log Farm Input / Inventory', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedCat,
                  decoration: const InputDecoration(labelText: 'Input Category', border: OutlineInputBorder()),
                  items: ['Fertilizer', 'Seed', 'Agrochemical', 'Feed', 'Fuel', 'Tool']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setDlgState(() => selectedCat = v!),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Item / Input Name', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: stockCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Quantity in Stock', border: OutlineInputBorder()),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: unitCtrl,
                        decoration: const InputDecoration(labelText: 'Unit (bags, L, kg)', border: OutlineInputBorder()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: threshCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Reorder Min Threshold', border: OutlineInputBorder()),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: costCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Unit Cost (US\$)', border: OutlineInputBorder()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: locCtrl,
                  decoration: const InputDecoration(labelText: 'Storage Location', border: OutlineInputBorder()),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                ref.read(farmOperationsProvider.notifier).addInventoryItem(
                      FarmInventoryItem(
                        id: 'INV-${DateTime.now().millisecondsSinceEpoch}',
                        itemName: nameCtrl.text.trim(),
                        category: selectedCat,
                        currentStock: double.tryParse(stockCtrl.text.trim()) ?? 0.0,
                        minimumThreshold: double.tryParse(threshCtrl.text.trim()) ?? 10.0,
                        unit: unitCtrl.text.trim(),
                        unitCostUsd: double.tryParse(costCtrl.text.trim()) ?? 0.0,
                        storageLocation: locCtrl.text.trim(),
                        expiryDate: '2028-01-01',
                        lastRestockedDate: DateTime.now().toIso8601String().split('T').first,
                      ),
                    );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Farm inventory updated.'), backgroundColor: _green),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: _green, foregroundColor: Colors.white),
              child: const Text('Save Inventory'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddActivityDialog() {
    final activityCtrl = TextEditingController();
    final fieldCtrl = TextEditingController(text: 'Block A');
    final workerCtrl = TextEditingController();
    final equipCtrl = TextEditingController(text: 'Tractor & Implement');
    final inputsCtrl = TextEditingController();
    final obsCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.assignment_outlined, color: _green),
            const SizedBox(width: 8),
            Text('Log Farm Activity / Task', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: activityCtrl,
                decoration: const InputDecoration(labelText: 'Activity Name (e.g. Planting, Spraying, Harvest)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: fieldCtrl,
                decoration: const InputDecoration(labelText: 'Field / Plot / Zone Location', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: workerCtrl,
                decoration: const InputDecoration(labelText: 'Assigned Operator / Team', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: equipCtrl,
                decoration: const InputDecoration(labelText: 'Equipment / Machinery Used', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: inputsCtrl,
                decoration: const InputDecoration(labelText: 'Inputs Consumed (Fertilizer, Diesel, etc.)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: obsCtrl,
                decoration: const InputDecoration(labelText: 'Agronomic Observations', border: OutlineInputBorder()),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (activityCtrl.text.trim().isEmpty) return;
              ref.read(farmOperationsProvider.notifier).addActivity(
                    FarmActivityRecord(
                      id: 'ACT-${DateTime.now().millisecondsSinceEpoch}',
                      activityType: activityCtrl.text.trim(),
                      fieldOrPlot: fieldCtrl.text.trim(),
                      performedBy: workerCtrl.text.trim().isEmpty ? 'Farm Staff' : workerCtrl.text.trim(),
                      date: 'Today, ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                      equipmentUsed: equipCtrl.text.trim(),
                      inputsUsed: inputsCtrl.text.trim(),
                      observations: obsCtrl.text.trim(),
                      status: 'Completed',
                    ),
                  );
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Farm field activity logged.'), backgroundColor: _green),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: _green, foregroundColor: Colors.white),
            child: const Text('Save Activity'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(appStateProvider).role;
    final farmData = ref.watch(farmOperationsProvider);
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          // ── 1. Top Global Navigation Header ────────────────────────────
          if (isDesktop && role != UserRole.farmer) _buildTopHeader(context),

          // ── 2. Photographic Panoramic Hero Banner ─────────────────────
          _buildHeroBanner(isDesktop: isDesktop),

          // ── 3. Sub-navigation Tabs ────────────────────────────────────
          _buildSubNavTabs(),

          // ── 4. Main Tab Content ───────────────────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(farmData),
                const CropHealthPage(),
                role == UserRole.government
                    ? const GovernmentIrrigationView()
                    : const FarmerIrrigationView(readOnly: false),
                _buildLivestockLogbookTab(farmData),
                _buildInventoryTab(farmData),
                _buildFieldActivitiesTab(farmData),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Top Header with Search, Notification, Weather, and Profile ─────────
  Widget _buildTopHeader(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: _cardBorder, width: 1)),
      ),
      child: Row(
        children: [
          // Search Bar with Ctrl+K shortcut
          Expanded(
            child: Container(
              height: 40,
              constraints: const BoxConstraints(maxWidth: 460),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _cardBorder),
              ),
              child: Row(
                children: [
                  const Icon(LucideIcons.search, size: 16, color: _muted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Search crops, inputs, livestock, or lots...',
                      style: GoogleFonts.inter(fontSize: 13, color: _muted),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: _cardBorder),
                    ),
                    child: Text(
                      'Ctrl + K',
                      style: GoogleFonts.inter(fontSize: 10, color: _muted, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Notification Bell with Red Badge '3'
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(LucideIcons.bell, size: 20, color: _dark),
                tooltip: 'Notifications',
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(
                    color: _red,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      '3',
                      style: TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),

          // Weather Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Row(
              children: [
                const Icon(Icons.wb_sunny_rounded, color: Color(0xFFF59E0B), size: 16),
                const SizedBox(width: 6),
                Text(
                  '23°C',
                  style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.bold, color: _dark),
                ),
                const SizedBox(width: 4),
                Text(
                  'Chiredzi, ZW',
                  style: GoogleFonts.inter(fontSize: 11.5, color: _muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),

          // User Profile Dropdown
          InkWell(
            onTap: () {},
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: _green,
                    child: const Text(
                      'P',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Prince A. Shumba',
                        style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold, color: _dark),
                      ),
                      Text(
                        'Farm Owner',
                        style: GoogleFonts.inter(fontSize: 11, color: _muted),
                      ),
                    ],
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: _muted),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Photographic Panoramic Hero Banner ─────────────────────────────────
  Widget _buildHeroBanner({bool isDesktop = true}) {
    if (!isDesktop) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF062312),
          border: Border(bottom: BorderSide(color: _cardBorder.withOpacity(0.2))),
        ),
        child: Row(
          children: [
            const Icon(Icons.eco_rounded, color: Color(0xFF86EFAC), size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Farm Operations & Agronomy Hub',
                style: GoogleFonts.outfit(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF16A34A).withOpacity(0.3),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFF16A34A), width: 0.8),
              ),
              child: const Text(
                'LIVE OS',
                style: TextStyle(color: Color(0xFF86EFAC), fontSize: 9, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      width: double.infinity,
      height: 100,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/verdi_hero_field.jpg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              const Color(0xFF062312).withOpacity(0.92),
              const Color(0xFF0A331B).withOpacity(0.75),
              const Color(0xFF062312).withOpacity(0.88),
            ],
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final showSlogan = constraints.maxWidth >= 850;
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Farm Operations & Agronomy Hub',
                        style: GoogleFonts.outfit(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.3,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Crops, Irrigation, Livestock Registry, Inputs & Field Logbooks',
                        style: GoogleFonts.inter(
                          fontSize: 12.5,
                          color: Colors.white.withOpacity(0.85),
                          fontWeight: FontWeight.w400,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (showSlogan) ...[
                  const SizedBox(width: 16),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.eco_rounded, color: Color(0xFF86EFAC), size: 18),
                      const SizedBox(width: 6),
                      Text(
                        'Healthy Farms  |  Productive Communities  |  A Sustainable Future',
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          color: const Color(0xFFDCFCE7),
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  // ── Modern Pill/Tab Bar ────────────────────────────────────────────────
  Widget _buildSubNavTabs() {
    final tabs = [
      ('Overview', LucideIcons.home, 0),
      ('Crop Health & AI', LucideIcons.leaf, 1),
      ('Smart Irrigation', LucideIcons.droplets, 2),
      ('Livestock Logbook', LucideIcons.pawPrint, 3),
      ('Inputs & Inventory', LucideIcons.package, 4),
      ('Field Activities', LucideIcons.calendar, 5),
    ];

    return Container(
      height: 52,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: _cardBorder, width: 1)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: tabs.map((t) {
            final isSelected = _tabController.index == t.$3;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                onTap: () => _tabController.animateTo(t.$3),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFDCFCE7) : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? _green : Colors.transparent,
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        t.$2,
                        size: 15,
                        color: isSelected ? _green : _muted,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        t.$1,
                        style: GoogleFonts.inter(
                          fontSize: 12.5,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? _green : const Color(0xFF334155),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ── 1. Overview Tab ────────────────────────────────────────────────────
  Widget _buildOverviewTab(FarmOperationsState state) {
    final lowStockItems = state.inventory.where((i) => i.isLowStock).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 650;
            return GridView.count(
              crossAxisCount: isMobile ? 2 : 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: isMobile ? 1.4 : 1.7,
              children: [
                _buildMetricCard('Live Livestock', '${state.livestock.length} Heads', 'Cattle, Goats, Poultry', Icons.pets, _green, () => _tabController.animateTo(3)),
                _buildMetricCard('Input Inventory', '${state.inventory.length} Items', '${lowStockItems.length} Low-Stock alerts', Icons.inventory_2, _blue, () => _tabController.animateTo(4)),
                _buildMetricCard('Crop Health Status', '94% Optimal', 'NDVI 0.76 (Healthy)', Icons.eco, _green, () => _tabController.animateTo(1)),
                _buildMetricCard('Smart Irrigation', '3 Zones Active', 'Solar Pumps Online', Icons.water_drop, Colors.cyan, () => _tabController.animateTo(2)),
              ],
            );
          }),
          const SizedBox(height: 20),
          Text('Farm Operations Quick Launch', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: _dark)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionCard(
                  'Crop Health Diagnostics',
                  'Run AI pest scans, NDVI satellite scans and blight analysis',
                  Icons.biotech_rounded,
                  _green,
                  () => _tabController.animateTo(1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionCard(
                  'Smart Irrigation Controls',
                  'Manage automated valves, soil moisture, and pump schedules',
                  Icons.water_drop_rounded,
                  _blue,
                  () => _tabController.animateTo(2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionCard(
                  'Digital Animal Registry',
                  'Track weights, vaccines, dairy yields and tag histories',
                  Icons.pets_rounded,
                  _amber,
                  () => _tabController.animateTo(3),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionCard(
                  'Inputs & Field Logbook',
                  'Fertilizer stocks, seeds, agrochemicals, and labor tasks',
                  Icons.assignment_turned_in_rounded,
                  Colors.purple,
                  () => _tabController.animateTo(5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Latest Farm Activity Log', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: _dark)),
              TextButton.icon(
                onPressed: _showAddActivityDialog,
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Log Task'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...state.activities.take(3).map((act) => _buildActivityTile(act)),
        ],
      ),
    );
  }

  // ── 2. Livestock Logbook Tab ────────────────────────────────────────────
  Widget _buildLivestockLogbookTab(FarmOperationsState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Digital Livestock Logbook', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: _dark), overflow: TextOverflow.ellipsis),
                  Text('Electronic ear tag IDs, vaccinations, yields, weights & health records', style: GoogleFonts.inter(fontSize: 12, color: _muted), overflow: TextOverflow.ellipsis),
                ],
              ),
              ElevatedButton.icon(
                onPressed: _showAddLivestockDialog,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Animal'),
                style: ElevatedButton.styleFrom(backgroundColor: _green, foregroundColor: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (state.livestock.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Text('No livestock records found. Tap "Add Animal" to start.', style: TextStyle(color: _muted)),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.livestock.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, idx) {
                final l = state.livestock[idx];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _cardBorder),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _green.withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.pets, color: _green, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(l.tagNumber, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 14, color: _dark)),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: l.healthStatus == 'Healthy' ? _green.withOpacity(0.15) : _amber.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    l.healthStatus,
                                    style: TextStyle(
                                      color: l.healthStatus == 'Healthy' ? _green : _amber,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text('${l.weightKg} kg', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: _dark, fontSize: 13)),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text('${l.nameOrBreed} · ${l.gender} · ${l.enclosureOrPaddock}', style: const TextStyle(fontSize: 12, color: _muted)),
                            const SizedBox(height: 4),
                            Text('💉 Last Vaccine: ${l.lastVaccineName} (${l.lastVaccinationDate})', style: const TextStyle(fontSize: 11.5, color: _dark)),
                            if (l.dailyYield > 0)
                              Text('🥛 Daily Yield: ${l.dailyYield} ${l.yieldUnit}', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: _blue)),
                            if (l.notes.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text('📝 ${l.notes}', style: const TextStyle(fontSize: 11, color: _muted, fontStyle: FontStyle.italic)),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                        onPressed: () => ref.read(farmOperationsProvider.notifier).deleteLivestock(l.id),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  // ── 3. Inputs & Inventory Tab (Exact Match to Screenshot) ────────────────
  Widget _buildInventoryTab(FarmOperationsState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 980;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section Header: Title + Add Stock
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 12,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _green,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: _green.withOpacity(0.25),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(LucideIcons.package, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Inputs & Inventory Ledger',
                            style: GoogleFonts.inter(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: _dark,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Stock thresholds, fertilizers, agrochemicals, feeds & fuel',
                            style: GoogleFonts.inter(fontSize: 12, color: _muted),
                          ),
                        ],
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: _showAddInventoryDialog,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add Stock'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _green,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      textStyle: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 4 Summary KPI Cards
              _buildInventoryKpiRow(),
              const SizedBox(height: 20),

              // Responsive Two-Column Layout (Main List & Right Sidepanel)
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Column: Items List (flex: 7)
                    Expanded(
                      flex: 7,
                      child: _buildInventoryList(state),
                    ),
                    const SizedBox(width: 20),

                    // Right Column: Sidepanel (flex: 3)
                    SizedBox(
                      width: 320,
                      child: _buildRightSidePanel(),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    _buildInventoryList(state),
                    const SizedBox(height: 20),
                    _buildRightSidePanel(),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }

  // ── 4 KPI Summary Cards Row ────────────────────────────────────────────
  Widget _buildInventoryKpiRow() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 700;

        if (isMobile) {
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildKpiCard('Total Items', '6', 'Active stock items', LucideIcons.package, _green, const Color(0xFFDCFCE7)),
              _buildKpiCard('Total Stock Value', 'US\$ 217.40', '↗ +5% vs last week', LucideIcons.banknote, _green, const Color(0xFFDCFCE7)),
              _buildKpiCard('Low Stock Alerts', '1', 'Requires attention', LucideIcons.clock, _red, const Color(0xFFFEE2E2)),
              _buildKpiCard('Total Weight', '190 kg', 'Across all items', LucideIcons.scale, const Color(0xFF0284C7), const Color(0xFFE0F2FE)),
            ],
          );
        }

        return Row(
          children: [
            Expanded(
              child: _buildKpiCard('Total Items', '6', 'Active stock items', LucideIcons.package, _green, const Color(0xFFDCFCE7)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildKpiCard('Total Stock Value', 'US\$ 217.40', '↗ +5% vs last week', LucideIcons.banknote, _green, const Color(0xFFDCFCE7)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildKpiCard('Low Stock Alerts', '1', 'Requires attention', LucideIcons.clock, _red, const Color(0xFFFEE2E2)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildKpiCard('Total Weight', '190 kg', 'Across all items', LucideIcons.scale, const Color(0xFF0284C7), const Color(0xFFE0F2FE)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildKpiCard(String label, String value, String sub, IconData icon, Color iconColor, Color iconBg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(fontSize: 11, color: _muted, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _dark,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  sub,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: sub.contains('+5%') ? _green : (sub.contains('Requires') ? _red : _muted),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Inventory List with Bespoke Cards Matching Image 1 ─────────────────
  Widget _buildInventoryList(FarmOperationsState state) {
    // Exact items from Image 1:
    final items = [
      _InventoryDisplayItem(
        name: 'Compound D Basal Fertilizer',
        category: 'Fertilizer',
        categoryBg: const Color(0xFFDCFCE7),
        categoryColor: _green,
        statusTag: 'IN STOCK',
        isLowStock: false,
        location: 'Main Fertilizer Shed A',
        restocked: '2026-07-15',
        unitCost: 'US\$ 38 / bags (50kg)',
        quantityDisplay: '65 bags (50kg)',
        minThreshold: 'Min: 20',
        imageAsset: 'assets/images/compound_d.jpg',
        iconData: LucideIcons.package,
      ),
      _InventoryDisplayItem(
        name: 'Ammonium Nitrate (AN) Top Dressing',
        category: 'Fertilizer',
        categoryBg: const Color(0xFFDCFCE7),
        categoryColor: _green,
        statusTag: 'LOW STOCK',
        isLowStock: true,
        location: 'Main Fertilizer Shed B',
        restocked: '2026-06-10',
        unitCost: 'US\$ 42 / bags (50kg)',
        quantityDisplay: '12 bags (50kg)',
        minThreshold: 'Min: 25',
        imageAsset: null,
        iconData: LucideIcons.package,
      ),
      _InventoryDisplayItem(
        name: 'SC719 Hybrid Seed Maize',
        category: 'Seed',
        categoryBg: const Color(0xFFE0E7FF),
        categoryColor: const Color(0xFF4F46E5),
        statusTag: null,
        isLowStock: false,
        location: 'Cool Shed Vault #1',
        restocked: '2026-08-01',
        unitCost: 'US\$ 74 / packs (25kg)',
        quantityDisplay: '30 packs (25kg)',
        minThreshold: 'Min: 10',
        imageAsset: null,
        iconData: LucideIcons.sprout,
      ),
      _InventoryDisplayItem(
        name: 'Broiler Starter Crumbles',
        category: 'Feed',
        categoryBg: const Color(0xFFFFEDD5),
        categoryColor: const Color(0xFFC2410C),
        statusTag: null,
        isLowStock: false,
        location: 'Poultry Feed Store',
        restocked: '2026-08-10',
        unitCost: 'US\$ 26.5 / bags (50kg)',
        quantityDisplay: '48 bags (50kg)',
        minThreshold: 'Min: 15',
        imageAsset: null,
        iconData: LucideIcons.wheat,
      ),
      _InventoryDisplayItem(
        name: 'Emamectin Benzoate (Fall Armyworm control)',
        category: 'Agrochemical',
        categoryBg: const Color(0xFFF3E8FF),
        categoryColor: const Color(0xFF7E22CE),
        statusTag: null,
        isLowStock: false,
        location: 'Chemical Store',
        restocked: '2026-07-28',
        unitCost: 'US\$ 15 / Litre',
        quantityDisplay: '8 Litres',
        minThreshold: 'Min: 5',
        imageAsset: null,
        iconData: LucideIcons.flaskConical,
      ),
      _InventoryDisplayItem(
        name: 'Diesel (Fuel)',
        category: 'Fuel',
        categoryBg: const Color(0xFFFEF08A),
        categoryColor: const Color(0xFF854D0E),
        statusTag: null,
        isLowStock: false,
        location: 'Fuel Tank',
        restocked: '2026-06-20',
        unitCost: 'US\$ 1.55 / Litre',
        quantityDisplay: '320 Litres',
        minThreshold: 'Min: 100',
        imageAsset: null,
        iconData: LucideIcons.fuel,
      ),
    ];

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, idx) {
        final it = items[idx];
        return _buildInventoryItemCard(it);
      },
    );
  }

  Widget _buildInventoryItemCard(_InventoryDisplayItem item) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: item.isLowStock ? const Color(0xFFFFF5F5) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: item.isLowStock ? const Color(0xFFFECACA) : _cardBorder,
          width: item.isLowStock ? 1.4 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.015),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left Thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 52,
              height: 52,
              color: const Color(0xFFF1F5F9),
              child: item.imageAsset != null
                  ? Image.asset(item.imageAsset!, fit: BoxFit.cover)
                  : Center(
                      child: Icon(
                        item.iconData,
                        size: 24,
                        color: item.categoryColor,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 14),

          // Central Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title Row with Category & Status Badge
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      item.name,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: _dark,
                      ),
                    ),
                    // Category Tag
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: item.categoryBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.category,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: item.categoryColor,
                        ),
                      ),
                    ),
                    // Status Badge (IN STOCK or LOW STOCK)
                    if (item.statusTag != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: item.isLowStock ? const Color(0xFFFEE2E2) : const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: item.isLowStock ? _red : _green,
                            width: 0.8,
                          ),
                        ),
                        child: Text(
                          item.statusTag!,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: item.isLowStock ? _red : _green,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 5),

                // Location & Restock Date
                Row(
                  children: [
                    const Icon(LucideIcons.mapPin, size: 12, color: _green),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${item.location}  •  Restocked: ${item.restocked}',
                        style: GoogleFonts.inter(fontSize: 11.5, color: _muted),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),

                // Unit Cost
                Text(
                  'Unit Cost: ${item.unitCost}',
                  style: GoogleFonts.inter(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF334155),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),

          // Stock Pill Quantity
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: item.isLowStock ? const Color(0xFFFEE2E2) : const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: item.isLowStock ? const Color(0xFFFECACA) : const Color(0xFFBBF7D0),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  LucideIcons.package,
                  size: 16,
                  color: item.isLowStock ? _red : _green,
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.quantityDisplay,
                      style: GoogleFonts.inter(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: item.isLowStock ? _red : _dark,
                      ),
                    ),
                    Text(
                      item.minThreshold,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: item.isLowStock ? _red.withOpacity(0.8) : _muted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),

          // View Details Button
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: item.isLowStock ? _red : const Color(0xFF0F3B25),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(
              'View Details',
              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 4),

          // 3-dots Menu
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, size: 18, color: _muted),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'edit', child: Text('Update Stock Level')),
              const PopupMenuItem(value: 'usage', child: Text('Record Usage')),
              const PopupMenuItem(value: 'reorder', child: Text('Reorder via Escrow')),
            ],
          ),
        ],
      ),
    );
  }

  // ── Right Side Panel: Quick Actions, Donut Chart, Recent Activity ──────
  Widget _buildRightSidePanel() {
    return Column(
      children: [
        // 1. Quick Actions Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _cardBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.015),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(LucideIcons.zap, size: 16, color: _green),
                  const SizedBox(width: 6),
                  Text(
                    'Quick Actions',
                    style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: _dark),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.2,
                children: [
                  _buildQuickActionTile(
                    'Add Stock',
                    LucideIcons.plusCircle,
                    _green,
                    const Color(0xFFDCFCE7),
                    _showAddInventoryDialog,
                  ),
                  _buildQuickActionTile(
                    'Record Usage',
                    LucideIcons.fileText,
                    _blue,
                    const Color(0xFFDBEAFE),
                    () {},
                  ),
                  _buildQuickActionTile(
                    'View Reports',
                    LucideIcons.barChart3,
                    const Color(0xFF7E22CE),
                    const Color(0xFFF3E8FF),
                    () {},
                  ),
                  _buildQuickActionTile(
                    'Check Alerts',
                    LucideIcons.bell,
                    _red,
                    const Color(0xFFFEE2E2),
                    () {},
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 2. Stock Overview Donut Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _cardBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.015),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Stock Overview',
                style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: _dark),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  // Donut Chart
                  SizedBox(
                    width: 90,
                    height: 90,
                    child: CustomPaint(
                      painter: _StockDonutPainter(
                        inStock: 5,
                        lowStock: 1,
                        outOfStock: 0,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '6',
                              style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800, color: _dark),
                            ),
                            Text(
                              'Items',
                              style: GoogleFonts.inter(fontSize: 10, color: _muted, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),

                  // Legend
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLegendRow('In Stock', '5', _green),
                        const SizedBox(height: 8),
                        _buildLegendRow('Low Stock', '1', _red),
                        const SizedBox(height: 8),
                        _buildLegendRow('Out of Stock', '0', _amber),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 3. Recent Activity Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _cardBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.015),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(LucideIcons.clock, size: 15, color: _muted),
                      const SizedBox(width: 6),
                      Text(
                        'Recent Activity',
                        style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: _dark),
                      ),
                    ],
                  ),
                  Text(
                    'View All',
                    style: GoogleFonts.inter(fontSize: 11.5, color: _green, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildActivityRow(
                'Fertilizer added',
                'Compound D Basal Fertilizer • 50 bags',
                '2 hours ago',
                LucideIcons.plus,
                _green,
                const Color(0xFFDCFCE7),
              ),
              const Divider(height: 16, color: _cardBorder),
              _buildActivityRow(
                'Usage recorded',
                'Maize Seeds • 10 packs',
                '5 hours ago',
                LucideIcons.fileText,
                _blue,
                const Color(0xFFDBEAFE),
              ),
              const Divider(height: 16, color: _cardBorder),
              _buildActivityRow(
                'Low stock alert',
                'Ammonium Nitrate • 12 bags',
                '7 hours ago',
                LucideIcons.bell,
                _red,
                const Color(0xFFFEE2E2),
              ),
              const Divider(height: 16, color: _cardBorder),
              _buildActivityRow(
                'Stock received',
                'Diesel • 320 litres',
                'Yesterday',
                LucideIcons.packageCheck,
                _green,
                const Color(0xFFDCFCE7),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionTile(String title, IconData icon, Color color, Color bg, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _cardBorder),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, size: 14, color: color),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.inter(fontSize: 11.5, fontWeight: FontWeight.bold, color: _dark),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendRow(String label, String count, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.inter(fontSize: 12, color: _muted),
            ),
          ],
        ),
        Text(
          count,
          style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: _dark),
        ),
      ],
    );
  }

  Widget _buildActivityRow(String title, String desc, String time, IconData icon, Color color, Color bg) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: Icon(icon, size: 13, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: _dark),
              ),
              Text(
                desc,
                style: GoogleFonts.inter(fontSize: 11, color: _muted),
              ),
              const SizedBox(height: 2),
              Text(
                time,
                style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFF94A3B8)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── 4. Field Activities Tab ────────────────────────────────────────────
  Widget _buildFieldActivitiesTab(FarmOperationsState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Field Tasks & Machinery Logbook', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: _dark)),
                  Text('Planting, spraying, tractor machinery service & labour records', style: GoogleFonts.inter(fontSize: 12, color: _muted)),
                ],
              ),
              ElevatedButton.icon(
                onPressed: _showAddActivityDialog,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Log Task'),
                style: ElevatedButton.styleFrom(backgroundColor: _amber, foregroundColor: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...state.activities.map((act) => _buildActivityTile(act)),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String mainVal, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: _muted),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(icon, color: color, size: 18),
              ],
            ),
            Text(mainVal, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w900, color: _dark)),
            Text(subtitle, style: TextStyle(fontSize: 10.5, color: color, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionCard(String title, String desc, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _cardBorder),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 13.5, color: _dark)),
                  const SizedBox(height: 2),
                  Text(desc, style: const TextStyle(fontSize: 11, color: _muted), maxLines: 2, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: _muted),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityTile(FarmActivityRecord act) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _amber.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.assignment_turned_in_outlined, color: _amber, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(act.activityType, style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 13.5, color: _dark)),
                    Text(act.date, style: const TextStyle(fontSize: 11, color: _muted)),
                  ],
                ),
                const SizedBox(height: 4),
                Text('📍 ${act.fieldOrPlot} · Operator: ${act.performedBy}', style: const TextStyle(fontSize: 12, color: _muted)),
                if (act.inputsUsed.isNotEmpty)
                  Text('⚙️ Inputs / Equip: ${act.inputsUsed} · ${act.equipmentUsed}', style: const TextStyle(fontSize: 11.5, color: _dark)),
                if (act.observations.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('🌾 Observations: ${act.observations}', style: const TextStyle(fontSize: 11, color: _muted, fontStyle: FontStyle.italic)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Helper model for the rich inventory display matching Image 1
class _InventoryDisplayItem {
  final String name;
  final String category;
  final Color categoryBg;
  final Color categoryColor;
  final String? statusTag;
  final bool isLowStock;
  final String location;
  final String restocked;
  final String unitCost;
  final String quantityDisplay;
  final String minThreshold;
  final String? imageAsset;
  final IconData iconData;

  const _InventoryDisplayItem({
    required this.name,
    required this.category,
    required this.categoryBg,
    required this.categoryColor,
    required this.statusTag,
    required this.isLowStock,
    required this.location,
    required this.restocked,
    required this.unitCost,
    required this.quantityDisplay,
    required this.minThreshold,
    this.imageAsset,
    required this.iconData,
  });
}

/// Custom Donut Painter for the Stock Overview Chart
class _StockDonutPainter extends CustomPainter {
  final int inStock;
  final int lowStock;
  final int outOfStock;

  _StockDonutPainter({
    required this.inStock,
    required this.lowStock,
    required this.outOfStock,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    final total = inStock + lowStock + outOfStock;
    if (total == 0) return;

    final paintBg = Paint()
      ..color = const Color(0xFFF1F5F9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;
    canvas.drawCircle(center, radius, paintBg);

    double startAngle = -3.14159 / 2;

    void drawSegment(int count, Color color) {
      if (count == 0) return;
      final sweepAngle = (count / total) * 2 * 3.14159;
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle + 0.06,
        sweepAngle - 0.12,
        false,
        paint,
      );
      startAngle += sweepAngle;
    }

    drawSegment(inStock, const Color(0xFF16A34A));
    drawSegment(lowStock, const Color(0xFFEF4444));
    drawSegment(outOfStock, const Color(0xFFF59E0B));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
