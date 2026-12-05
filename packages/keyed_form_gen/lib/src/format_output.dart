import 'package:dart_style/dart_style.dart';
import 'package:pub_semver/pub_semver.dart';

import 'generators/preamble.dart';

/// Pins the page width of a generated file, whatever the consuming package's
/// `formatter: page_width` is.
///
/// The generator always formats at 80 columns. Without this marker, a
/// package whose `analysis_options.yaml` sets a different `page_width`
/// reflows every generated file on `dart format`, and the next
/// `build_runner` run reflows it back. This is the same marker
/// `source_gen`'s own default part formatter writes.
///
/// `dart format` reads it only in the tall style (language version 3.7 and
/// later); the short style always formats at the consumer's page width.
const dartFormatWidthComment = '// dart format width=80';

/// The header of every generated `.kfg.dart` part file, written before
/// `part of`: the "GENERATED CODE" banner, [dartFormatWidthComment] and
/// [generatedIgnoreComment].
const generatedFileHeader =
    '// GENERATED CODE - DO NOT MODIFY BY HAND\n'
    '$dartFormatWidthComment\n'
    '\n'
    '$generatedIgnoreComment';

/// Formats a generated part file the way `dart format` formats it in the
/// consuming package: with that library's [languageVersion], so a package
/// below Dart 3.7 gets the short style and a newer one the tall style.
///
/// Returns [code] unchanged if formatting fails (for instance, it doesn't
/// parse), so a generator bug still leaves an inspectable file behind.
String formatGeneratedPart(String code, Version languageVersion) {
  try {
    return DartFormatter(languageVersion: languageVersion).format(code);
  } catch (_) {
    return code;
  }
}
