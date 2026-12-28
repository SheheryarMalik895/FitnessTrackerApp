import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Runs before every test file. The default test font draws each letter as a
/// wide square, which makes normal text overflow. Roboto has realistic widths.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  final font = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/Roboto-Medium.ttf',
  );
  if (font.existsSync()) {
    final bytes = ByteData.sublistView(font.readAsBytesSync());
    for (final variant in ['regular', 'italic', '500', '600', '700', '800']) {
      final loader = FontLoader('PlusJakartaSans_$variant')
        ..addFont(Future.value(bytes));
      await loader.load();
    }
  }
  await testMain();
}
