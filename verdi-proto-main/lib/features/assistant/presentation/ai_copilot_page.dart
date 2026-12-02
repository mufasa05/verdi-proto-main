import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../ai_assistant/presentation/widgets/embedded_sub_ai_view.dart';
import '../live/models/live_ai_event.dart';
import '../live/providers/live_ai_provider.dart';

/// Dedicated Ask Verdi AI Workspace integrating the live Voice Agent
/// (https://verdi-voice-agent.ai.studio) with VERDI's Text Copilot fallback.
class AiCopilotPage extends StatefulWidget {
  const AiCopilotPage({super.key});

  static const String verdiVoiceAgentUrl = 'https://verdi-voice-agent.ai.studio';

  @override
  State<AiCopilotPage> createState() => _AiCopilotPageState();
}

class _AiCopilotPageState extends State<AiCopilotPage> {
  final TextEditingController _promptCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  bool _showTextCopilot = false;
  int _reloadToken = 0;

  static const _green = Color(0xFF16A34A);
  static const _emerald = Color(0xFF059669);
  static const _dark = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);
  static const _bg = Color(0xFFF8FAFC);
  static const _cardBorder = Color(0xFFE2E8F0);

  final List<String> _quickPrompts = [
    '🌽 Sugar Beans & Maize Prices Today',
    '🐛 Fall Armyworm Diagnosis & Treatment',
    '💧 Optimize Drip Irrigation Schedule',
    '🛡️ Check EUDR Deforestation Compliance',
    '🚚 Find Available Reefer Freight Trucks',
    '🌧️ 7-Day Rainfall & Spraying Forecast',
  ];

  @override
  void dispose() {
    _promptCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _launchExternalVoiceAgent() async {
    final uri = Uri.parse(AiCopilotPage.verdiVoiceAgentUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _submitPrompt(String prompt) {
    final t = prompt.trim();
    if (t.isEmpty) return;

    final provider = Provider.of<LiveAiProvider>(context, listen: false);
    final convId = 'conv_${DateTime.now().millisecondsSinceEpoch}';
    _promptCtrl.clear();

    provider.sendPrompt(t, convId);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final liveAiState = Provider.of<LiveAiProvider>(context);
    final isMobile = MediaQuery.of(context).size.width < 720;

    if (liveAiState.streamingReply) {
      _scrollToBottom();
    }

    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          // Unified Clean Header Bar matching VERDI Console Design System
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 14 : 24,
              vertical: 12,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: _cardBorder)),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [_green, _emerald],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: _green.withValues(alpha: 0.25),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Ask Verdi AI',
                              style: GoogleFonts.inter(
                                fontSize: isMobile ? 16 : 18,
                                fontWeight: FontWeight.w800,
                                color: _dark,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: _green.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: _green.withValues(alpha: 0.3)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(color: _green, shape: BoxShape.circle),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    _showTextCopilot ? 'Text Copilot' : 'Voice Studio Live',
                                    style: GoogleFonts.inter(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: _green,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Verdi Voice Agent • Real-time agronomy, market & logistics intelligence',
                          style: GoogleFonts.inter(fontSize: 11.5, color: _muted),
                        ),
                      ],
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // Mode Toggle: Embedded Voice Studio vs Built-In Text Copilot
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _cardBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _modeChip(
                            label: 'Voice Agent',
                            icon: Icons.mic_rounded,
                            selected: !_showTextCopilot,
                            onTap: () => setState(() => _showTextCopilot = false),
                          ),
                          _modeChip(
                            label: 'Text Copilot',
                            icon: Icons.chat_bubble_outline_rounded,
                            selected: _showTextCopilot,
                            onTap: () => setState(() => _showTextCopilot = true),
                          ),
                        ],
                      ),
                    ),
                    if (!_showTextCopilot)
                      OutlinedButton.icon(
                        onPressed: () => setState(() => _reloadToken++),
                        icon: const Icon(Icons.refresh_rounded, size: 16),
                        label: const Text('Reload'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _dark,
                          side: const BorderSide(color: _cardBorder),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ElevatedButton.icon(
                      onPressed: _launchExternalVoiceAgent,
                      icon: const Icon(Icons.open_in_new_rounded, size: 15),
                      label: Text(isMobile ? 'Open' : 'Open Fullscreen'),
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
          ),

          if (!_showTextCopilot) ...[
            // Embedded Voice Agent Studio Workspace
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 10 : 18),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFBBF7D0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.mic_none_rounded, size: 17, color: _green),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Live session: ${AiCopilotPage.verdiVoiceAgentUrl} — Allow microphone permission to speak directly with Verdi AI.',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF15803D),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _cardBorder),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: EmbeddedSubAiView(
                          url: AiCopilotPage.verdiVoiceAgentUrl,
                          reloadToken: _reloadToken,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            // Quick Prompts Carousel Bar (Built-in Text Copilot)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: _cardBorder)),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _quickPrompts.map((p) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        elevation: 0,
                        label: Text(p, style: GoogleFonts.inter(fontSize: 11.5, fontWeight: FontWeight.w600, color: _dark)),
                        backgroundColor: _bg,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: const BorderSide(color: _cardBorder),
                        ),
                        onPressed: () => _submitPrompt(p),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            // Main Chat / Stream View
            Expanded(
              child: ListView(
                controller: _scrollCtrl,
                padding: const EdgeInsets.all(16),
                children: [
                  // Welcome Hero Card
                  if (liveAiState.liveSummaries.isEmpty && !liveAiState.streamingReply) _buildWelcomeHeroCard(),

                  // Live Platform Events Feed (if any)
                  if (liveAiState.events.isNotEmpty) ...[
                    Text('⚡ Live Platform Feed', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: _muted)),
                    const SizedBox(height: 8),
                    ...liveAiState.events.take(3).map((evt) => _buildEventTile(evt)),
                    const SizedBox(height: 16),
                  ],

                  // Streamed Response Cards
                  ...liveAiState.liveSummaries.reversed.map((summary) => _buildSummaryBubble(summary)),

                  // Current Streaming Active Token Card
                  if (liveAiState.streamingReply) _buildActiveStreamingBubble(liveAiState.currentReply, liveAiState.latestPrompt),

                  // Error Notification Banner
                  if (liveAiState.errorMessage != null) _buildErrorMessageCard(liveAiState.errorMessage!),
                ],
              ),
            ),

            // Stream Status Indicator
            if (liveAiState.streamingReply)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                color: Colors.white,
                child: Row(
                  children: [
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2, color: _green),
                    ),
                    const SizedBox(width: 12),
                    Text('Verdi AI is streaming tokens live from Groq backend...', style: GoogleFonts.inter(fontSize: 11.5, color: _emerald, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),

            // Bottom Prompt Input Bar
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: _cardBorder)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _promptCtrl,
                      decoration: InputDecoration(
                        hintText: 'Ask Verdi AI about crop health, market prices, EUDR...',
                        hintStyle: GoogleFonts.inter(fontSize: 13, color: _muted),
                        filled: true,
                        fillColor: _bg,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                      ),
                      onSubmitted: (v) => _submitPrompt(v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [_green, _emerald]),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: _green.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3)),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                      onPressed: () => _submitPrompt(_promptCtrl.text),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _modeChip({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: selected ? _green : _muted),
            const SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? _dark : _muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeHeroCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: _green.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.auto_awesome, color: _green, size: 24),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Sovereign AI Copilot Online', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold, color: _dark)),
                  Text('Connected to Live Groq Llama 3.3 70B Engine', style: GoogleFonts.inter(fontSize: 11.5, color: _emerald, fontWeight: FontWeight.w600)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Ask me anything about crop cultivation (Maize, Sugar Beans, Avocados, Tomatoes, Tea), disease diagnostics, real-time market prices, EUDR deforestation compliance, or reefer transport logistics.',
            style: GoogleFonts.inter(fontSize: 13, color: _muted, height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveStreamingBubble(String text, String prompt) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (prompt.isNotEmpty) _buildUserBubble(prompt),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: _green.withOpacity(0.15),
              radius: 16,
              child: const Icon(Icons.psychology_rounded, color: _green, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                  border: Border.all(color: _green.withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(color: _green.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 3)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Verdi AI Agronomist', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: _green)),
                        const Spacer(),
                        Text('Streaming...', style: GoogleFonts.inter(fontSize: 10, color: _emerald, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _buildMarkdownFormattedBody(text),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildSummaryBubble(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: _green.withOpacity(0.15),
            radius: 16,
            child: const Icon(Icons.psychology_rounded, color: _green, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
                border: Border.all(color: _cardBorder),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Verdi AI Response', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: _green)),
                  const SizedBox(height: 8),
                  _buildMarkdownFormattedBody(text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMarkdownFormattedBody(String markdownText) {
    if (markdownText.trim().isEmpty) {
      return Text('Generating response...', style: GoogleFonts.inter(fontSize: 13.5, color: _dark, height: 1.45));
    }

    final lines = markdownText.split('\n');
    final List<Widget> widgets = [];

    for (var rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) {
        widgets.add(const SizedBox(height: 4));
        continue;
      }

      // Headers (### Header)
      if (line.startsWith('#')) {
        final cleanHeader = line.replaceAll(RegExp(r'^#+\s*'), '');
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 6),
            child: Text(
              cleanHeader,
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: _green,
              ),
            ),
          ),
        );
        continue;
      }

      // Bullet / Numbered Points
      if (line.startsWith('• ') || line.startsWith('- ') || RegExp(r'^\d+\.\s').hasMatch(line)) {
        final cleanText = line.replaceFirst(RegExp(r'^(•|-|\d+\.)\s*'), '');
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 6, left: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('• ', style: TextStyle(fontWeight: FontWeight.bold, color: _green, fontSize: 14)),
                Expanded(child: _parseFormattedRichText(cleanText)),
              ],
            ),
          ),
        );
        continue;
      }

      // Standard Paragraph line
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: _parseFormattedRichText(line),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  Widget _parseFormattedRichText(String text) {
    final spans = <TextSpan>[];
    final regex = RegExp(r'(\*\*.*?\*\*|\*.*?\*)');
    int lastMatchEnd = 0;

    for (final match in regex.allMatches(text)) {
      if (match.start > lastMatchEnd) {
        spans.add(TextSpan(text: text.substring(lastMatchEnd, match.start)));
      }
      final matchedStr = match.group(0)!;
      if (matchedStr.startsWith('**') && matchedStr.endsWith('**')) {
        spans.add(
          TextSpan(
            text: matchedStr.substring(2, matchedStr.length - 2),
            style: const TextStyle(fontWeight: FontWeight.bold, color: _dark),
          ),
        );
      } else if (matchedStr.startsWith('*') && matchedStr.endsWith('*')) {
        spans.add(
          TextSpan(
            text: matchedStr.substring(1, matchedStr.length - 1),
            style: const TextStyle(fontStyle: FontStyle.italic, color: _muted),
          ),
        );
      }
      lastMatchEnd = match.end;
    }

    if (lastMatchEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastMatchEnd)));
    }

    return SelectableText.rich(
      TextSpan(
        children: spans,
        style: GoogleFonts.inter(fontSize: 13.5, color: _dark, height: 1.45),
      ),
    );
  }

  Widget _buildUserBubble(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 480),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [_green, _emerald]),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
              boxShadow: [
                BoxShadow(color: _green.withOpacity(0.2), blurRadius: 6, offset: const Offset(0, 2)),
              ],
            ),
            child: Text(text, style: GoogleFonts.inter(fontSize: 13.5, color: Colors.white, height: 1.4)),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: Colors.blue.withOpacity(0.15),
            radius: 14,
            child: const Icon(Icons.person, color: Colors.blue, size: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildEventTile(LiveAiEvent event) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _cardBorder),
      ),
      child: Row(
        children: [
          Icon(
            event.type == LiveAiEventType.alert ? Icons.warning_amber_rounded : Icons.info_outline,
            color: event.severity == LiveAiEventSeverity.high ? Colors.orange : Colors.blue,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text('${event.sourceModule.toUpperCase()}: ${event.title}', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: _dark)),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessageCard(String error) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.amber.shade300),
      ),
      child: Text(error, style: GoogleFonts.inter(fontSize: 12, color: Colors.amber.shade900)),
    );
  }
}
