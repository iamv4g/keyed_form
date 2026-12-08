import 'package:dart_style/dart_style.dart';
import 'package:pub_semver/pub_semver.dart';

import 'generators/preamble.dart';

/// The page width generated files are formatted at when the `page_width`
/// builder option is not set: the width `source_gen`'s own default part
/// formatter uses.
const defaultPageWidth = 80;

/// The `page_width` builder option, read from a `build.yaml` like:
///
/// ```yaml
/// targets:
///   $default:
///     builders:
///       keyed_form_gen:
///         options:
///           page_width: 100
/// ```
///
/// Returns [defaultPageWidth] if the option is absent. Accepts a positive
/// integer, or a string holding one (as `--define` may pass it); anything
/// else throws an [ArgumentError] naming the option, so a typo fails the
/// build instead of silently falling back to 80.
int pageWidthFromConfig(Map<String, dynamic> config) {
  const key = 'page_width';
  if (!config.containsKey(key)) return defaultPageWidth;
  final raw = config[key];
  final width = switch (raw) {
    int() => raw,
    String() => int.tryParse(raw.trim()),
    _ => null,
  };
  if (width == null || width < 1) {
    throw ArgumentError.value(
      raw,
      'keyed_form_gen option `$key`',
      'must be a positive integer',
    );
  }
  return width;
}

/// The marker that pins a generated file's page width to [pageWidth],
/// whatever the consuming package's `formatter: page_width` is.
///
/// Without it, a package whose `analysis_options.yaml` sets a different
/// `page_width` reflows every generated file on `dart format`, and the next
/// `build_runner` run reflows it back. `source_gen`'s own default part
/// formatter writes the same marker at 80.
///
/// `dart format` reads it only in the tall style (language version 3.7 and
/// later); the short style always formats at the consumer's page width, so
/// there the generated file is stable only when the `page_width` builder
/// option equals that width.
String dartFormatWidthComment([int pageWidth = defaultPageWidth]) =>
    '// dart format width=$pageWidth';

/// The header of every generated `.kfg.dart` part file, written before
/// `part of`: the "GENERATED CODE" banner, [dartFormatWidthComment] for
/// [pageWidth] and [generatedIgnoreComment].
String generatedFileHeader([int pageWidth = defaultPageWidth]) =>
    '// GENERATED CODE - DO NOT MODIFY BY HAND\n'
    '${dartFormatWidthComment(pageWidth)}\n'
    '\n'
    '$generatedIgnoreComment';

/// Formats a generated part file the way `dart format` formats it in the
/// consuming package: with that library's [languageVersion], so a package
/// below Dart 3.7 gets the short style and a newer one the tall style, and
/// at [pageWidth], which must match the width in the file's header.
///
/// Returns [code] unchanged if formatting fails (for instance, it doesn't
/// parse), so a generator bug still leaves an inspectable file behind.
String formatGeneratedPart(
  String code,
  Version languageVersion, {
  int pageWidth = defaultPageWidth,
}) {
  try {
    return DartFormatter(
      languageVersion: languageVersion,
      pageWidth: pageWidth,
    ).format(code);
  } catch (_) {
    return code;
  }
}
