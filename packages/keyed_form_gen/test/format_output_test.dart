// What `build_runner` writes must be exactly what the consuming package's
// own `dart format` would write, or every build reformats the generated
// files and every `dart format` reformats them back. These tests format a
// part the way `lib/builder.dart` does, then run it through a formatter
// configured the way a consumer might be (`page_width: 120`, a pre-3.7
// language version) and expect no change.
import 'package:dart_style/dart_style.dart';
import 'package:keyed_form_gen/src/format_output.dart';
import 'package:keyed_form_gen/src/generators/preamble.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:test/test.dart';

/// A part whose one statement is ~95 columns: split at 80, joined at 120.
const _body = '''
part of 'input.dart';

final value = someFunction(argumentNumberOne, argumentNumberTwo, argumentNumberThree);
''';

const _part = '$generatedFileHeader\n\n$_body';

final _shortStyle = Version(3, 6, 0);

void main() {
  test('the header puts the width marker between the banner and the '
      'ignore-comment, ahead of `part of`', () {
    expect(
      generatedFileHeader,
      '// GENERATED CODE - DO NOT MODIFY BY HAND\n'
      '// dart format width=80\n'
      '\n'
      '$generatedIgnoreComment',
    );
  });

  test('the sample statement is width-sensitive without the marker', () {
    // Guards the tests below: if the statement fit in 80 columns they would
    // pass whether or not the marker works.
    final at80 = DartFormatter(
      languageVersion: DartFormatter.latestLanguageVersion,
    ).format(_body);
    final at120 = DartFormatter(
      languageVersion: DartFormatter.latestLanguageVersion,
      pageWidth: 120,
    ).format(at80);
    expect(at120, isNot(at80));
  });

  test('a consumer formatting at page_width 120 leaves the output '
      'unchanged', () {
    final out = formatGeneratedPart(_part, DartFormatter.latestLanguageVersion);
    final consumer = DartFormatter(
      languageVersion: DartFormatter.latestLanguageVersion,
      pageWidth: 120,
    );
    expect(consumer.format(out), out);
  });

  test('a consumer on a pre-3.7 language version (short style) leaves the '
      'output unchanged', () {
    // The short style ignores `// dart format width=`, so this only holds at
    // the default page width — a dart_style limitation, not ours.
    final out = formatGeneratedPart(_part, _shortStyle);
    expect(DartFormatter(languageVersion: _shortStyle).format(out), out);
  });

  test("formats with the library's language version, not the latest", () {
    final short = formatGeneratedPart(_part, _shortStyle);
    final tall = formatGeneratedPart(
      _part,
      DartFormatter.latestLanguageVersion,
    );
    expect(short, DartFormatter(languageVersion: _shortStyle).format(_part));
    expect(short, isNot(tall));
  });

  test('returns code that does not parse unchanged', () {
    const broken = "part of 'input.dart';\n\nfinal = ;\n";
    expect(
      formatGeneratedPart(broken, DartFormatter.latestLanguageVersion),
      broken,
    );
  });
}
