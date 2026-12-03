import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../core/services/verdi_api_service.dart';
import 'shona_speech_stub.dart'
    if (dart.library.js) 'shona_speech_web.dart' as js_bridge;

/// Service handling Shona (sn-ZW) & English (en-ZW) Speech-to-Text (ASR) and Text-to-Speech (TTS).
class ShonaSpeechService {
  ShonaSpeechService._();
  static final ShonaSpeechService instance = ShonaSpeechService._();

  bool _isSpeaking = false;
  bool get isSpeaking => _isSpeaking;

  bool _isListening = false;
  bool get isListening => _isListening;

  // ───────────────────────────────────────────────────────────────────────────
  // Shona / English Text-to-Speech (TTS)
  // ───────────────────────────────────────────────────────────────────────────

  /// Unlocks Web SpeechSynthesis synchronously inside a user tap/click gesture.
  void unlockTts() {
    if (!kIsWeb) return;
    try {
      js_bridge.evalJs('''
        (function() {
          if ('speechSynthesis' in window) {
            try {
              window.speechSynthesis.getVoices();
              var silent = new SpeechSynthesisUtterance(' ');
              silent.volume = 0;
              silent.rate = 10;
              window.speechSynthesis.speak(silent);
            } catch (e) {}
          }
        })();
      ''');
    } catch (_) {}
  }

  /// Speaks [text] in Shona or English using selected voice persona (Kari, Echo, Nova, Onyx, Alloy).
  void speakShona(String text, {String voicePersona = 'Kari', VoidCallback? onComplete}) {
    if (!kIsWeb) {
      debugPrint('Shona TTS is active on Web target.');
      onComplete?.call();
      return;
    }

    try {
      _isSpeaking = true;

      js_bridge.setJsCallback('_onShonaTtsEnd', () {
        _isSpeaking = false;
        onComplete?.call();
      });

      // Clean all markdown formatting & emojis before JSON-safe encoding
      final cleanText = text
          .replaceAll(RegExp(r'#{1,6}\s*'), '')
          .replaceAll(RegExp(r'\*{1,3}'), '')
          .replaceAll('•', ', ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();

      if (cleanText.isEmpty) {
        _isSpeaking = false;
        onComplete?.call();
        return;
      }

      final textJson = jsonEncode(cleanText);
      final personaJson = jsonEncode(voicePersona);

      js_bridge.evalJs('''
        (function(txt, persona) {
          function triggerDone() {
            window._isTtsSpeaking = false;
            if (window._shonaTtsKeepAlive) {
              clearInterval(window._shonaTtsKeepAlive);
              window._shonaTtsKeepAlive = null;
            }
            if (window._shonaTtsWatchdog) {
              clearTimeout(window._shonaTtsWatchdog);
              window._shonaTtsWatchdog = null;
            }
            if (window._onShonaTtsEnd) {
              window._onShonaTtsEnd();
            }
          }

          if (!('speechSynthesis' in window)) {
            triggerDone();
            return;
          }

          try {
            window.speechSynthesis.cancel();
          } catch (e) {}

          window._isTtsSpeaking = true;
          if (window._shonaRecognizer) {
            try { window._shonaRecognizer.abort(); } catch (e) {}
          }

          var finished = false;
          function finishOnce() {
            if (finished) return;
            finished = true;
            setTimeout(triggerDone, 250);
          }

          var utterance = new SpeechSynthesisUtterance(txt);
          utterance.lang = 'en-ZW';
          utterance.rate = 0.98;
          utterance.pitch = 1.0;
          utterance.volume = 1.0;

          utterance.onend = finishOnce;
          utterance.onerror = finishOnce;

          var voices = window.speechSynthesis.getVoices() || [];
          if (voices.length > 0) {
            var selectedVoice = null;
            var targetName = (persona || '').toLowerCase();

            for (var j = 0; j < voices.length; j++) {
              var v = voices[j];
              var name = (v.name || '').toLowerCase();
              var lang = (v.lang || '').toLowerCase();
              if (lang.indexOf('en') !== -1) {
                if (name.indexOf(targetName) !== -1 || name.indexOf('google') !== -1 || name.indexOf('natural') !== -1 || name.indexOf('samantha') !== -1) {
                  selectedVoice = v;
                  break;
                }
              }
            }

            if (!selectedVoice) {
              for (var k = 0; k < voices.length; k++) {
                if ((voices[k].lang || '').toLowerCase().indexOf('en') !== -1) {
                  selectedVoice = voices[k];
                  break;
                }
              }
            }

            if (selectedVoice) utterance.voice = selectedVoice;
          }

          // Chrome pauses long utterances after ~14s unless nudged periodically
          if (window._shonaTtsKeepAlive) clearInterval(window._shonaTtsKeepAlive);
          window._shonaTtsKeepAlive = setInterval(function() {
            try {
              if (window.speechSynthesis.speaking) {
                window.speechSynthesis.resume();
              }
            } catch (e) {}
          }, 5000);

          // Safety watchdog so mic can never stay locked if browser skips onend
          if (window._shonaTtsWatchdog) clearTimeout(window._shonaTtsWatchdog);
          var maxWaitMs = Math.min(45000, Math.max(5000, txt.length * 95));
          window._shonaTtsWatchdog = setTimeout(finishOnce, maxWaitMs);

          try {
            window.speechSynthesis.speak(utterance);
            window.speechSynthesis.resume();
          } catch (e) {
            finishOnce();
          }
        })($textJson, $personaJson);
      ''');
    } catch (e) {
      debugPrint('ShonaSpeechService speak error: $e');
      _isSpeaking = false;
      onComplete?.call();
    }
  }

  /// Stops current speech output.
  void stopShona() {
    if (!kIsWeb) return;
    try {
      js_bridge.evalJs('''
        window._isTtsSpeaking = false;
        if (window._shonaTtsKeepAlive) {
          clearInterval(window._shonaTtsKeepAlive);
          window._shonaTtsKeepAlive = null;
        }
        if (window._shonaTtsWatchdog) {
          clearTimeout(window._shonaTtsWatchdog);
          window._shonaTtsWatchdog = null;
        }
        if ('speechSynthesis' in window) {
          try { window.speechSynthesis.cancel(); } catch (e) {}
        }
      ''');
      _isSpeaking = false;
    } catch (e) {
      debugPrint('ShonaSpeechService stop error: $e');
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Hands-Free VAD Speech Recognition (Silence Auto-Send)
  // ───────────────────────────────────────────────────────────────────────────

  /// Starts listening to microphone audio with configurable language & silence VAD auto-submit.
  void startListeningWithVad({
    required Function(String recognizedText) onResult,
    required Function() onAutoSubmit,
    required Function(bool isListening) onStatus,
    Function(String error)? onError,
    String lang = 'en-US',
    int vadDelayMs = 1800,
  }) {
    if (!kIsWeb) {
      debugPrint('Speech recognition requires Web Speech API');
      onStatus(false);
      onError?.call('Voice microphone requires Chrome or Edge Web browser.');
      return;
    }

    try {
      _isListening = true;
      onStatus(true);

      js_bridge.setJsCallback('_onShonaSpeechResult', (dynamic text) {
        if (text is String && text.isNotEmpty) {
          onResult(text);
        }
      });

      js_bridge.setJsCallback('_onShonaSpeechVadSubmit', () {
        _isListening = false;
        onStatus(false);
        onAutoSubmit();
      });

      js_bridge.setJsCallback('_onShonaSpeechEnd', () {
        _isListening = false;
        onStatus(false);
      });

      js_bridge.setJsCallback('_onShonaSpeechError', (dynamic msg) {
        _isListening = false;
        onStatus(false);
        if (msg is String && msg.isNotEmpty) {
          onError?.call(msg);
        }
      });

      final safeLangJson = jsonEncode(lang);
      final safeDelay = vadDelayMs.clamp(250, 5000);

      js_bridge.evalJs('''
        (function(initialLang, vadMs) {
          var SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
          if (!SpeechRecognition) {
            if (window._onShonaSpeechError) {
              window._onShonaSpeechError('Speech recognition is not supported in this browser. Try Chrome or type your message.');
            }
            return;
          }

          var triedFallback = false;

          function launchRecognizer(langCode) {
            if (window._shonaRecognizer) {
              try { window._shonaRecognizer.abort(); } catch (e) {}
            }

            var rec = new SpeechRecognition();
            window._shonaRecognizer = rec;
            rec.continuous = true;
            rec.interimResults = true;
            rec.lang = langCode;

            var vadTimer = null;
            var lastTranscript = '';

            rec.onresult = function(event) {
              if (window._isTtsSpeaking) {
                return;
              }

              var transcript = '';
              for (var i = 0; i < event.results.length; ++i) {
                transcript += event.results[i][0].transcript;
              }
              if (transcript.trim().length > 0) {
                lastTranscript = transcript;
                if (window._onShonaSpeechResult) {
                  window._onShonaSpeechResult(transcript);
                }

                if (vadTimer) clearTimeout(vadTimer);
                vadTimer = setTimeout(function() {
                  if (window._shonaRecognizer === rec) {
                    try { rec.stop(); } catch (e) {}
                  }
                  if (!window._isTtsSpeaking && window._onShonaSpeechVadSubmit && lastTranscript.trim().length > 1) {
                    window._onShonaSpeechVadSubmit();
                  }
                }, vadMs);
              }
            };

            rec.onerror = function(ev) {
              var code = (ev && ev.error) ? String(ev.error) : '';
              if ((code === 'language-not-supported' || code === 'service-not-allowed') && !triedFallback && langCode !== 'en-ZW') {
                triedFallback = true;
                launchRecognizer('en-ZW');
                return;
              }
              if (code === 'not-allowed') {
                if (window._onShonaSpeechError) {
                  window._onShonaSpeechError('Microphone permission denied. Allow microphone access in your browser address bar.');
                }
                return;
              }
              if (code === 'network' && lastTranscript.trim().length > 1) {
                if (window._onShonaSpeechVadSubmit) {
                  window._onShonaSpeechVadSubmit();
                }
                return;
              }
              if (code === 'no-speech' || code === 'aborted') {
                if (window._onShonaSpeechEnd) window._onShonaSpeechEnd();
                return;
              }
              if (window._onShonaSpeechError) {
                window._onShonaSpeechError('Mic error: ' + (code || 'unavailable'));
              }
            };

            rec.onend = function() {
              if (window._shonaRecognizer === rec && window._onShonaSpeechEnd) {
                window._onShonaSpeechEnd();
              }
            };

            try {
              rec.start();
            } catch (e) {
              if (!triedFallback && langCode !== 'en-ZW') {
                triedFallback = true;
                launchRecognizer('en-ZW');
              } else if (window._onShonaSpeechError) {
                window._onShonaSpeechError('Unable to start microphone listener.');
              }
            }
          }

          launchRecognizer(initialLang);
        })($safeLangJson, $safeDelay);
      ''');
    } catch (e) {
      debugPrint('Shona ASR start VAD listening error: $e');
      _isListening = false;
      onStatus(false);
      onError?.call('Unable to initialize microphone listener.');
    }
  }

  /// Starts normal listening without auto-submit.
  void startListening({
    required Function(String recognizedText) onResult,
    required Function(bool isListening) onStatus,
  }) {
    startListeningWithVad(
      onResult: onResult,
      onAutoSubmit: () {},
      onStatus: onStatus,
    );
  }

  /// Stops Shona speech recognition.
  void stopListening() {
    if (!kIsWeb) return;
    try {
      js_bridge.evalJs('''
        if (window._shonaRecognizer) {
          try { window._shonaRecognizer.stop(); } catch(e){}
        }
      ''');
      _isListening = false;
    } catch (e) {
      debugPrint('Shona ASR stop error: $e');
    }
  }

  /// Transcribes raw WAV audio bytes using the Modal Shona STT model endpoint.
  Future<String?> transcribeShonaWavBytes(Uint8List audioBytes) async {
    return VerdiApiService.instance.transcribeShonaAudio(audioBytes);
  }
}


