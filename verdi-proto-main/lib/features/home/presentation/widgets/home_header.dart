import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/enums/verdi_screen.dart';
import '../../../../state/app_state.dart';
import '../../../agri_expert/state/agri_expert_state.dart';

class HomeHeader extends ConsumerWidget {
  final String greeting;
  final String farmerName;
  final String location;
  final String roleLabel;

  const HomeHeader({
    super.key,
    required this.greeting,
    required this.farmerName,
    required this.location,
    required this.roleLabel,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.of(context).size.width;
    final isNarrow = width < 480;
    final role = ref.watch(appStateProvider).role;

    final askVerdiButton = Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.18),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          ref
              .read(appStateProvider.notifier)
              .setNavIndex(VerdiScreen.aiCopilot.pageIndex);
        },
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isNarrow ? 12 : 16,
            vertical: isNarrow ? 8 : 10,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A).withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Color(0xFF16A34A),
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Ask Verdi AI',
                style: GoogleFonts.inter(
                  color: const Color(0xFF0F172A),
                  fontSize: isNarrow ? 12.5 : 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (role == UserRole.expert) {
      final profile = ref.watch(agriExpertProvider).profile;
      final officerName = profile.fullName.split('(').first.trim();
      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: isNarrow ? 14 : 20,
          vertical: isNarrow ? 12 : 14,
        ),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0F172A), Color(0xFF0F766E)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(Icons.verified_user_rounded, color: Color(0xFF4ADE80), size: 22),
                ),
                const SizedBox(width: 12),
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
                          fontSize: isNarrow ? 14.5 : 16.5,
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
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                askVerdiButton,
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _officerKpiPill(Icons.chat_bubble_outline, '${profile.completedConsultations} Consults'),
                _officerKpiPill(Icons.star_outline_rounded, '${profile.clientSatisfactionScore}% Satisfaction'),
                _officerKpiPill(Icons.military_tech_outlined, '${profile.yearsOfExperience} Yrs Experience'),
              ],
            ),
          ],
        ),
      );
    }

    const avatar = CircleAvatar(
      radius: 24,
      backgroundColor: Colors.white,
      child: Icon(
        Icons.agriculture_outlined,
        color: Color(0xFF16A34A),
        size: 26,
      ),
    );

    final details = Column(
      crossAxisAlignment: isNarrow
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          '$greeting, $farmerName',
          style: GoogleFonts.inter(
            fontSize: isNarrow ? 18.5 : 20.5,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          '$roleLabel dashboard • $location',
          style: GoogleFonts.inter(
            color: Colors.white.withValues(alpha: 0.92),
            fontWeight: FontWeight.w500,
            fontSize: isNarrow ? 12 : 13,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        const _LiveClockWidget(),
      ],
    );

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isNarrow ? 14 : 18,
        vertical: isNarrow ? 12 : 13,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF16A34A), Color(0xFF0F766E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: isNarrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [avatar, askVerdiButton],
                ),
                const SizedBox(height: 10),
                details,
              ],
            )
          : Row(
              children: [
                avatar,
                const SizedBox(width: 12),
                Expanded(child: details),
                const SizedBox(width: 12),
                askVerdiButton,
              ],
            ),
    );
  }

  Widget _officerKpiPill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: const Color(0xFF86EFAC)),
          const SizedBox(width: 6),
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

class _LiveClockWidget extends StatefulWidget {
  const _LiveClockWidget();

  @override
  State<_LiveClockWidget> createState() => _LiveClockWidgetState();
}

class _LiveClockWidgetState extends State<_LiveClockWidget> {
  late Timer _timer;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final timeStr =
        '${_now.hour.toString().padLeft(2, '0')}:${_now.minute.toString().padLeft(2, '0')}:${_now.second.toString().padLeft(2, '0')}';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.access_time_rounded, color: Colors.white70, size: 13),
        const SizedBox(width: 4),
        Text(
          timeStr,
          style: GoogleFonts.inter(
            color: Colors.white.withValues(alpha: 0.9),
            fontSize: 11,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
