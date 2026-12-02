import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Non-web (Android/iOS/Desktop) transport for Verdi Voice Agent (verdi-voice-agent.ai.studio).
void unlockDhukuAudioImpl() {}

void stopDhukuAudioImpl() {}

void setDhukuSpeakerMutedImpl(bool muted) {}

List<int> getDhukuFrequencyBarsImpl(int count) => List<int>.filled(count, 8);

void abortDhukuStreamImpl() {}

Future<void> streamDhukuPromptImpl({
  required String endpoint,
  required String text,
  required String voiceId,
  required bool muteAudio,
  required void Function(String textChunk) onText,
  required void Function(bool isSpeaking) onSpeakingChanged,
  required void Function(String error) onError,
  required void Function() onDone,
}) async {
  final client = http.Client();
  try {
    final request = http.Request(
      'POST',
      Uri.parse('https://verdi-voice-agent.ai.studio/api/agent/respond-stream'),
    )
      ..headers['Content-Type'] = 'application/json'
      ..body = jsonEncode({'text': text, 'voice': voiceId});

    final response = await client.send(request).timeout(const Duration(seconds: 25));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      onError('Voice engine HTTP ${response.statusCode}');
      return;
    }

    var receivedAnyText = false;
    await for (final line
        in response.stream.transform(utf8.decoder).transform(const LineSplitter())) {
      final trimmed = line.trim();
      if (!trimmed.startsWith('data:')) continue;
      final payload = trimmed.substring(5).trim();
      if (payload.isEmpty || payload == '[DONE]') continue;
      try {
        final decoded = jsonDecode(payload);
        if (decoded is! Map<String, dynamic>) continue;
        final type = decoded['type']?.toString() ?? '';
        if (type == 'agent_text') {
          final chunk = decoded['text']?.toString().trim() ?? '';
          if (chunk.isNotEmpty) {
            receivedAnyText = true;
            onText(chunk);
          }
        } else if (type == 'error') {
          onError(decoded['message']?.toString() ?? 'Voice engine error');
          return;
        } else if (type == 'done') {
          break;
        }
      } catch (e) {
        debugPrint('Dhuku stream parse warning: $e');
      }
    }

    if (receivedAnyText) {
      onDone();
    } else {
      onError('Empty response from Verdi Voice engine.');
    }
  } catch (e) {
    onError(e.toString());
  } finally {
    client.close();
  }
}
