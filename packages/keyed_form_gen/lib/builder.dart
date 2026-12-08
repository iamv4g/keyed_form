/// The `build_runner` entry point — see [keyedFormBuilder].
library;

import 'package:build/build.dart';
import 'package:source_gen/source_gen.dart';

import 'src/format_output.dart';
import 'src/keyed_form_generator.dart';

/// Builder factory for keyed_form_gen.
///
/// A [PartBuilder] (own `.kfg.dart` extension), NOT a
/// [SharedPartBuilder]: the generated schema classes must be resolvable as a
/// real source file *before* the shared-part phase runs, so that a
/// `@riverpod` / dart_mappable signature is allowed to name one
/// (`KeyedFormController<ItineraryBuilderSchema>`). A shared part would be
/// materialised in the same phase and read back as an invalid type.
///
/// Options (from `build.yaml`):
///
/// - `page_width`: the width generated files are formatted at, and pinned to
///   with a `// dart format width=` marker. Defaults to 80. See
///   [pageWidthFromConfig].
Builder keyedFormBuilder(BuilderOptions options) {
  final pageWidth = pageWidthFromConfig(options.config);
  return PartBuilder(
    [const KeyedFormGenerator()],
    '.kfg.dart',
    // Ahead of `part of`, alongside the standard "GENERATED CODE" banner: the
    // `// dart format width=<page_width>` marker, which keeps a consumer's
    // own `formatter: page_width` from reflowing the file, and the
    // ignore-comment, which survives `dart format` untouched there instead of
    // drifting relative to whatever follows it in the body.
    header: generatedFileHeader(pageWidth),
    writeDescriptions: false,
    formatOutput: (code, languageVersion) =>
        formatGeneratedPart(code, languageVersion, pageWidth: pageWidth),
  );
}
