import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

Widget gestClubAppImagePreview(String url) {
  final isNetwork = url.startsWith('http://') || url.startsWith('https://');

  // No Web SEMPRE use network (Image.file usa dart:io)
  if (kIsWeb || isNetwork) {
    return Image.network(url, height: 150, fit: BoxFit.contain);
  }

  // Mobile com caminho local
  return Image.file(File(url), height: 150, fit: BoxFit.contain);
}
