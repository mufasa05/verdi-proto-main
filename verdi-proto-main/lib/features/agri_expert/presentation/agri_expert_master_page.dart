import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/enums/verdi_screen.dart';
import '../../../state/app_state.dart';
import '../../../state/chat_state.dart';
import '../data/agri_expert_models.dart';
import '../state/agri_expert_state.dart';

String _maskNationalId(String nationalId) {
  final trimmed = nationalId.trim();
  if (trimmed.isEmpty) return '••••';
  if (trimmed.length <= 7) {
    final visible = trimmed.length > 4 ? trimmed.substring(trimmed.length - 4) : trimmed;
    return '••••$visible';
  }
  return '••••${trimmed.substring(trimmed.length - 7)}';
}

class AgriExpertMasterPage extends ConsumerStatefulWidget {
  const AgriExpertMasterPage({super.key});

  @override
  ConsumerState<AgriExpertMasterPage> createState() => _AgriExpertMasterPageState();
}

class _AgriExpertMasterPageState extends ConsumerState<AgriExpertMasterPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    final initialTab = ref.read(expertExtensionTabProvider).clamp(0, 3);
    _tabController = TabController(length: 4, vsync: this, initialIndex: initialTab);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging && mounted) {
        final current = ref.read(expertExtensionTabProvider);
        if (current != _tabController.index) {
          ref.read(expertExtensionTabProvider.notifier).state = _tabController.index;
        }
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appStateProvider);
    final persona = appState.expertPersona;
    final expertState = ref.watch(agriExpertProvider);
    final profile = expertState.profile.copyWith(activePersona: persona);

    ref.listen<int>(expertExtensionTabProvider, (previous, next) {
      final target = next.clamp(0, 3);
      if (_tabController.index != target) {
        _tabController.animateTo(target);
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                child: ExpertCompactHeaderBanner(profile: profile, persona: persona),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
                TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  labelColor: const Color(0xFF0F766E),
                  unselectedLabelColor: const Color(0xFF64748B),
                  indicatorColor: const Color(0xFF0F766E),
                  indicatorWeight: 3,
                  labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 13),
                  unselectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13),
                  tabs: const [
                    Tab(
                      icon: Icon(Icons.dashboard_outlined, size: 18),
                      text: 'Ward Operations & Sync',
                    ),
                    Tab(
                      icon: Icon(Icons.biotech_outlined, size: 18),
                      text: 'Diagnostics & GIS Rx',
                    ),
                    Tab(
                      icon: Icon(Icons.cell_tower, size: 18),
                      text: 'Emergency Broadcaster',
                    ),
                    Tab(
                      icon: Icon(Icons.forum_outlined, size: 18),
                      text: 'Community Q&A',
                    ),
                  ],
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildWardOperationsAndSyncTab(context, profile, persona, expertState),
            _buildDiagnosticAndRxTab(context, expertState),
            _buildEmergencyBroadcasterTab(context, expertState),
            _buildCommunityAndKnowledgeTab(context, expertState),
          ],
        ),
      ),
    );
  }

  Widget _buildWardOperationsAndSyncTab(
    BuildContext context,
    AgriExpertProfile profile,
    ExpertPersona persona,
    AgriExpertState state,
  ) {
    switch (persona) {
      case ExpertPersona.independentConsultant:
        return _buildIndependentConsultantDesk(context, state);
      case ExpertPersona.governmentExtension:
        return _buildGovernmentWardOperationsDesk(context, state);
      case ExpertPersona.companyAgronomist:
        return _buildCorporateAgronomistDesk(context, state);
    }
  }

  // 👤 1. Independent Consultant Desk
  Widget _buildIndependentConsultantDesk(BuildContext context, AgriExpertState state) {
    final clients = state.consultantClients;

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
                  Text(
                    'Private Advisory CRM & Retainer Management',
                    style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
                  ),
                  const Text('Manage commercial farm retainers, automated VAT billing, and whitelabel reports', style: TextStyle(fontSize: 12.5, color: Color(0xFF334155), fontWeight: FontWeight.w600)),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddClientDialog(context),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add Client'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (clients.isEmpty)
            _buildEmptyStateCard(
              icon: Icons.business_center_outlined,
              title: 'No Private Retainer Clients Yet',
              description: 'When commercial estates book your agronomic retainers or precision advisory packages, their billing and SLA status will appear here.',
            )
          else
            ...clients.map((c) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 0,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: const Color(0xFF10B981).withOpacity(0.12), shape: BoxShape.circle),
                          child: const Icon(Icons.agriculture, color: Color(0xFF059669), size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.clientName, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A))),
                              Text('${c.estateName} • ${c.hectarage.toStringAsFixed(0)} Ha (${c.primaryCrops})', style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155), fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFA7F3D0))),
                          child: Text('\$${c.monthlyBillingUsd.toStringAsFixed(0)} / mo', style: const TextStyle(color: Color(0xFF065F46), fontWeight: FontWeight.bold, fontSize: 13)),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.shield_outlined, size: 15, color: Color(0xFF059669)),
                            const SizedBox(width: 4),
                            Text(c.slaStatus, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF059669))),
                          ],
                        ),
                        Text('Last Physical Visit: ${c.lastVisitDate}', style: const TextStyle(fontSize: 12, color: Color(0xFF1E293B), fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ],
                ),
              ),
            )),
        ],
      ),
    );
  }

  // 🏛️ 2. Government Ward Operations & Offline Survey Sync Tab
  Widget _buildGovernmentWardOperationsDesk(BuildContext context, AgriExpertState state) {
    final records = state.offlineRecords;
    final unsynced = records.where((r) => !r.isSyncedToCloud).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Consolidated Field Tools & Ministry Link Strip
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Agritex Ward Operations & Field Telemetry',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      'Wards 4, 5, 7 • Mazowe Corridor • Quick field & scouting modules',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => ref.read(appStateProvider.notifier).setNavIndex(11),
                      icon: const Icon(Icons.agriculture_outlined, size: 15),
                      label: const Text('Field Operations'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => ref.read(appStateProvider.notifier).setNavIndex(10),
                      icon: const Icon(Icons.flight_takeoff_outlined, size: 15),
                      label: const Text('Drone Scouting'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => ref.read(appStateProvider.notifier).setNavIndex(20),
                      icon: const Icon(Icons.satellite_alt_outlined, size: 15),
                      label: const Text('Satellite Analysis'),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => ref.read(appStateProvider.notifier).setRole(UserRole.government),
                      icon: const Icon(Icons.account_balance_outlined, size: 15),
                      label: const Text('Open Ministry Hub'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Offline inspection buffer (Prominent)
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rural Offline Field Survey Buffer',
                    style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
                  ),
                  Text(
                    unsynced > 0
                        ? '$unsynced offline ward records queued for Agritex national cloud'
                        : 'All offline field inspection records synchronized',
                    style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF64748B)),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: state.isOfflineSyncing ? null : () => ref.read(agriExpertProvider.notifier).syncAllOfflineRecords(),
                icon: state.isOfflineSyncing
                    ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.cloud_sync_outlined, size: 16),
                label: Text(state.isOfflineSyncing ? 'Syncing...' : 'Sync to National Cloud'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (records.isEmpty)
            _buildEmptyStateCard(
              icon: Icons.wifi_off_outlined,
              title: 'No Offline Field Surveys Stored',
              description: 'Conduct field inspections in low-connectivity areas. Records will automatically cache locally and sync to the Agritex central registry.',
            )
          else
            ...records.map((r) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: r.isSyncedToCloud ? const Color(0xFFECFDF5) : const Color(0xFFFEF3C7),
                  child: Icon(
                    r.isSyncedToCloud ? Icons.cloud_done : Icons.cloud_off,
                    color: r.isSyncedToCloud ? const Color(0xFF059669) : const Color(0xFFD97706),
                    size: 20,
                  ),
                ),
                title: Text('${r.farmerName} • ${r.cropType}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: Text(
                  'National ID: ${_maskNationalId(r.farmerNationalId)} • ${r.wardNumber}\nObservation: ${r.observedPest}',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF334155), fontWeight: FontWeight.w500),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(r.recordedAt, style: const TextStyle(fontSize: 11.5, color: Color(0xFF334155), fontWeight: FontWeight.bold)),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: r.isSyncedToCloud ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        r.isSyncedToCloud ? 'Synced' : 'Queued',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: r.isSyncedToCloud ? const Color(0xFF15803D) : const Color(0xFFB45309),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )),
        ],
      ),
    );
  }

  // 📡 Dedicated Emergency Mass SMS & Voice Broadcaster Tab
  Widget _buildEmergencyBroadcasterTab(BuildContext context, AgriExpertState state) {
    final alerts = state.extensionAlerts;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Emergency Mass SMS & Voice Broadcaster',
                    style: GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A)),
                  ),
                  Text(
                    'Dispatch ward-wide pest warnings, frost advisories & Shona voice-notes',
                    style: GoogleFonts.inter(fontSize: 12.5, color: const Color(0xFF64748B)),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () => _showBroadcastDialog(context),
                icon: const Icon(Icons.cell_tower, size: 16),
                label: const Text('New Broadcast'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD97706),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (alerts.isEmpty)
            _buildEmptyStateCard(
              icon: Icons.campaign_outlined,
              title: 'No Emergency Alerts Dispatched',
              description: 'Broadcast instant pest outbreak warnings and frost alerts to thousands of registered smallholders via SMS and native voice-notes.',
            )
          else
            ...alerts.map((a) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              child: ListTile(
                leading: const CircleAvatar(backgroundColor: Color(0xFFFEE2E2), child: Icon(Icons.warning_amber, color: Color(0xFFDC2626))),
                title: Text(a.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: Text('${a.targetWardDistrict} • Recipients: ${a.recipientFarmersCount} Farmers • Channel: ${a.channel}', style: const TextStyle(fontSize: 12, color: Color(0xFF334155), fontWeight: FontWeight.w500)),
                trailing: Text(a.sentAt, style: const TextStyle(fontSize: 11.5, color: Color(0xFF334155), fontWeight: FontWeight.bold)),
              ),
            )),
        ],
      ),
    );
  }

  // 🏢 3. Corporate Agronomist Desk
  Widget _buildCorporateAgronomistDesk(BuildContext context, AgriExpertState state) {
    final tasks = state.corporateTasks;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Air-Gapped Firewall Header
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF5FF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE9D5FF)),
            ),
            child: Row(
              children: const [
                Icon(Icons.shield, color: Color(0xFF7C3AED), size: 22),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Corporate Data Firewall Active: Outgrower contract data and proprietary fertilizer blends are isolated from public/independent consultant visibility.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF5B21B6), fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Text('Priority Outgrower Task Dispatches (2h Emergency SLA)', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          if (tasks.isEmpty)
            _buildEmptyStateCard(
              icon: Icons.assignment_outlined,
              title: 'No Active Corporate Dispatches',
              description: 'Urgent pest anomalies reported by contracted outgrower scheme farmers will route to this dashboard for rapid field dispatch.',
            )
          else
            ...tasks.map((t) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: const Color(0xFFFEE2E2), borderRadius: BorderRadius.circular(6)),
                          child: Text(t.urgency, style: const TextStyle(color: Color(0xFFDC2626), fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(t.outgrowerBlock, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: const Color(0xFFF3E8FF), borderRadius: BorderRadius.circular(6)),
                          child: Text(t.status, style: const TextStyle(color: Color(0xFF7C3AED), fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text('Contract Farmer: ${t.farmerName} • Crop: ${t.targetCrop}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('Issue: ${t.issueReported}', style: const TextStyle(fontSize: 12.5, color: Color(0xFF1E293B), fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        children: [
                          const Icon(Icons.inventory_2_outlined, size: 16, color: Color(0xFF7C3AED)),
                          const SizedBox(width: 6),
                          Expanded(child: Text('Central Warehouse Match: ${t.inStockWarehouseSku}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF5B21B6)))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // TAB 2: DIAGNOSTICS & GIS RX PAD
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildDiagnosticAndRxTab(BuildContext context, AgriExpertState state) {
    final cases = state.diagnosticCases;
    final prescriptions = state.prescriptions;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Diagnostic Cases & Geospatial Pinpointer', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800)),
              ElevatedButton.icon(
                onPressed: () => _showIssuePrescriptionDialog(context),
                icon: const Icon(Icons.edit_note, size: 16),
                label: const Text('Issue Digital Rx'),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (cases.isEmpty && prescriptions.isEmpty)
            _buildEmptyStateCard(
              icon: Icons.biotech_outlined,
              title: 'No Diagnostic Cases Analyzed',
              description: 'Upload leaf scan photos or review crop pathology alerts. You can pinpoint anomalies directly on the GIS geospatial map and issue digital prescriptions.',
            )
          else ...[
            ...cases.map((d) => Card(
              margin: const EdgeInsets.only(bottom: 12),
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(backgroundColor: Color(0xFFFEE2E2), child: Icon(Icons.bug_report, color: Color(0xFFDC2626))),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(d.detectedAnomaly, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                              Text('${d.farmerName} • ${d.farmName} (${d.district})', style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155), fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: const Color(0xFFDC2626).withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                          child: Text('${(d.aiConfidenceScore * 100).toStringAsFixed(0)}% Match', style: const TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.bold, fontSize: 11)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('Symptoms: ${d.symptomDescription}', style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B), fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    // Geospatial GPS coordinates bar
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: const Color(0xFFF0FDF4), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFBBF7D0))),
                      child: Row(
                        children: [
                          const Icon(Icons.pin_drop, color: Color(0xFF16A34A), size: 16),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Geospatial Anomaly GPS: ${d.gpsLat.toStringAsFixed(4)}, ${d.gpsLng.toStringAsFixed(4)} (${d.district})',
                              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF166534)),
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              ref.read(appStateProvider.notifier).setNavIndex(13); // Jump to Geospatial map
                            },
                            child: const Text('View on GIS Map →', style: TextStyle(color: Color(0xFF16A34A), fontSize: 11.5, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )),
          ],
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // TAB 5: COMMUNITY HUB & Q&A
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildCommunityAndKnowledgeTab(BuildContext context, AgriExpertState state) {
    final posts = state.communityPosts;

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
                  Text('Cross-Stakeholder Agri Community', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w800)),
                  const Text('Post agronomic field updates, answer farmer questions, and publish bulletins', style: TextStyle(fontSize: 12.5, color: Color(0xFF334155), fontWeight: FontWeight.w600)),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () => _showCreateCommunityPostDialog(context),
                icon: const Icon(Icons.post_add, size: 16),
                label: const Text('Post Update'),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (posts.isEmpty)
            _buildEmptyStateCard(
              icon: Icons.forum_outlined,
              title: 'No Community Bulletins Yet',
              description: 'Publish your first agronomy field update to advise farmers on crop scouting, fertilizer timing, and pest management.',
            )
          else
            ...posts.map((p) => Card(
              margin: const EdgeInsets.only(bottom: 14),
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: const Color(0xFF16A34A).withOpacity(0.12),
                          child: const Icon(Icons.person, color: Color(0xFF16A34A)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(p.authorName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                  const SizedBox(width: 6),
                                  if (p.isVerifiedByState)
                                    const Icon(Icons.verified, color: Color(0xFFD97706), size: 15),
                                ],
                              ),
                              Text('${p.authorRoleTitle} • ${p.districtLocation} • ${p.timestamp}', style: const TextStyle(fontSize: 12, color: Color(0xFF334155), fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(6)),
                          child: Text(p.cropCategory, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(p.title, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(p.content, style: const TextStyle(fontSize: 13, color: Color(0xFF334155), height: 1.4)),
                    const Divider(height: 24),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.thumb_up_alt_outlined, size: 18, color: Color(0xFF16A34A)),
                          onPressed: () => ref.read(agriExpertProvider.notifier).upvoteCommunityPost(p.id),
                        ),
                        Text('${p.upvotes} Upvotes', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF16A34A))),
                        const Spacer(),
                        Text('${p.comments.length} Comments', style: const TextStyle(fontSize: 12.5, color: Color(0xFF1E293B), fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            )),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // DIALOGS & ACTION MODALS
  // ───────────────────────────────────────────────────────────────────────────
  void _showCreateCommunityPostDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
    String crop = 'Maize & Cereals';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Post Community Field Bulletin'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Bulletin Title', hintText: 'e.g. Fall Armyworm Alert'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: contentCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Agronomic Guidance & Advisory', hintText: 'Detail steps farmers should take...'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final post = CommunityPost(
                id: 'POST-${DateTime.now().millisecondsSinceEpoch % 1000}',
                authorName: 'Dr. Nyasha Sibanda',
                authorRoleTitle: 'Agronomy Specialist',
                cropCategory: crop,
                districtLocation: 'Mashonaland',
                title: titleCtrl.text.trim().isNotEmpty ? titleCtrl.text.trim() : 'Field Advisory Update',
                content: contentCtrl.text.trim().isNotEmpty ? contentCtrl.text.trim() : 'Routine crop scouting advisory.',
                timestamp: 'Just now',
              );
              ref.read(agriExpertProvider.notifier).addCommunityPost(post);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Update posted to Community Hub! 🌾')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
            child: const Text('Post Bulletin'),
          ),
        ],
      ),
    );
  }

  void _showBroadcastDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final wardCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Dispatch Emergency Mass Alert'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Alert Heading')),
            const SizedBox(height: 10),
            TextField(controller: wardCtrl, decoration: const InputDecoration(labelText: 'Target Wards (e.g. Ward 4 & 5)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final alert = ExtensionBroadcastAlert(
                id: 'ALR-${DateTime.now().millisecondsSinceEpoch % 1000}',
                title: titleCtrl.text.trim().isNotEmpty ? titleCtrl.text.trim() : 'Emergency Advisory',
                targetWardDistrict: wardCtrl.text.trim().isNotEmpty ? wardCtrl.text.trim() : 'Mazowe Ward 4',
                recipientFarmersCount: 850,
                alertType: 'Pest Outbreak Alert',
                channel: 'SMS & Voice-Note',
                sentAt: 'Just now',
              );
              ref.read(agriExpertProvider.notifier).broadcastGovernmentAlert(alert);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Emergency SMS Broadcast sent to 850 farmers! 📡')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD97706), foregroundColor: Colors.white),
            child: const Text('Dispatch SMS Broadcast'),
          ),
        ],
      ),
    );
  }

  void _showAddClientDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final estateCtrl = TextEditingController();
    final haCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Onboard Retainer Client'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Farmer / Estate Name')),
            const SizedBox(height: 10),
            TextField(controller: estateCtrl, decoration: const InputDecoration(labelText: 'Location / Estate')),
            const SizedBox(height: 10),
            TextField(controller: haCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Hectarage (Ha)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final client = ConsultantClient(
                id: 'CLI-${DateTime.now().millisecondsSinceEpoch % 1000}',
                clientName: nameCtrl.text.trim().isNotEmpty ? nameCtrl.text.trim() : 'New Client Estate',
                estateName: estateCtrl.text.trim().isNotEmpty ? estateCtrl.text.trim() : 'Mazowe Valley',
                hectarage: double.tryParse(haCtrl.text.trim()) ?? 50.0,
                primaryCrops: 'Maize & Soybeans',
                pricingTier: 'Standard Retainer',
                monthlyBillingUsd: 350.0,
                slaStatus: '24/7 Priority Emergency SLA',
                lastVisitDate: 'Today',
              );
              ref.read(agriExpertProvider.notifier).addConsultantClient(client);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Retainer client onboarded successfully!')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981), foregroundColor: Colors.white),
            child: const Text('Onboard Client'),
          ),
        ],
      ),
    );
  }

  void _showIssuePrescriptionDialog(BuildContext context) {
    final farmerCtrl = TextEditingController();
    final cropCtrl = TextEditingController();
    final condCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Issue Digital Agronomy Prescription'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: farmerCtrl, decoration: const InputDecoration(labelText: 'Farmer Name')),
            const SizedBox(height: 10),
            TextField(controller: cropCtrl, decoration: const InputDecoration(labelText: 'Target Crop')),
            const SizedBox(height: 10),
            TextField(controller: condCtrl, decoration: const InputDecoration(labelText: 'Diagnosed Anomaly / Condition')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final rx = DigitalPrescription(
                id: 'RX-${DateTime.now().millisecondsSinceEpoch % 1000}',
                prescriptionNumber: 'RX-ZW-2026-${DateTime.now().millisecondsSinceEpoch % 1000}',
                farmName: 'Mazowe Field Plot',
                farmerName: farmerCtrl.text.trim().isNotEmpty ? farmerCtrl.text.trim() : 'Farai Mutasa',
                crop: cropCtrl.text.trim().isNotEmpty ? cropCtrl.text.trim() : 'Maize',
                diagnosedCondition: condCtrl.text.trim().isNotEmpty ? condCtrl.text.trim() : 'Fall Armyworm',
                items: const [
                  PrescriptionInputItem(
                    inputName: 'Coragen 200 SC',
                    category: 'Bio-Selective Insecticide',
                    dosagePerHectare: '150 ml / ha',
                    applicationMethod: 'Targeted Whorl Knapsack Spray',
                    phiSafetyDays: '14 Days',
                    safetyWarning: 'Wear PPE.',
                  ),
                ],
                issuingExpert: 'Dr. Nyasha Sibanda',
                createdAt: '2026-08-24',
              );
              ref.read(agriExpertProvider.notifier).issuePrescription(rx);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Digital Rx signed and synced to GIS! 📜')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
            child: const Text('Sign & Issue'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStateCard({required IconData icon, required String title, required String description}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
              child: Icon(icon, size: 36, color: Colors.grey.shade400),
            ),
            const SizedBox(height: 14),
            Text(title, style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF334155))),
            const SizedBox(height: 6),
            Text(description, style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B), height: 1.4), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  _SliverAppBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}

/// Sleek compact single-line green/navy Agritex Officer banner + compact KPI pills
class ExpertCompactHeaderBanner extends ConsumerWidget {
  final AgriExpertProfile profile;
  final ExpertPersona persona;

  const ExpertCompactHeaderBanner({
    super.key,
    required this.profile,
    required this.persona,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isNarrow = MediaQuery.of(context).size.width < 680;
    final officerName = profile.fullName.split('(').first.trim();

    final askVerdiButton = Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      elevation: 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => ref
            .read(appStateProvider.notifier)
            .setNavIndex(VerdiScreen.aiCopilot.pageIndex),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isNarrow ? 12 : 16,
            vertical: isNarrow ? 7 : 9,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.auto_awesome, color: Color(0xFF16A34A), size: 15),
              const SizedBox(width: 6),
              Text(
                'Ask Verdi AI',
                style: GoogleFonts.inter(
                  color: const Color(0xFF0F172A),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isNarrow ? 14 : 20,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF0F766E)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.verified_user_rounded, color: Color(0xFF4ADE80), size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '$officerName • Chief Agronomist',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: isNarrow ? 14 : 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Wards 4, 5, 7 • Mazowe Corridor',
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              askVerdiButton,
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _kpiPill(Icons.chat_bubble_outline, '${profile.completedConsultations} Consults'),
              _kpiPill(Icons.star_outline_rounded, '${profile.clientSatisfactionScore}% Satisfaction'),
              _kpiPill(Icons.military_tech_outlined, '${profile.yearsOfExperience} Yrs Experience'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kpiPill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: const Color(0xFF86EFAC)),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Dedicated full-width Consultations & GPS Visits screen for Top Nav Bar
class AgriExpertConsultationsPage extends ConsumerWidget {
  const AgriExpertConsultationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(appStateProvider);
    final expertState = ref.watch(agriExpertProvider);
    final persona = appState.expertPersona;
    final profile = expertState.profile.copyWith(activePersona: persona);
    final consults = expertState.consultations;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExpertCompactHeaderBanner(profile: profile, persona: persona),
              const SizedBox(height: 18),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Farmer Consultations & GPS Farm Visits',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        '${consults.where((c) => c.status == ConsultationStatus.scheduled).length} active consultations awaiting officer response or sign-off',
                        style: GoogleFonts.inter(
                          fontSize: 12.5,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showScheduleDialog(context, ref),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Schedule Consult'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF16A34A),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (consults.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.videocam_outlined, size: 40, color: Color(0xFF94A3B8)),
                      const SizedBox(height: 10),
                      Text(
                        'No Consultations Scheduled',
                        style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xFF0F172A)),
                      ),
                    ],
                  ),
                )
              else
                ...consults.map((c) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: const Color(0xFF16A34A).withValues(alpha: 0.12),
                              child: Icon(c.type.icon, color: const Color(0xFF16A34A), size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(c.farmerName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                  Text('${c.farmName} • ${c.districtLocation}', style: const TextStyle(fontSize: 12.5, color: Color(0xFF475569), fontWeight: FontWeight.w500)),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: c.status.color.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                c.status.label,
                                style: TextStyle(color: c.status.color, fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 22),
                        Wrap(
                          spacing: 12,
                          runSpacing: 6,
                          alignment: WrapAlignment.spaceBetween,
                          children: [
                            Text('Crop / Livestock: ${c.cropOrLivestock}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                            Text('${c.scheduledDate} (${c.scheduledTimeSlot})', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF2563EB))),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('Field Notes: ${c.summaryNotes}', style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155))),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.end,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () {
                                ref.read(chatProvider.notifier).startOrGetThread(
                                  c.farmerName,
                                  '${c.farmName} • Agritex Advisory',
                                  'Hello ${c.farmerName}, Dr. Nyasha Sibanda following up regarding ${c.cropOrLivestock}.',
                                  'Expert Advisory',
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Advisory message sent to ${c.farmerName}')),
                                );
                              },
                              icon: const Icon(Icons.chat_bubble_outline, size: 15),
                              label: const Text('Reply to Farmer'),
                            ),
                            if (c.status == ConsultationStatus.scheduled)
                              ElevatedButton.icon(
                                onPressed: () {
                                  ref.read(agriExpertProvider.notifier).completeConsultation(c.id);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      backgroundColor: Color(0xFF16A34A),
                                      content: Text('Consultation signed & completed.'),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.check_circle_outline, size: 15),
                                label: const Text('Complete & Sign'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF16A34A),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )),
            ],
          ),
        ),
      ),
    );
  }

  void _showScheduleDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final farmCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Schedule New Consultation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Farmer Name')),
            const SizedBox(height: 10),
            TextField(controller: farmCtrl, decoration: const InputDecoration(labelText: 'Farm Location / Ward')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final session = ConsultationSession(
                id: 'CONS-${DateTime.now().millisecondsSinceEpoch % 1000}',
                farmerName: nameCtrl.text.trim().isNotEmpty ? nameCtrl.text.trim() : 'Farmer T. Hove',
                farmName: farmCtrl.text.trim().isNotEmpty ? farmCtrl.text.trim() : 'Mazowe Ward 4',
                districtLocation: 'Mazowe District',
                cropOrLivestock: 'Maize & Horticulture',
                type: ConsultationType.videoCall,
                scheduledDate: 'Today',
                scheduledTimeSlot: '15:00 - 15:45',
                feeUsd: 0.0,
                status: ConsultationStatus.scheduled,
                summaryNotes: 'Scheduled Agritex ward diagnostic visit.',
              );
              ref.read(agriExpertProvider.notifier).addConsultation(session);
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
            child: const Text('Schedule'),
          ),
        ],
      ),
    );
  }
}

/// Top-Right Profile Modal: Officer Credentials (Verified by State + Request Role Change)
void showExpertCredentialsDialog(BuildContext context, WidgetRef ref) {
  final state = ref.read(agriExpertProvider);
  final persona = ref.read(appStateProvider).expertPersona;
  final profile = state.profile.copyWith(activePersona: persona);

  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          const Icon(Icons.verified_user_rounded, color: Color(0xFF16A34A)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Officer Credentials',
              style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF16A34A).withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.shield, color: Color(0xFFD97706)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'VERIFIED BY STATE • ${profile.agritexOfficerId}',
                            style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 12.5, color: const Color(0xFF15803D)),
                          ),
                          Text(
                            '${profile.fullName} • ${persona.label}',
                            style: GoogleFonts.inter(fontSize: 11.5, color: const Color(0xFF334155)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ...profile.credentials.map(
                (cred) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.badge_outlined, color: Color(0xFF16A34A)),
                  title: Text(cred.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  subtitle: Text('${cred.institution} • ${cred.credentialId} (${cred.yearAwarded})', style: const TextStyle(fontSize: 11.5)),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () {
            Navigator.pop(ctx);
            _showRoleChangeInquiryModal(context, ref, persona);
          },
          child: const Text('Request Role Change'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

void _showRoleChangeInquiryModal(BuildContext context, WidgetRef ref, ExpertPersona currentPersona) {
  final reasonCtrl = TextEditingController();
  final refCtrl = TextEditingController();
  ExpertPersona requested = ExpertPersona.values.firstWhere((p) => p != currentPersona);

  showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: const Text('Request Role / Classification Change'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Current Classification: ${currentPersona.label}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 12),
            DropdownButtonFormField<ExpertPersona>(
              value: requested,
              items: ExpertPersona.values.where((p) => p != currentPersona).map((p) {
                return DropdownMenuItem(value: p, child: Text(p.label));
              }).toList(),
              onChanged: (val) {
                if (val != null) setDialogState(() => requested = val);
              },
              decoration: const InputDecoration(labelText: 'Requested Role', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: refCtrl,
              decoration: const InputDecoration(labelText: 'Accreditation / Agritex ID Ref', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: reasonCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Justification', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final inquiry = PersonaChangeInquiry(
                id: 'INQ-${DateTime.now().millisecondsSinceEpoch % 1000}',
                expertId: 'EXP-01',
                expertName: 'Dr. Nyasha Sibanda',
                currentPersona: currentPersona,
                requestedPersona: requested,
                justification: reasonCtrl.text.trim(),
                accreditationRef: refCtrl.text.trim(),
                submittedAt: 'Just now',
              );
              ref.read(agriExpertProvider.notifier).submitPersonaChangeInquiry(inquiry);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Role change request submitted for verification.')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD97706), foregroundColor: Colors.white),
            child: const Text('Submit Request'),
          ),
        ],
      ),
    ),
  );
}

/// Top-Right Profile Modal: Private Advisory & Wallet Settings
void showExpertPrivateAdvisoryWalletDialog(BuildContext context, WidgetRef ref) {
  final state = ref.read(agriExpertProvider);
  final profile = state.profile;
  final listings = state.serviceListings;

  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          const Icon(Icons.account_balance_wallet_outlined, color: Color(0xFF16A34A)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Private Advisory & Wallet Settings',
              style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF0F172A), Color(0xFF1E293B)]),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Advisory Escrow Balance', style: TextStyle(color: Colors.white70, fontSize: 11.5)),
                        Text(
                          '\$${profile.walletBalanceUsd.toStringAsFixed(2)}',
                          style: GoogleFonts.inter(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Cashout requested to EcoCash / USD Nostro.')),
                        );
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
                      child: const Text('Cashout'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text('Private Consultation Rates', style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 13.5)),
              const SizedBox(height: 6),
              Text('• Remote Consultation: \$${profile.hourlyRateUsd.toStringAsFixed(0)} / hr', style: const TextStyle(fontSize: 12.5)),
              Text('• Physical Farm Visit: \$${profile.farmVisitRateUsd.toStringAsFixed(0)} / visit', style: const TextStyle(fontSize: 12.5)),
              Text('• Monthly Retainer: \$${profile.monthlyRetainerRateUsd.toStringAsFixed(0)} / mo', style: const TextStyle(fontSize: 12.5)),
              const SizedBox(height: 14),
              Text('Published Advisory Listings (${listings.length})', style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 13.5)),
              const SizedBox(height: 6),
              if (listings.isEmpty)
                const Text('No private advisory adverts published yet.', style: TextStyle(fontSize: 12, color: Color(0xFF64748B)))
              else
                ...listings.take(3).map(
                  (l) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.campaign_outlined, size: 18, color: Color(0xFF16A34A)),
                    title: Text(l.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                    subtitle: Text(l.priceUsd > 0 ? '\$${l.priceUsd.toStringAsFixed(0)} ${l.pricingUnit}' : 'Free Extension Service', style: const TextStyle(fontSize: 11.5)),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        ElevatedButton(
          onPressed: () => Navigator.pop(ctx),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}
