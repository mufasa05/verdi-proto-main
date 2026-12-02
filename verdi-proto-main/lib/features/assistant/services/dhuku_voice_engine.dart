import 'dhuku_voice_engine_stub.dart'
    if (dart.library.js) 'dhuku_voice_engine_web.dart' as impl;

/// Platform-safe bridge that executes the verdi-voice-agent.ai.studio Dhuku
/// streaming AI + 24kHz PCM voice pipeline invisibly behind Verdi's UI.
class DhukuVoiceEngine {
  DhukuVoiceEngine._();
  static final DhukuVoiceEngine instance = DhukuVoiceEngine._();

  static const String webRelayEndpoint = '/api/voice-agent';

  void unlockAudio() => impl.unlockDhukuAudioImpl();

  void stopAudio() => impl.stopDhukuAudioImpl();

  void setSpeakerMuted(bool muted) => impl.setDhukuSpeakerMutedImpl(muted);

  void abort() => impl.abortDhukuStreamImpl();

  List<int> getFrequencyBars([int count = 28]) =>
      impl.getDhukuFrequencyBarsImpl(count);

  Future<void> streamPrompt({
    required String text,
    required String voiceId,
    required bool muteAudio,
    required void Function(String textChunk) onText,
    required void Function(bool isSpeaking) onSpeakingChanged,
    required void Function(String error) onError,
    required void Function() onDone,
  }) {
    return impl.streamDhukuPromptImpl(
      endpoint: webRelayEndpoint,
      text: text,
      voiceId: voiceId,
      muteAudio: muteAudio,
      onText: onText,
      onSpeakingChanged: onSpeakingChanged,
      onError: onError,
      onDone: onDone,
    );
  }
}
