import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart' as legacy_provider;
import 'package:url_launcher/url_launcher.dart';

import '../../../state/app_state.dart';
import '../live/models/live_ai_event.dart';
import '../live/providers/live_ai_provider.dart';
import '../services/dhuku_voice_engine.dart';
import '../services/shona_speech_service.dart';

class _VoiceTurn {
  final String speaker;
  final String text;
  final bool isUser;

  const _VoiceTurn({
    required this.speaker,
    required this.text,
    this.isUser = false,
  });
}

class _CallLogEntry {
  final String time;
  final String query;
  final String duration;
  final String status;

  const _CallLogEntry({
    required this.time,
    required this.query,
    required this.duration,
    required this.status,
  });
}

/// Dedicated "Ask Verdi AI" Interface integrating https://verdi-voice-agent.ai.studio
/// seamlessly into the Verdi console design system with zero exposed URLs or dev clutter.
class AiCopilotPage extends ConsumerStatefulWidget {
  const AiCopilotPage({super.key});

  static const String _baseVoiceAgentUrl =
      'https://verdi-voice-agent.ai.studio';

  @override
  ConsumerState<AiCopilotPage> createState() => _AiCopilotPageState();
}

class _AiCopilotPageState extends ConsumerState<AiCopilotPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _promptCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  late final AnimationController _waveCtrl;
  Timer? _callTimer;
  Timer? _barTimer;

  int _selectedMode = 0; // 0 = Voice Call, 1 = Text Chat
  bool _callActive = false;
  bool _isMuted = false;
  bool _speakerMuted = false;
  bool _isListening = false;
  bool _isThinking = false;
  bool _isSpeaking = false;
  int _callSeconds = 0;
  int _reloadToken = 0;

  String _selectedLanguage = 'Shona (sn-ZW)';
  String _selectedPersona = 'Visionary — Lead Agronomist';
  String _liveTranscript = '';
  String _streamingAgentText = '';
  String? _lastCallTopic;
  String? _voiceNotice;
  Uint8List? _attachedPhotoBytes;
  String? _attachedPhotoName;
  final List<_VoiceTurn> _turns = [];
  List<int> _waveformBars = List<int>.filled(28, 14);

  final List<_CallLogEntry> _recentCalls = [
    const _CallLogEntry(
      time: 'Today, 14:32',
      query: 'Maize prices in Masvingo',
      duration: '2m 18s',
      status: 'Completed',
    ),
  ];

  static const _green = Color(0xFF16A34A);
  static const _emerald = Color(0xFF059669);
  static const _dark = Color(0xFF0F172A);
  static const _muted = Color(0xFF64748B);
  static const _bg = Color(0xFFF6FAF7);
  static const _cardBorder = Color(0xFFE2E8F0);

  static const List<String> _languages = ['Shona (sn-ZW)', 'English (en-ZW)'];

  static const Map<String, String> _personaVoiceIds = {
    'Visionary — Lead Agronomist': 'visionary',
    'Tatenda — Soil & Crop Advisor': 'tatenda',
    'Bella — Extension Specialist': 'bella',
    'Ivvan — Irrigation Engineer': 'ivvan',
    'Jessica — Market Intelligence': 'jessica',
    'Laura — Weather Forecaster': 'laura',
    'Sarah — Livestock Consultant': 'sarah',
  };

  static final List<String> _personas = _personaVoiceIds.keys.toList(
    growable: false,
  );

  static const List<String> _quickFieldPrompts = [
    'Diagnose crop stress in Zone 2',
    'Check today\'s Mbare market prices',
    'Irrigation schedule advice',
    'How to control Fall Armyworm?',
  ];

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _callTimer?.cancel();
    _barTimer?.cancel();
    DhukuVoiceEngine.instance.abort();
    ShonaSpeechService.instance.stopListening();
    ShonaSpeechService.instance.stopShona();
    _waveCtrl.dispose();
    _promptCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  String _roleLabel(UserRole role) {
    switch (role) {
      case UserRole.farmer:
        return 'Farmer';
      case UserRole.transporter:
        return 'Transporter';
      case UserRole.buyer:
        return 'Buyer';
      case UserRole.consumer:
        return 'Consumer';
      case UserRole.expert:
        return 'Agritex';
      case UserRole.government:
        return 'Ministry';
      case UserRole.admin:
        return 'Admin';
    }
  }

  String _locationForRole(UserRole role) {
    switch (role) {
      case UserRole.farmer:
        return 'Masvingo, Zimbabwe';
      case UserRole.transporter:
        return 'Beitbridge-Harare Corridor';
      case UserRole.buyer:
        return 'Chiredzi, Zimbabwe';
      case UserRole.consumer:
        return 'Harare, Zimbabwe';
      case UserRole.expert:
        return 'Mazowe Wards 4, 5 & 7';
      case UserRole.government:
        return 'Ministry HQ, Harare';
      case UserRole.admin:
        return 'Harare Ops Center';
    }
  }

  String _contextualVoiceUrl(UserRole role, String location) {
    final uri = Uri.parse(AiCopilotPage._baseVoiceAgentUrl).replace(
      queryParameters: {
        'role': _roleLabel(role),
        'location': location,
        'lang': _selectedLanguage,
        'persona': _selectedPersona,
      },
    );
    return uri.toString();
  }

  int _streamEpoch = 0;

  String _speechLangCode() =>
      _selectedLanguage.contains('en-ZW') ? 'en-ZW' : 'sn-ZW';

  String _personaVoiceId() => _personaVoiceIds[_selectedPersona] ?? 'visionary';

  String _personaShortName() => _selectedPersona.split(' — ').first;

  String _ttsFallbackPersona() {
    switch (_personaVoiceId()) {
      case 'ivvan':
      case 'tatenda':
        return 'Echo';
      case 'bella':
      case 'sarah':
        return 'Nova';
      default:
        return 'Kari';
    }
  }

  void _startWaveformSync() {
    _barTimer?.cancel();
    _barTimer = Timer.periodic(const Duration(milliseconds: 70), (_) {
      if (!mounted || !_callActive) return;
      if (_isSpeaking && !_speakerMuted) {
        final bars = DhukuVoiceEngine.instance.getFrequencyBars(28);
        final hasLivePcm = bars.any((b) => b > 10);
        if (hasLivePcm) {
          setState(() => _waveformBars = bars);
        } else {
          final now = DateTime.now().millisecondsSinceEpoch;
          setState(() {
            _waveformBars = List<int>.generate(28, (i) {
              final wave =
                  0.5 + 0.5 * ((now / 120.0 + i * 0.55) % 3.14159) / 3.14159;
              return (20 + 62 * wave).round().clamp(14, 94);
            });
          });
        }
      } else if (_isListening && !_isMuted) {
        final now = DateTime.now().millisecondsSinceEpoch;
        final amp = _liveTranscript.isNotEmpty ? 42.0 : 18.0;
        setState(() {
          _waveformBars = List<int>.generate(28, (i) {
            final wave =
                0.5 + 0.5 * ((now / 150.0 + i * 0.45) % 3.14159) / 3.14159;
            return (12 + amp * wave).round().clamp(8, 92);
          });
        });
      } else if (_isThinking) {
        final now = DateTime.now().millisecondsSinceEpoch;
        setState(() {
          _waveformBars = List<int>.generate(28, (i) {
            final wave =
                0.4 + 0.6 * ((now / 110.0 + i * 0.35) % 3.14159) / 3.14159;
            return (14 + 26 * wave).round().clamp(8, 70);
          });
        });
      } else {
        setState(() => _waveformBars = List<int>.filled(28, 12));
      }
    });
  }

  void _beginListening() {
    if (!mounted || !_callActive || _isMuted || _isSpeaking || _isThinking) {
      return;
    }
    setState(() => _voiceNotice = null);
    ShonaSpeechService.instance.startListeningWithVad(
      lang: _speechLangCode(),
      vadDelayMs: 650,
      onResult: (recognized) {
        if (!mounted || !_callActive) return;
        setState(() {
          _voiceNotice = null;
          _liveTranscript = recognized;
        });
      },
      onAutoSubmit: () {
        final spoken = _liveTranscript.trim();
        if (!mounted || !_callActive || spoken.isEmpty) return;
        setState(() => _liveTranscript = '');
        _submitPrompt(spoken);
      },
      onStatus: (listening) {
        if (!mounted) return;
        setState(() => _isListening = listening);
        if (!listening &&
            _callActive &&
            !_isMuted &&
            !_isSpeaking &&
            !_isThinking &&
            _voiceNotice == null) {
          Future<void>.delayed(const Duration(milliseconds: 350), () {
            if (mounted &&
                _callActive &&
                !_isMuted &&
                !_isSpeaking &&
                !_isThinking &&
                !_isListening &&
                _voiceNotice == null) {
              _beginListening();
            }
          });
        }
      },
      onError: (msg) {
        if (!mounted) return;
        setState(() => _voiceNotice = msg);
      },
    );
  }

  void _startVoiceCall() {
    _callTimer?.cancel();
    DhukuVoiceEngine.instance.unlockAudio();
    ShonaSpeechService.instance.unlockTts();
    DhukuVoiceEngine.instance.setSpeakerMuted(_speakerMuted);
    ShonaSpeechService.instance.stopListening();
    ShonaSpeechService.instance.stopShona();
    setState(() {
      _selectedMode = 0;
      _callActive = true;
      _isMuted = false;
      _isThinking = false;
      _isSpeaking = false;
      _liveTranscript = '';
      _streamingAgentText = '';
      _voiceNotice = null;
      _lastCallTopic = null;
      _callSeconds = 0;
    });
    _callTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _callActive) {
        setState(() => _callSeconds++);
      }
    });
    _startWaveformSync();
    _beginListening();
  }

  void _toggleMute() {
    final nextMuted = !_isMuted;
    setState(() => _isMuted = nextMuted);
    if (nextMuted) {
      ShonaSpeechService.instance.stopListening();
      setState(() => _isListening = false);
    } else if (!_isThinking && !_isSpeaking) {
      _beginListening();
    }
  }

  void _toggleSpeakerMute() {
    final next = !_speakerMuted;
    DhukuVoiceEngine.instance.setSpeakerMuted(next);
    if (next) {
      ShonaSpeechService.instance.stopShona();
    }
    setState(() {
      _speakerMuted = next;
      if (next) _isSpeaking = false;
    });
    if (next && _callActive && !_isMuted && !_isThinking) {
      _beginListening();
    }
  }

  void _interruptAndListen() {
    if (!_callActive) return;
    _streamEpoch++;
    DhukuVoiceEngine.instance.abort();
    ShonaSpeechService.instance.stopShona();
    if (_streamingAgentText.trim().isNotEmpty) {
      _turns.add(
        _VoiceTurn(
          speaker: 'Verdi (${_personaShortName()})',
          text: _streamingAgentText.trim(),
        ),
      );
    }
    setState(() {
      _isThinking = false;
      _isSpeaking = false;
      _streamingAgentText = '';
      _liveTranscript = '';
    });
    if (!_isMuted) {
      _beginListening();
    }
  }

  void _endVoiceCall({String? lastQuery}) {
    _streamEpoch++;
    _callTimer?.cancel();
    _barTimer?.cancel();
    DhukuVoiceEngine.instance.abort();
    ShonaSpeechService.instance.stopListening();
    ShonaSpeechService.instance.stopShona();
    final elapsed = _formatDuration(_callSeconds);
    final now = TimeOfDay.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    final topic = _lastCallTopic ?? lastQuery;
    setState(() {
      _recentCalls.insert(
        0,
        _CallLogEntry(
          time: 'Today, $hh:$mm',
          query: (topic != null && topic.isNotEmpty)
              ? topic
              : '$_selectedPersona ($_selectedLanguage)',
          duration: _callSeconds > 0 ? elapsed : '0m 12s',
          status: 'Completed',
        ),
      );
      _callActive = false;
      _isMuted = false;
      _isListening = false;
      _isThinking = false;
      _isSpeaking = false;
      _streamingAgentText = '';
      _liveTranscript = '';
      _voiceNotice = null;
      _lastCallTopic = null;
      _callSeconds = 0;
      _waveformBars = List<int>.filled(28, 14);
    });
  }

  String _formatDuration(int totalSeconds) {
    final mins = totalSeconds ~/ 60;
    final secs = totalSeconds % 60;
    return '${mins}m ${secs.toString().padLeft(2, '0')}s';
  }

  Future<void> _launchFullscreen(UserRole role, String location) async {
    final uri = Uri.parse(_contextualVoiceUrl(role, location));
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _pickFieldPhoto() async {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );
    if (picked != null && mounted) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _attachedPhotoBytes = bytes;
        _attachedPhotoName = picked.name;
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _fallbackToCopilot(String fullPrompt, int epoch) async {
    if (!mounted || epoch != _streamEpoch) return;
    final provider = legacy_provider.Provider.of<LiveAiProvider>(
      context,
      listen: false,
    );
    final convId = 'conv_${DateTime.now().millisecondsSinceEpoch}';
    await provider.sendPrompt(fullPrompt, convId);
    if (!mounted || epoch != _streamEpoch) return;

    final reply = provider.currentReply.trim();
    if (reply.isNotEmpty) {
      setState(() {
        _turns.add(
          _VoiceTurn(speaker: 'Verdi (${_personaShortName()})', text: reply),
        );
        _isThinking = false;
        _streamingAgentText = '';
      });
      _scrollToBottom();

      if (_callActive && !_speakerMuted) {
        ShonaSpeechService.instance.stopListening();
        setState(() {
          _isListening = false;
          _isSpeaking = true;
        });
        ShonaSpeechService.instance.speakShona(
          reply,
          voicePersona: _ttsFallbackPersona(),
          onComplete: () {
            if (!mounted || epoch != _streamEpoch) return;
            setState(() => _isSpeaking = false);
            if (_callActive && !_isMuted && !_isThinking) {
              _beginListening();
            }
          },
        );
      } else if (_callActive && !_isMuted) {
        _beginListening();
      }
    } else {
      setState(() => _isThinking = false);
      if (_callActive && !_isMuted) _beginListening();
    }
  }

  Future<void> _submitPrompt(String prompt) async {
    final raw = prompt.trim();
    if (raw.isEmpty && _attachedPhotoBytes == null) return;
    final fullPrompt = _attachedPhotoName != null
        ? '[Crop Photo Attached: $_attachedPhotoName] ${raw.isEmpty ? "Please diagnose crop health in this photo." : raw}'
        : raw;

    final epoch = ++_streamEpoch;
    _promptCtrl.clear();
    ShonaSpeechService.instance.stopListening();
    ShonaSpeechService.instance.stopShona();
    ShonaSpeechService.instance.unlockTts();
    DhukuVoiceEngine.instance.unlockAudio();

    setState(() {
      if (_callActive) _lastCallTopic = raw.isEmpty ? _attachedPhotoName : raw;
      _turns.add(_VoiceTurn(speaker: 'You', text: fullPrompt, isUser: true));
      _streamingAgentText = '';
      _isListening = false;
      _isSpeaking = false;
      _isThinking = true;
      _attachedPhotoBytes = null;
      _attachedPhotoName = null;
    });
    _scrollToBottom();

    final muteAudio = !_callActive || _speakerMuted;
    await DhukuVoiceEngine.instance.streamPrompt(
      text: fullPrompt,
      voiceId: _personaVoiceId(),
      muteAudio: muteAudio,
      onText: (chunk) {
        if (!mounted || epoch != _streamEpoch) return;
        setState(() {
          _streamingAgentText = _streamingAgentText.isEmpty
              ? chunk
              : '$_streamingAgentText $chunk';
        });
        _scrollToBottom();
      },
      onSpeakingChanged: (playing) {
        if (!mounted || epoch != _streamEpoch) return;
        setState(() {
          _isSpeaking = playing;
          if (playing) _isThinking = false;
        });
        if (!playing && !_isThinking && _callActive && !_isMuted) {
          _beginListening();
        }
      },
      onError: (err) {
        if (!mounted || epoch != _streamEpoch) return;
        debugPrint(
          'Verdi Voice Engine upstream notice ($err); activating resilient fallback.',
        );
        _fallbackToCopilot(fullPrompt, epoch);
      },
      onDone: () {
        if (!mounted || epoch != _streamEpoch) return;
        final finalText = _streamingAgentText.trim();
        setState(() {
          if (finalText.isNotEmpty) {
            _turns.add(
              _VoiceTurn(
                speaker: 'Verdi (${_personaShortName()})',
                text: finalText,
              ),
            );
          }
          _streamingAgentText = '';
          _isThinking = false;
        });
        _scrollToBottom();
        if (_callActive && !_isMuted && !_isSpeaking) {
          _beginListening();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appStateProvider);
    final liveAiState = legacy_provider.Provider.of<LiveAiProvider>(context);
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width >= 960;
    final isMobile = size.width < 700;

    if (liveAiState.streamingReply) {
      _scrollToBottom();
    }

    final double workspaceHeight = (size.height - (isMobile ? 132 : 116)).clamp(
      540.0,
      920.0,
    );

    return Scaffold(
      backgroundColor: _bg,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF6FAF7), Color(0xFFECFDF3), Color(0xFFF8FAFC)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final location = _locationForRole(appState.role);
            final useFixedDesktopStage =
                isDesktop && constraints.maxHeight >= 660;
            final content = Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 12 : 24,
                vertical: isMobile ? 10 : 12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildScenicHeroBanner(isMobile, appState.role, location),
                  const SizedBox(height: 12),
                  if (useFixedDesktopStage)
                    Expanded(
                      child: _buildMainAssistantCard(
                        isDesktop: true,
                        isMobile: false,
                        role: appState.role,
                        location: location,
                        liveAiState: liveAiState,
                      ),
                    )
                  else
                    SizedBox(
                      height: workspaceHeight,
                      child: _buildMainAssistantCard(
                        isDesktop: isDesktop,
                        isMobile: isMobile,
                        role: appState.role,
                        location: location,
                        liveAiState: liveAiState,
                      ),
                    ),
                  const SizedBox(height: 12),
                  _buildRecentCallsCard(isMobile),
                ],
              ),
            );

            if (useFixedDesktopStage) {
              return SizedBox(height: constraints.maxHeight, child: content);
            }
            return SingleChildScrollView(child: content);
          },
        ),
      ),
    );
  }

  Widget _buildScenicHeroBanner(bool isMobile, UserRole role, String location) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD1FAE5)),
        boxShadow: [
          BoxShadow(
            color: _green.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Row(
              children: [
                const Expanded(flex: 3, child: SizedBox()),
                Expanded(
                  flex: 4,
                  child: Image.asset(
                    'assets/images/verdi_hero_field.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Container(color: const Color(0xFFDCFCE7)),
                  ),
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFF0FDF4),
                    const Color(0xFFF0FDF4).withValues(alpha: 0.96),
                    const Color(0xFFF0FDF4).withValues(alpha: 0.65),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.42, 0.68, 1.0],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 14 : 22,
              vertical: isMobile ? 12 : 14,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: const Icon(Icons.eco_rounded, color: _green, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ask Verdi AI',
                        style: GoogleFonts.inter(
                          fontSize: isMobile ? 20 : 25,
                          fontWeight: FontWeight.w900,
                          color: _dark,
                          letterSpacing: -0.5,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Your voice agent for farming, markets and more.',
                        style: GoogleFonts.inter(
                          fontSize: isMobile ? 12 : 13.5,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: const [
                          _HeroFeatureBadge(label: 'Real-time advice'),
                          _HeroFeatureBadge(label: 'Market updates'),
                          _HeroFeatureBadge(label: 'Farming tips'),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!isMobile) ...[
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: const Color(0xFFBBF7D0)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.spa_rounded,
                              size: 15,
                              color: _green,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Smart Farming. Prosperous Farmers.',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _dark,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _compactHeaderAction(
                            icon: Icons.refresh_rounded,
                            label: 'Reload',
                            onTap: () => setState(() => _reloadToken++),
                          ),
                          const SizedBox(width: 8),
                          _compactHeaderAction(
                            icon: Icons.open_in_new_rounded,
                            label: 'Fullscreen',
                            onTap: () => _launchFullscreen(role, location),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _compactHeaderAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: _dark),
              const SizedBox(width: 5),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: _dark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainAssistantCard({
    required bool isDesktop,
    required bool isMobile,
    required UserRole role,
    required String location,
    required LiveAiProvider liveAiState,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Centered Top Tab Bar (Voice Call | Text Chat) + Compact Action Icons
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: _cardBorder)),
            ),
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 10 : 18),
            child: Row(
              children: [
                if (!isMobile) const Spacer(),
                _buildModeTab(
                  index: 0,
                  icon: Icons.mic_rounded,
                  label: 'Voice Call',
                ),
                _buildModeTab(
                  index: 1,
                  icon: Icons.chat_bubble_outline_rounded,
                  label: 'Text Chat',
                ),
                if (!isMobile)
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: _green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: _green,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '${_roleLabel(role)} • $location',
                                style: GoogleFonts.inter(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF15803D),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  const Spacer(),
                  IconButton(
                    tooltip: 'Reload AI Session',
                    icon: const Icon(
                      Icons.refresh_rounded,
                      size: 19,
                      color: _muted,
                    ),
                    onPressed: () => setState(() => _reloadToken++),
                  ),
                  IconButton(
                    tooltip: 'Open Fullscreen',
                    icon: const Icon(
                      Icons.open_in_new_rounded,
                      size: 19,
                      color: _green,
                    ),
                    onPressed: () => _launchFullscreen(role, location),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: _selectedMode == 0
                ? _buildVoiceCallWorkspace(
                    isDesktop,
                    isMobile,
                    role,
                    location,
                    liveAiState,
                  )
                : _buildTextCopilotBody(liveAiState),
          ),
        ],
      ),
    );
  }

  Widget _buildModeTab({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final selected = _selectedMode == index;
    return InkWell(
      onTap: () => setState(() => _selectedMode = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? _green : Colors.transparent,
              width: 2.5,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: selected ? _green : _muted),
            const SizedBox(width: 7),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected ? _green : _muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVoiceCallWorkspace(
    bool isDesktop,
    bool isMobile,
    UserRole role,
    String location,
    LiveAiProvider liveAiState,
  ) {
    final voiceStage = _buildVoiceStageColumn(isMobile, role, location);
    final liveContext = _buildLiveContextColumn(isMobile, liveAiState);

    if (isDesktop) {
      return Row(
        children: [
          Expanded(flex: 6, child: voiceStage),
          const VerticalDivider(width: 1, color: _cardBorder),
          Expanded(flex: 4, child: liveContext),
        ],
      );
    }

    return Column(
      children: [
        Expanded(flex: 6, child: voiceStage),
        const Divider(height: 1, color: _cardBorder),
        Expanded(flex: 4, child: liveContext),
      ],
    );
  }

  Widget _buildVoiceStageColumn(bool isMobile, UserRole role, String location) {
    final String headline;
    final String subtitle;

    if (!_callActive) {
      headline = 'Ready for a Voice Call';
      subtitle = 'Tap the button below to start speaking with Verdi AI';
    } else if (_isThinking && _streamingAgentText.isEmpty) {
      headline = 'Verdi is Thinking...';
      subtitle = 'Mic paused • Streaming ${_personaShortName()}';
    } else if (_isSpeaking) {
      headline = _speakerMuted ? 'Speaker Muted' : 'Verdi is Speaking...';
      subtitle = 'Tap orb to interrupt • ${_personaShortName()}';
    } else if (_isMuted) {
      headline = 'Microphone Muted';
      subtitle = 'Tap Unmute Mic or type a note on the right';
    } else if (_isListening) {
      headline = 'Listening... Speak Now';
      subtitle = _liveTranscript.isNotEmpty
          ? '"$_liveTranscript"'
          : 'Speak naturally in $_selectedLanguage • Mic pauses when Verdi replies';
    } else {
      headline = 'Verdi AI Connected';
      subtitle = 'Tap Speak or select a quick prompt on the right';
    }

    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          colors: [Color(0xFFECFDF5), Colors.white],
          center: Alignment.center,
          radius: 0.9,
        ),
      ),
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      child: Column(
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _compactSelectorPill(
                icon: Icons.mic_none_rounded,
                prefix: 'Mic:',
                value: _selectedLanguage,
                options: _languages,
                onChanged: (v) {
                  setState(() => _selectedLanguage = v);
                  if (_callActive && !_isMuted && !_isSpeaking && !_isThinking) {
                    _beginListening();
                  }
                },
              ),
              _compactSelectorPill(
                icon: Icons.psychology_outlined,
                prefix: '',
                value: _selectedPersona,
                options: _personas,
                onChanged: (v) => setState(() => _selectedPersona = v),
              ),
              if (_callActive)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: _isMuted
                              ? Colors.amber
                              : const Color(0xFF22C55E),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Live • ${_formatDuration(_callSeconds)}',
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () {
                      if (!_callActive) {
                        _startVoiceCall();
                      } else if (_isSpeaking || _isThinking) {
                        _interruptAndListen();
                      } else if (_liveTranscript.trim().isNotEmpty) {
                        final text = _liveTranscript.trim();
                        setState(() => _liveTranscript = '');
                        _submitPrompt(text);
                      } else if (!_isMuted && !_isListening) {
                        _beginListening();
                      }
                    },
                    child: AnimatedBuilder(
                      animation: _waveCtrl,
                      builder: (context, _) {
                        final activePulse = _callActive && !_isMuted
                            ? (0.32 + 0.14 * (_waveCtrl.value))
                            : 0.25;
                        return SizedBox(
                          height: isMobile ? 96 : 114,
                          width: isMobile ? 280 : 380,
                          child: CustomPaint(
                            painter: _VoiceWaveformPainter(
                              progress: _callActive && _isMuted
                                  ? 0.0
                                  : _waveCtrl.value,
                              bars: _callActive ? _waveformBars : const [],
                              isActive: _callActive &&
                                  (_isListening || _isSpeaking || _isThinking),
                            ),
                            child: Center(
                              child: Container(
                                width: isMobile ? 76 : 88,
                                height: isMobile ? 76 : 88,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: _isThinking
                                        ? const [
                                            Color(0xFFFDE68A),
                                            Color(0xFFFEF3C7),
                                          ]
                                        : (_callActive && !_isMuted
                                              ? const [
                                                  Color(0xFF86EFAC),
                                                  Color(0xFFBBF7D0),
                                                ]
                                              : const [
                                                  Color(0xFFBBF7D0),
                                                  Color(0xFFDCFCE7),
                                                ]),
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: (_isThinking ? Colors.amber : _green)
                                          .withValues(alpha: activePulse),
                                      blurRadius: _callActive ? 24 : 18,
                                      spreadRadius: _callActive ? 4 : 2,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Container(
                                    width: isMobile ? 54 : 62,
                                    height: isMobile ? 54 : 62,
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      _callActive && _isListening
                                          ? Icons.graphic_eq_rounded
                                          : (_callActive && _isSpeaking
                                                ? Icons.volume_up_rounded
                                                : (_isThinking
                                                      ? Icons.hourglass_top_rounded
                                                      : Icons.smart_toy_rounded)),
                                      color: _isThinking
                                          ? Colors.amber.shade700
                                          : (_callActive && !_isMuted
                                                ? _green
                                                : const Color(0xFF0F172A)),
                                      size: 32,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    headline,
                    style: GoogleFonts.inter(
                      fontSize: isMobile ? 18 : 21,
                      fontWeight: FontWeight.w800,
                      color: _dark,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: isMobile ? 12 : 13,
                        fontWeight: _callActive && _liveTranscript.isNotEmpty
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: _callActive && _liveTranscript.isNotEmpty
                            ? _emerald
                            : _muted,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  if (_voiceNotice != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      child: Text(
                        _voiceNotice!,
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.amber.shade900,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (!_callActive)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF22C55E), Color(0xFF15803D)],
                            ),
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: [
                              BoxShadow(
                                color: _green.withValues(alpha: 0.35),
                                blurRadius: 14,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: ElevatedButton.icon(
                            onPressed: _startVoiceCall,
                            icon: const Icon(Icons.call_rounded, size: 18),
                            label: Text(
                              'Start Voice Call',
                              style: GoogleFonts.inter(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              shadowColor: Colors.transparent,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Tooltip(
                          message: 'Switch to Text Chat',
                          child: InkWell(
                            onTap: () => setState(() => _selectedMode = 1),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: _cardBorder),
                              ),
                              child: const Icon(
                                Icons.keyboard_alt_outlined,
                                size: 19,
                                color: _muted,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _toggleMute,
                          icon: Icon(
                            _isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                            size: 17,
                          ),
                          label: Text(_isMuted ? 'Unmute Mic' : 'Mute Mic'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor:
                                _isMuted ? Colors.amber.shade800 : _dark,
                            backgroundColor: _isMuted
                                ? const Color(0xFFFEF3C7)
                                : Colors.white,
                            side: BorderSide(
                              color: _isMuted
                                  ? Colors.amber.shade400
                                  : _cardBorder,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: _toggleSpeakerMute,
                          icon: Icon(
                            _speakerMuted
                                ? Icons.volume_off_rounded
                                : Icons.volume_up_rounded,
                            size: 17,
                          ),
                          label: Text(_speakerMuted ? 'Speaker Off' : 'Speaker'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _speakerMuted
                                ? Colors.amber.shade800
                                : _dark,
                            backgroundColor: _speakerMuted
                                ? const Color(0xFFFEF3C7)
                                : Colors.white,
                            side: BorderSide(
                              color: _speakerMuted
                                  ? Colors.amber.shade400
                                  : _cardBorder,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                        if (_isSpeaking || _isThinking)
                          ElevatedButton.icon(
                            onPressed: _interruptAndListen,
                            icon: const Icon(
                              Icons.pan_tool_alt_rounded,
                              size: 16,
                            ),
                            label: const Text('Interrupt'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          )
                        else if (!_isListening && !_isMuted)
                          ElevatedButton.icon(
                            onPressed: _beginListening,
                            icon: const Icon(Icons.mic_rounded, size: 17),
                            label: const Text('Speak'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ElevatedButton.icon(
                          onPressed: _endVoiceCall,
                          icon: const Icon(Icons.call_end_rounded, size: 17),
                          label: const Text('End Call'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDC2626),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () {
              if (!_callActive) {
                _startVoiceCall();
              }
              _submitPrompt(
                'Maize prices this week and Fall Armyworm control tips',
              );
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFDCFCE7)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 16,
                    color: _green,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: RichText(
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      text: TextSpan(
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFF334155),
                        ),
                        children: const [
                          TextSpan(text: 'Try asking: '),
                          TextSpan(
                            text:
                                '"Maize prices this week" or "How to control Fall Armyworm?"',
                            style: TextStyle(
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _compactSelectorPill({
    required IconData icon,
    required String prefix,
    required String value,
    required List<String> options,
    required ValueChanged<String> onChanged,
  }) {
    return PopupMenuButton<String>(
      onSelected: onChanged,
      offset: const Offset(0, 36),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (ctx) => options
          .map(
            (opt) => PopupMenuItem<String>(
              value: opt,
              child: Row(
                children: [
                  Icon(
                    opt == value
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    size: 16,
                    color: opt == value ? _green : _muted,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    opt,
                    style: GoogleFonts.inter(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: _cardBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: _green),
            const SizedBox(width: 5),
            Text(
              prefix.isNotEmpty ? '$prefix $value' : value,
              style: GoogleFonts.inter(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: _dark,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 15,
              color: _muted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveContextColumn(bool isMobile, LiveAiProvider liveAiState) {
    final isStreaming =
        _isThinking || _streamingAgentText.isNotEmpty || liveAiState.streamingReply;
    final hasTranscript = _turns.isNotEmpty || isStreaming;

    return Container(
      color: const Color(0xFFFAFAFA),
      padding: EdgeInsets.all(isMobile ? 10 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.subtitles_outlined, size: 16, color: _green),
              const SizedBox(width: 6),
              Text(
                hasTranscript
                    ? 'Live Transcript & Context'
                    : 'Quick Field Prompts',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: _dark,
                ),
              ),
              const Spacer(),
              if (isStreaming)
                Text(
                  _isSpeaking ? 'Speaking...' : 'Thinking...',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _green,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: !hasTranscript
                ? ListView(
                    children: [
                      ..._quickFieldPrompts.map(
                        (prompt) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: InkWell(
                            onTap: () => _submitPrompt(prompt),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 11,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: _cardBorder),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.auto_awesome,
                                    size: 15,
                                    color: _green,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      prompt,
                                      style: GoogleFonts.inter(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: _dark,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    size: 12,
                                    color: _muted,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (liveAiState.events.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        ...liveAiState.events.take(2).map(_buildEventTile),
                      ],
                    ],
                  )
                : ListView(
                    controller: _scrollCtrl,
                    children: [
                      ..._turns.map(_buildTurnBubble),
                      if (isStreaming)
                        _buildActiveStreamingBubble(
                          _streamingAgentText.isNotEmpty
                              ? _streamingAgentText
                              : liveAiState.currentReply,
                          '',
                        ),
                      if (liveAiState.errorMessage != null && _turns.isEmpty)
                        _buildErrorMessageCard(liveAiState.errorMessage!),
                    ],
                  ),
          ),
          if (_attachedPhotoBytes != null) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.memory(
                      _attachedPhotoBytes!,
                      width: 28,
                      height: 28,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _attachedPhotoName ?? 'Crop photo ready',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: _dark,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 16),
                    onPressed: () => setState(() {
                      _attachedPhotoBytes = null;
                      _attachedPhotoName = null;
                    }),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          _buildPromptComposerRow(),
        ],
      ),
    );
  }

  Widget _buildPromptComposerRow() {
    return Row(
      children: [
        IconButton(
          tooltip: 'Upload crop or field photo',
          onPressed: _pickFieldPhoto,
          icon: const Icon(
            Icons.add_photo_alternate_outlined,
            color: _green,
            size: 20,
          ),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            side: const BorderSide(color: _cardBorder),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: _promptCtrl,
            decoration: InputDecoration(
              hintText: 'Ask or send a note mid-call...',
              hintStyle: GoogleFonts.inter(fontSize: 12.5, color: _muted),
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 11,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _cardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _green, width: 1.4),
              ),
            ),
            onSubmitted: _submitPrompt,
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: () => _submitPrompt(_promptCtrl.text),
          icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
          style: IconButton.styleFrom(
            backgroundColor: _green,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextCopilotBody(LiveAiProvider liveAiState) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: _cardBorder)),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _quickFieldPrompts.map((p) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    elevation: 0,
                    label: Text(
                      p,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _dark,
                      ),
                    ),
                    backgroundColor: const Color(0xFFF8FAFC),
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
        Expanded(
          child: ListView(
            controller: _scrollCtrl,
            padding: const EdgeInsets.all(16),
            children: [
              if (_turns.isEmpty &&
                  !_isThinking &&
                  _streamingAgentText.isEmpty &&
                  liveAiState.liveSummaries.isEmpty &&
                  !liveAiState.streamingReply)
                _buildWelcomeHeroCard(),
              if (liveAiState.events.isNotEmpty) ...[
                Text(
                  'Live Field Activity',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: _muted,
                  ),
                ),
                const SizedBox(height: 8),
                ...liveAiState.events.take(3).map(_buildEventTile),
                const SizedBox(height: 16),
              ],
              ..._turns.map(_buildTurnBubble),
              if (_isThinking ||
                  _streamingAgentText.isNotEmpty ||
                  liveAiState.streamingReply)
                _buildActiveStreamingBubble(
                  _streamingAgentText.isNotEmpty
                      ? _streamingAgentText
                      : liveAiState.currentReply,
                  '',
                ),
              if (liveAiState.errorMessage != null && _turns.isEmpty)
                _buildErrorMessageCard(liveAiState.errorMessage!),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: _cardBorder)),
          ),
          child: _buildPromptComposerRow(),
        ),
      ],
    );
  }

  Widget _buildRecentCallsCard(bool isMobile) {
    final latest = _recentCalls.first;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 12 : 18,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.history_rounded, color: _green, size: 18),
              const SizedBox(width: 8),
              Text(
                'Recent Calls',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: _dark,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: _showAllCallsDialog,
                icon: const Text('View All'),
                label: const Icon(Icons.arrow_forward_rounded, size: 15),
                style: TextButton.styleFrom(
                  foregroundColor: _green,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.schedule_rounded, size: 15, color: _muted),
              const SizedBox(width: 6),
              Text(
                latest.time,
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: _dark,
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Text(
                  latest.query,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: _dark,
                  ),
                ),
              ),
              if (!isMobile) ...[
                const SizedBox(width: 12),
                Icon(Icons.timer_outlined, size: 14, color: _muted),
                const SizedBox(width: 4),
                Text(
                  latest.duration,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: _muted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(width: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 12,
                      color: _green,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      latest.status,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF15803D),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAllCallsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Recent Voice Calls',
          style: GoogleFonts.inter(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        content: SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: _recentCalls
                .map(
                  (c) => ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFDCFCE7),
                      child: Icon(Icons.call_rounded, size: 17, color: _green),
                    ),
                    title: Text(
                      c.query,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    subtitle: Text(
                      '${c.time} • ${c.duration}',
                      style: GoogleFonts.inter(fontSize: 11.5, color: _muted),
                    ),
                    trailing: Text(
                      c.status,
                      style: GoogleFonts.inter(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: _green,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: _green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeHeroCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBBF7D0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.auto_awesome, color: _green, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ask Verdi AI Text Copilot',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _dark,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Ask about crop pests, irrigation timing, regional commodity prices, or cold-chain transport.',
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    color: const Color(0xFF334155),
                  ),
                ),
              ],
            ),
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
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: _green.withValues(alpha: 0.15),
              radius: 15,
              child: const Icon(
                Icons.psychology_rounded,
                color: _green,
                size: 17,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _green.withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Verdi (${_personaShortName()})',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: _green,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _buildMarkdownFormattedBody(text),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildTurnBubble(_VoiceTurn turn) {
    if (turn.isUser) {
      return _buildUserBubble(turn.text);
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: _green, size: 15),
              const SizedBox(width: 6),
              Text(
                turn.speaker,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildMarkdownFormattedBody(turn.text),
        ],
      ),
    );
  }

  Widget _buildMarkdownFormattedBody(String markdownText) {
    if (markdownText.trim().isEmpty) {
      return Text(
        'Listening & generating advice...',
        style: GoogleFonts.inter(fontSize: 13, color: _dark, height: 1.45),
      );
    }

    final lines = markdownText.split('\n');
    final List<Widget> widgets = [];

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) {
        widgets.add(const SizedBox(height: 4));
        continue;
      }

      if (line.startsWith('#')) {
        final cleanHeader = line.replaceAll(RegExp(r'^#+\s*'), '');
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 4),
            child: Text(
              cleanHeader,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: _green,
              ),
            ),
          ),
        );
        continue;
      }

      if (line.startsWith('• ') ||
          line.startsWith('- ') ||
          RegExp(r'^\d+\.\s').hasMatch(line)) {
        final cleanText = line.replaceFirst(RegExp(r'^(•|-|\d+\.)\s*'), '');
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 4, left: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '• ',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _green,
                    fontSize: 13,
                  ),
                ),
                Expanded(child: _parseFormattedRichText(cleanText)),
              ],
            ),
          ),
        );
        continue;
      }

      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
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
        style: GoogleFonts.inter(fontSize: 12.5, color: _dark, height: 1.45),
      ),
    );
  }

  Widget _buildUserBubble(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [_green, _emerald]),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                text,
                style: GoogleFonts.inter(fontSize: 12.5, color: Colors.white),
              ),
            ),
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
            event.type == LiveAiEventType.alert
                ? Icons.warning_amber_rounded
                : Icons.info_outline,
            color: event.severity == LiveAiEventSeverity.high
                ? Colors.orange
                : Colors.blue,
            size: 17,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${event.sourceModule.toUpperCase()}: ${event.title}',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _dark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessageCard(String error) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.amber.shade300),
      ),
      child: Text(
        error,
        style: GoogleFonts.inter(fontSize: 12, color: Colors.amber.shade900),
      ),
    );
  }
}

class _HeroFeatureBadge extends StatelessWidget {
  final String label;
  const _HeroFeatureBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.check_circle_rounded,
          size: 14,
          color: Color(0xFF16A34A),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF334155),
          ),
        ),
      ],
    );
  }
}

class _VoiceWaveformPainter extends CustomPainter {
  final double progress;
  final List<int> bars;
  final bool isActive;

  const _VoiceWaveformPainter({
    required this.progress,
    this.bars = const [],
    this.isActive = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    const barCount = 28;
    final barSpacing = size.width / barCount;
    final paint = Paint()
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < barCount; i++) {
      final distFromCenter =
          (i - (barCount - 1) / 2).abs() / ((barCount - 1) / 2);
      // Leave clean center gap behind circular orb
      if (distFromCenter < 0.25) continue;

      final fade = (1.0 - ((distFromCenter - 0.25) / 0.75)).clamp(0.15, 1.0);
      final double wave;
      if (isActive && bars.length == barCount) {
        wave = (bars[i] / 100.0).clamp(0.16, 1.0);
      } else {
        wave =
            0.45 +
            0.55 * (((i * 0.65 + progress * 6.28318).abs() % 3.14159) / 3.14159);
      }
      final barHeight = (size.height * (isActive ? 0.74 : 0.56)) * fade * wave;

      paint.color = const Color(
        0xFF22C55E,
      ).withValues(alpha: (isActive ? 0.42 : 0.28) + 0.48 * fade);
      final x = i * barSpacing + barSpacing / 2;
      canvas.drawLine(
        Offset(x, centerY - barHeight / 2),
        Offset(x, centerY + barHeight / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _VoiceWaveformPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.isActive != isActive ||
      oldDelegate.bars != bars;
}
