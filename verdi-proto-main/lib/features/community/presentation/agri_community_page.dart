import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/enums/verdi_screen.dart';
import '../../../state/app_state.dart';
import '../../auth/state/auth_state.dart';
import '../../agri_expert/data/agri_expert_models.dart';
import '../../agri_expert/state/agri_expert_state.dart';

class AgriCommunityPage extends ConsumerStatefulWidget {
  const AgriCommunityPage({super.key});

  @override
  ConsumerState<AgriCommunityPage> createState() => _AgriCommunityPageState();
}

class _AgriCommunityPageState extends ConsumerState<AgriCommunityPage> {
  static const _green = Color(0xFF16A34A);
  static const _dark = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);

  String _selectedCrop = 'All Crops';
  String _selectedStream = 'All Updates';
  final _commentControllers = <String, TextEditingController>{};

  static const List<String> _streams = [
    'All Updates',
    'Govt Awareness',
    'Agri-Experts',
    'Farmers',
  ];

  static const List<String> _crops = [
    'All Crops',
    'Maize & Cereals',
    'Horticulture & Vegetables',
    'Soybeans & Oilseeds',
    'Tobacco',
    'Livestock & Pasture',
  ];

  @override
  void dispose() {
    for (final c in _commentControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  bool _isGovernmentPost(CommunityPost p) {
    final lower = p.authorRoleTitle.toLowerCase();
    final name = p.authorName.toLowerCase();
    return lower.contains('government') ||
        lower.contains('ministry') ||
        lower.contains('agritex') ||
        name.contains('ministry') ||
        name.contains('agritex');
  }

  ({String name, String roleTitle, String roleTag, bool isExpert, bool isStateVerified, String district})
      _currentActorIdentity(WidgetRef ref) {
    final appState = ref.read(appStateProvider);
    final user = ref.read(authStateProvider).user;
    final expertState = ref.read(agriExpertProvider);
    final userName = (user?.fullName ?? '').trim();

    switch (appState.role) {
      case UserRole.government:
        return (
          name: userName.isNotEmpty ? userName : 'Ministry of Agriculture',
          roleTitle: 'Government Awareness • Official Advisory',
          roleTag: 'Govt Awareness',
          isExpert: true,
          isStateVerified: true,
          district: 'National Command',
        );
      case UserRole.expert:
        final isState = appState.expertPersona == ExpertPersona.governmentExtension;
        return (
          name: userName.isNotEmpty ? userName : expertState.profile.fullName.split('(').first.trim(),
          roleTitle: isState ? 'Agritex Extension Officer' : 'Agri-Expert • Private Advisory',
          roleTag: isState ? 'Agritex Officer' : 'Agri-Expert',
          isExpert: true,
          isStateVerified: isState,
          district: expertState.profile.operatingDistrict,
        );
      default:
        return (
          name: userName.isNotEmpty ? userName : 'Tendai Chigodora',
          roleTitle: 'Farmer • Chiredzi District',
          roleTag: 'Farmer',
          isExpert: false,
          isStateVerified: false,
          district: 'Chiredzi, Zimbabwe',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appStateProvider);
    final state = ref.watch(agriExpertProvider);
    final posts = state.communityPosts;
    final alerts = state.extensionAlerts;
    final qnas = state.communityQnAs;
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 720;

    final filtered = posts.where((p) {
      final matchesCrop = _selectedCrop == 'All Crops' || p.cropCategory == _selectedCrop;
      if (!matchesCrop) return false;
      final isGovt = _isGovernmentPost(p);
      switch (_selectedStream) {
        case 'Govt Awareness':
          return isGovt;
        case 'Agri-Experts':
          return p.isExpert && !isGovt;
        case 'Farmers':
          return !p.isExpert;
        default:
          return true;
      }
    }).toList();

    final showStandaloneBack = appState.role != UserRole.farmer;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          // Clean Pinned Header Bar
          Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 14 : 24,
              vertical: 14,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (showStandaloneBack) ...[
                          IconButton(
                            onPressed: () => ref.read(appStateProvider.notifier).setNavIndex(
                                  appState.role == UserRole.government
                                      ? VerdiScreen.government.pageIndex
                                      : (appState.role == UserRole.expert
                                          ? VerdiScreen.agriExpert.pageIndex
                                          : VerdiScreen.home.pageIndex),
                                ),
                            icon: const Icon(Icons.arrow_back_rounded, color: _dark),
                            tooltip: 'Back to Console',
                          ),
                          const SizedBox(width: 4),
                        ],
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: _green.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.groups_2_rounded, color: _green, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'VERDI Agri-Community Hub',
                              style: GoogleFonts.inter(
                                fontSize: isMobile ? 16 : 19,
                                fontWeight: FontWeight.w800,
                                color: _dark,
                              ),
                            ),
                            Text(
                              'Connected updates from Agri-Experts, Government Awareness & Farmers',
                              style: GoogleFonts.inter(
                                fontSize: isMobile ? 11.5 : 12.5,
                                color: _muted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _showAskExpertDialog(context),
                          icon: const Icon(Icons.psychology_outlined, size: 16),
                          label: const Text('Ask Agri-Expert'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF0F766E),
                            side: const BorderSide(color: Color(0xFF0F766E)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () => _showNewPostDialog(context),
                          icon: const Icon(Icons.post_add_rounded, size: 16),
                          label: Text(
                            appState.role == UserRole.government
                                ? 'Publish Awareness'
                                : (appState.role == UserRole.expert
                                    ? 'Post Advisory'
                                    : 'Post Update'),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _green,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Stakeholder Stream Filter Row
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _streams.map((stream) {
                      final isSel = _selectedStream == stream;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            stream,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                              color: isSel ? Colors.white : const Color(0xFF334155),
                            ),
                          ),
                          selected: isSel,
                          selectedColor: _dark,
                          backgroundColor: const Color(0xFFF1F5F9),
                          onSelected: (_) => setState(() => _selectedStream = stream),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),

                // Crop Category Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _crops.map((crop) {
                      final isSel = _selectedCrop == crop;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(
                            crop,
                            style: GoogleFonts.inter(
                              fontSize: 11.5,
                              fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                              color: isSel ? Colors.white : const Color(0xFF334155),
                            ),
                          ),
                          selected: isSel,
                          selectedColor: _green,
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: isSel ? _green : const Color(0xFFE2E8F0),
                          ),
                          onSelected: (_) => setState(() => _selectedCrop = crop),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // Main Scrollable Feed
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 14 : 24,
                vertical: 16,
              ),
              children: [
                // 1. Live Government & Agritex Awareness Strip
                if (alerts.isNotEmpty) ...[
                  _buildGovtAwarenessBanner(context, alerts.first),
                  const SizedBox(height: 16),
                ],

                // 2. Live Expert Q&A Highlight
                if (qnas.isNotEmpty && _selectedStream != 'Govt Awareness') ...[
                  _buildExpertQnaStrip(context, qnas),
                  const SizedBox(height: 16),
                ],

                // 3. Community Feed Posts
                if (filtered.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(36),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.forum_outlined, size: 44, color: Colors.grey.shade400),
                        const SizedBox(height: 10),
                        Text(
                          'No posts matching $_selectedStream • $_selectedCrop',
                          style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: _dark),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Start a conversation or publish an update for farmers, experts, and ministry teams.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(fontSize: 12.5, color: _muted),
                        ),
                      ],
                    ),
                  )
                else
                  ...filtered.map((p) => _buildCommunityPostCard(context, p)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGovtAwarenessBanner(BuildContext context, ExtensionBroadcastAlert latestAlert) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.campaign_rounded, color: Color(0xFFFBBF24), size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD97706),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: const Text(
                        'LIVE GOVT & AGRITEX AWARENESS',
                        style: TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${latestAlert.targetWardDistrict} • ${latestAlert.sentAt}',
                        style: const TextStyle(color: Colors.white70, fontSize: 11),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  latestAlert.title,
                  style: GoogleFonts.inter(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  'Broadcasted to ${latestAlert.recipientFarmersCount} farmers via ${latestAlert.channel}',
                  style: GoogleFonts.inter(color: Colors.white70, fontSize: 11.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () => setState(() => _selectedStream = 'Govt Awareness'),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.white.withValues(alpha: 0.14),
            ),
            child: const Text('View Advisories'),
          ),
        ],
      ),
    );
  }

  Widget _buildExpertQnaStrip(BuildContext context, List<CommunityQnA> qnas) {
    final latest = qnas.first;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFBBF7D0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_rounded, size: 17, color: _green),
              const SizedBox(width: 6),
              Text(
                'Latest Expert Q&A • ${latest.cropTag}',
                style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w800, color: const Color(0xFF15803D)),
              ),
              const Spacer(),
              Text('${qnas.length} Q&As active', style: GoogleFonts.inter(fontSize: 11, color: _muted)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Q (${latest.farmerName}): ${latest.questionTitle}',
            style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: _dark),
          ),
          const SizedBox(height: 4),
          Text(
            latest.expertAnswer.isNotEmpty
                ? '${latest.expertName}: ${latest.expertAnswer}'
                : 'Awaiting Agri-Expert response...',
            style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF334155)),
          ),
        ],
      ),
    );
  }

  Widget _buildCommunityPostCard(BuildContext context, CommunityPost p) {
    _commentControllers.putIfAbsent(p.id, () => TextEditingController());
    final commentCtrl = _commentControllers[p.id]!;
    final isGovt = _isGovernmentPost(p);

    final Color avatarBg = isGovt
        ? const Color(0xFFDBEAFE)
        : (p.isExpert ? _green.withValues(alpha: 0.12) : const Color(0xFFFEF3C7));
    final Color avatarFg = isGovt
        ? const Color(0xFF1D4ED8)
        : (p.isExpert ? _green : const Color(0xFFB45309));
    final IconData avatarIcon = isGovt
        ? Icons.account_balance_rounded
        : (p.isExpert ? Icons.psychology_rounded : Icons.agriculture_rounded);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isGovt ? const Color(0xFFBFDBFE) : const Color(0xFFE2E8F0),
        ),
      ),
      elevation: 0,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: avatarBg,
                  child: Icon(avatarIcon, color: avatarFg, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            p.authorName,
                            style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 14, color: _dark),
                          ),
                          if (isGovt)
                            _roleTagBadge('GOVT AWARENESS', const Color(0xFF1D4ED8), const Color(0xFFDBEAFE))
                          else if (p.isExpert)
                            _roleTagBadge('AGRI-EXPERT', _green, const Color(0xFFDCFCE7))
                          else
                            _roleTagBadge('FARMER', const Color(0xFFB45309), const Color(0xFFFEF3C7)),
                          if (p.isVerifiedByState)
                            _roleTagBadge('STATE VERIFIED', Colors.white, const Color(0xFFD97706)),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${p.authorRoleTitle} • ${p.districtLocation} • ${p.timestamp}',
                        style: GoogleFonts.inter(fontSize: 11.5, color: _muted),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    p.cropCategory,
                    style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: _dark),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              p.title,
              style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: _dark),
            ),
            const SizedBox(height: 6),
            Text(
              p.content,
              style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF334155), height: 1.45),
            ),
            const Divider(height: 22),
            Row(
              children: [
                InkWell(
                  onTap: () => ref.read(agriExpertProvider.notifier).upvoteCommunityPost(p.id),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      children: [
                        const Icon(Icons.thumb_up_alt_outlined, size: 16, color: _green),
                        const SizedBox(width: 6),
                        Text(
                          '${p.upvotes} Upvotes',
                          style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: _green),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Row(
                  children: [
                    const Icon(Icons.chat_bubble_outline, size: 16, color: _muted),
                    const SizedBox(width: 6),
                    Text(
                      '${p.comments.length} Replies',
                      style: GoogleFonts.inter(fontSize: 12, color: _muted, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],
            ),
            if (p.comments.isNotEmpty) ...[
              const SizedBox(height: 10),
              ...p.comments.map(
                (c) => Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            c.authorName,
                            style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 12, color: _dark),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: c.isVerifiedExpert
                                  ? const Color(0xFFDCFCE7)
                                  : const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              c.authorRoleTag,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: c.isVerifiedExpert ? _green : const Color(0xFFB45309),
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(c.timestamp, style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8))),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(c.content, style: GoogleFonts.inter(fontSize: 12.5, color: const Color(0xFF334155))),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: commentCtrl,
                    decoration: InputDecoration(
                      hintText: 'Reply to this discussion (visible to farmers, experts & ministry)...',
                      hintStyle: GoogleFonts.inter(fontSize: 12, color: _muted),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      filled: true,
                      fillColor: const Color(0xFFF1F5F9),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send_rounded, color: _green),
                  tooltip: 'Send Reply',
                  onPressed: () {
                    final text = commentCtrl.text.trim();
                    if (text.isEmpty) return;
                    final actor = _currentActorIdentity(ref);
                    final comment = CommunityComment(
                      id: 'COM-${DateTime.now().millisecondsSinceEpoch % 10000}',
                      authorName: actor.name,
                      authorRoleTag: actor.roleTag,
                      isVerifiedExpert: actor.isExpert,
                      content: text,
                      timestamp: 'Just now',
                    );
                    ref.read(agriExpertProvider.notifier).addCommunityComment(p.id, comment);
                    commentCtrl.clear();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _roleTagBadge(String label, Color fg, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4)),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 9, fontWeight: FontWeight.w800),
      ),
    );
  }

  void _showNewPostDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
    String selectedCrop = 'Maize & Cereals';
    final actor = _currentActorIdentity(ref);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(
            'Post to Community Hub (${actor.roleTag})',
            style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedCrop,
                  decoration: const InputDecoration(
                    labelText: 'Crop / Sector Category',
                    border: OutlineInputBorder(),
                  ),
                  items: _crops
                      .where((c) => c != 'All Crops')
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => selectedCrop = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Title / Subject',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: contentCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Update, Advisory, or Farmer Question',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final post = CommunityPost(
                  id: 'POST-${DateTime.now().millisecondsSinceEpoch % 10000}',
                  authorName: actor.name,
                  authorRoleTitle: actor.roleTitle,
                  isExpert: actor.isExpert,
                  isVerifiedByState: actor.isStateVerified,
                  cropCategory: selectedCrop,
                  districtLocation: actor.district,
                  title: titleCtrl.text.trim().isNotEmpty
                      ? titleCtrl.text.trim()
                      : '${actor.roleTag} Update ($selectedCrop)',
                  content: contentCtrl.text.trim().isNotEmpty
                      ? contentCtrl.text.trim()
                      : 'Shared update on field conditions and crop progress.',
                  timestamp: 'Just now',
                );
                ref.read(agriExpertProvider.notifier).addCommunityPost(post);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: _green,
                    content: Text('Published live to Agri-Community Hub!'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: _green, foregroundColor: Colors.white),
              child: const Text('Publish'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAskExpertDialog(BuildContext context) {
    final questionTitleCtrl = TextEditingController();
    final questionDetailCtrl = TextEditingController();
    String cropTag = 'Tomatoes';
    final actor = _currentActorIdentity(ref);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(
            'Ask a Verified Agri-Expert',
            style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: cropTag,
                  decoration: const InputDecoration(
                    labelText: 'Crop / Livestock Topic',
                    border: OutlineInputBorder(),
                  ),
                  items: const ['Tomatoes', 'Maize', 'Potatoes', 'Onions', 'Soybeans', 'Livestock']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => cropTag = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: questionTitleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Question Summary',
                    hintText: 'e.g. Recommended fungicide before rain?',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: questionDetailCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Field Symptoms / Details',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final title = questionTitleCtrl.text.trim();
                final detail = questionDetailCtrl.text.trim();
                if (title.isEmpty) return;

                ref.read(agriExpertProvider.notifier).askFarmerQuestion(
                      CommunityQnA(
                        id: 'QNA-${DateTime.now().millisecondsSinceEpoch % 10000}',
                        farmerName: actor.name,
                        questionTitle: title,
                        questionDetail: detail.isNotEmpty ? detail : title,
                        cropTag: cropTag,
                        expertAnswer: '',
                        expertName: 'Dr. Nyasha Sibanda',
                        upvotes: 1,
                        isVerifiedAnswer: false,
                        date: 'Just now',
                      ),
                    );
                ref.read(agriExpertProvider.notifier).addCommunityPost(
                      CommunityPost(
                        id: 'POST-Q-${DateTime.now().millisecondsSinceEpoch % 10000}',
                        authorName: actor.name,
                        authorRoleTitle: actor.roleTitle,
                        isExpert: actor.isExpert,
                        isVerifiedByState: actor.isStateVerified,
                        cropCategory: cropTag == 'Maize'
                            ? 'Maize & Cereals'
                            : (cropTag == 'Soybeans'
                                ? 'Soybeans & Oilseeds'
                                : (cropTag == 'Livestock'
                                    ? 'Livestock & Pasture'
                                    : 'Horticulture & Vegetables')),
                        districtLocation: actor.district,
                        title: 'Expert Question ($cropTag): $title',
                        content: detail.isNotEmpty ? detail : title,
                        timestamp: 'Just now',
                      ),
                    );

                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: _green,
                    content: Text('Question sent to Agri-Experts & posted to Community Hub!'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: _green, foregroundColor: Colors.white),
              child: const Text('Submit Question'),
            ),
          ],
        ),
      ),
    );
  }
}
