// ignore: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';

final Set<String> _registeredViewTypes = <String>{};

Widget getEmbeddedSubAiView(String url, {int reloadToken = 0}) {
  final viewType = 'verdi-sub-ai-iframe-${url.hashCode}-$reloadToken';

  if (!_registeredViewTypes.contains(viewType)) {
    _registeredViewTypes.add(viewType);
    ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
      final iframe = html.IFrameElement()
        ..src = url
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.borderRadius = '14px'
        ..style.backgroundColor = '#FFFFFF'
        ..allow =
            'microphone; camera; autoplay; display-capture; clipboard-read; clipboard-write; encrypted-media';
      return iframe;
    });
  }

  return HtmlElementView(viewType: viewType);
}
