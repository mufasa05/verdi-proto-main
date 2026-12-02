// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:convert';
import 'dart:js' as js;

bool _engineInitialized = false;

void _ensureEngineScript() {
  if (_engineInitialized) return;
  _engineInitialized = true;

  js.context.callMethod('eval', [
    r'''
    (function() {
      if (window._verdiDhukuEngine) return;
      window._verdiDhukuEngine = {
        ctx: null,
        analyser: null,
        nextStartTime: 0,
        activeSources: new Set(),
        speakerMuted: false,
        abortCtrl: null,
        unlockAudio: function() {
          try {
            if (!this.ctx || this.ctx.state === 'closed') {
              var AC = window.AudioContext || window.webkitAudioContext;
              this.ctx = new AC({ sampleRate: 24000 });
              this.analyser = this.ctx.createAnalyser();
              this.analyser.fftSize = 128;
              this.analyser.smoothingTimeConstant = 0.78;
              this.analyser.connect(this.ctx.destination);
            }
            if (this.ctx.state === 'suspended') {
              this.ctx.resume();
            }
          } catch (e) {}
        },
        stopAudio: function() {
          this.activeSources.forEach(function(src) {
            try { src.stop(); src.disconnect(); } catch (e) {}
          });
          this.activeSources.clear();
          this.nextStartTime = 0;
          window._isTtsSpeaking = false;
          if (window._onDhukuSpeakingChanged) {
            window._onDhukuSpeakingChanged(false);
          }
        },
        setSpeakerMuted: function(m) {
          this.speakerMuted = !!m;
          if (this.speakerMuted) {
            this.stopAudio();
          }
        },
        enqueuePCM: function(base64Str, sampleRate) {
          if (!base64Str || this.speakerMuted) return;
          var rate = sampleRate || 24000;
          this.unlockAudio();
          if (!this.ctx) return;

          var bin = window.atob(base64Str);
          var len = bin.length;
          var bytes = new Uint8Array(len);
          for (var i = 0; i < len; i++) {
            bytes[i] = bin.charCodeAt(i);
          }
          var sampleCount = Math.floor(len / 2);
          if (sampleCount <= 0) return;

          var int16 = new Int16Array(bytes.buffer, 0, sampleCount);
          var float32 = new Float32Array(sampleCount);
          for (var j = 0; j < sampleCount; j++) {
            float32[j] = int16[j] / 32768.0;
          }

          var audioBuf = this.ctx.createBuffer(1, sampleCount, rate);
          audioBuf.getChannelData(0).set(float32);

          var src = this.ctx.createBufferSource();
          src.buffer = audioBuf;
          if (this.analyser) {
            src.connect(this.analyser);
          } else {
            src.connect(this.ctx.destination);
          }

          var now = this.ctx.currentTime;
          if (this.nextStartTime < now) {
            this.nextStartTime = now;
          }
          src.start(this.nextStartTime);
          this.nextStartTime += audioBuf.duration;
          this.activeSources.add(src);
          window._isTtsSpeaking = true;
          if (window._onDhukuSpeakingChanged) {
            window._onDhukuSpeakingChanged(true);
          }

          var self = this;
          src.onended = function() {
            self.activeSources.delete(src);
            if (self.activeSources.size === 0) {
              window._isTtsSpeaking = false;
              if (window._onDhukuSpeakingChanged) {
                window._onDhukuSpeakingChanged(false);
              }
            }
          };
        },
        getFrequencyBars: function(count) {
          var n = count || 28;
          if (!this.analyser || this.activeSources.size === 0) {
            return '';
          }
          var freq = new Uint8Array(this.analyser.frequencyBinCount);
          this.analyser.getByteFrequencyData(freq);
          var step = Math.max(1, Math.floor(freq.length / n));
          var out = [];
          for (var i = 0; i < n; i++) {
            var val = freq[Math.min(i * step, freq.length - 1)] || 0;
            out.push(Math.max(8, Math.round((val / 255.0) * 100)));
          }
          return out.join(',');
        },
        abort: function() {
          if (this.abortCtrl) {
            try { this.abortCtrl.abort(); } catch (e) {}
            this.abortCtrl = null;
          }
          this.stopAudio();
        },
        streamPrompt: async function(endpoint, text, voiceId, muteAudio) {
          this.abort();
          if (!muteAudio) this.unlockAudio();

          var ctrl = new AbortController();
          this.abortCtrl = ctrl;
          var hadText = false;
          var hadError = false;

          try {
            var resp = await fetch(endpoint, {
              method: 'POST',
              headers: { 'Content-Type': 'application/json' },
              body: JSON.stringify({ text: text, voice: voiceId }),
              signal: ctrl.signal
            });

            var ctype = (resp.headers.get('content-type') || '').toLowerCase();
            if (!resp.ok || ctype.indexOf('text/html') !== -1) {
              if (window._onDhukuError) {
                window._onDhukuError('Relay unavailable (' + resp.status + ')');
              }
              return;
            }

            if (!resp.body) {
              if (window._onDhukuError) {
                window._onDhukuError('Empty stream body from voice engine');
              }
              return;
            }

            var reader = resp.body.getReader();
            var decoder = new TextDecoder('utf-8');
            var buffer = '';

            while (true) {
              if (ctrl.signal.aborted) {
                await reader.cancel();
                return;
              }
              var res = await reader.read();
              if (res.done) break;
              buffer += decoder.decode(res.value, { stream: true });
              var lines = buffer.split('\n');
              buffer = lines.pop() || '';
              for (var i = 0; i < lines.length; i++) {
                var raw = lines[i].trim();
                if (!raw.startsWith('data:')) continue;
                var dataStr = raw.slice(5).trim();
                if (!dataStr || dataStr === '[DONE]') continue;
                try {
                  var ev = JSON.parse(dataStr);
                  var t = String(ev.type || '');
                  if (t === 'agent_text') {
                    var txt = String(ev.text || '').trim();
                    if (txt && window._onDhukuText) {
                      hadText = true;
                      window._onDhukuText(txt);
                    }
                  } else if (t === 'audio_chunk') {
                    if (!muteAudio && !this.speakerMuted && ev.data) {
                      this.enqueuePCM(String(ev.data), Number(ev.sample_rate || 24000));
                    }
                  } else if (t === 'error') {
                    hadError = true;
                    if (window._onDhukuError) {
                      window._onDhukuError(String(ev.message || 'Voice engine error'));
                    }
                    return;
                  }
                } catch (parseErr) {}
              }
            }

            if (!hadError) {
              if (hadText) {
                if (window._onDhukuDone) window._onDhukuDone();
              } else if (window._onDhukuError) {
                window._onDhukuError('No response returned from voice engine');
              }
            }
          } catch (err) {
            if (err && err.name === 'AbortError') return;
            if (window._onDhukuError) {
              window._onDhukuError(err && err.message ? err.message : 'Voice stream interrupted');
            }
          }
        }
      };
    })();
    ''',
  ]);
}

void unlockDhukuAudioImpl() {
  _ensureEngineScript();
  try {
    js.context['_verdiDhukuEngine']?.callMethod('unlockAudio', []);
  } catch (_) {}
}

void stopDhukuAudioImpl() {
  _ensureEngineScript();
  try {
    js.context['_verdiDhukuEngine']?.callMethod('stopAudio', []);
  } catch (_) {}
}

void setDhukuSpeakerMutedImpl(bool muted) {
  _ensureEngineScript();
  try {
    js.context['_verdiDhukuEngine']?.callMethod('setSpeakerMuted', [muted]);
  } catch (_) {}
}

void abortDhukuStreamImpl() {
  _ensureEngineScript();
  try {
    js.context['_verdiDhukuEngine']?.callMethod('abort', []);
  } catch (_) {}
}

List<int> getDhukuFrequencyBarsImpl(int count) {
  _ensureEngineScript();
  try {
    final csv =
        js.context['_verdiDhukuEngine']?.callMethod('getFrequencyBars', [count]);
    if (csv is String && csv.isNotEmpty) {
      return csv
          .split(',')
          .map((s) => int.tryParse(s) ?? 8)
          .toList(growable: false);
    }
  } catch (_) {}
  return List<int>.filled(count, 8);
}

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
  _ensureEngineScript();

  js.context['_onDhukuText'] = (dynamic chunk) {
    if (chunk is String && chunk.isNotEmpty) onText(chunk);
  };
  js.context['_onDhukuSpeakingChanged'] = (dynamic playing) {
    onSpeakingChanged(playing == true);
  };
  js.context['_onDhukuError'] = (dynamic msg) {
    onError(msg?.toString() ?? 'Voice stream error');
  };
  js.context['_onDhukuDone'] = () {
    onDone();
  };

  js.context['_verdiDhukuEngine']?.callMethod('streamPrompt', [
    endpoint,
    text,
    voiceId,
    muteAudio,
  ]);
  // Silence dart:convert unused warning cleanly if omitted elsewhere
  assert(jsonEncode({'ok': true}).isNotEmpty);
}
