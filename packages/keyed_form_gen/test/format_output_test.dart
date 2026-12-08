// What `build_runner` writes must be exactly what the consuming package's
// own `dart format` would write, or every build reformats the generated
// files and every `dart format` reformats them back. These tests format a
// part the way `lib/builder.dart` does, then run it through a formatter
// configured the way a consumer might be (`page_width: 120`, a pre-3.7
// language version) and expect no change, at the default width and at a
// `page_width` builder option.
import 'package:build/build.dart';
import 'package:dart_style/dart_style.dart';
import 'package:keyed_form_gen/builder.dart';
import 'package:keyed_form_gen/src/format_output.dart';
import 'package:keyed_form_gen/src/generators/preamble.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:test/test.dart';

/// A part whose one statement is ~95 columns: split at 80, joined at 120.
const _body = '''
part of 'input.dart';

final value = someFunction(argumentNumberOne, argumentNumberTwo, argumentNumberThree);
''';

final _part = '${generatedFileHeader()}\n\n$_body';

/// [_part] with the header a `page_width: 120` builder option writes.
final _part120 = '${generatedFileHeader(120)}\n\n$_body';

final _shortStyle = Version(3, 6, 0);

void main() {
  test('the header puts the width marker between the banner and the '
      'ignore-comment, ahead of `part of`', () {
    expect(
      generatedFileHeader(),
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

  group('page_width option', () {
    test('the header carries the configured width', () {
      expect(
        generatedFileHeader(120),
        '// GENERATED CODE - DO NOT MODIFY BY HAND\n'
        '// dart format width=120\n'
        '\n'
        '$generatedIgnoreComment',
      );
    });

    test('formats at the configured width', () {
      final out = formatGeneratedPart(
        _part120,
        DartFormatter.latestLanguageVersion,
        pageWidth: 120,
      );
      expect(
        out,
        DartFormatter(
          languageVersion: DartFormatter.latestLanguageVersion,
          pageWidth: 120,
        ).format(_part120),
      );
      final at80 = formatGeneratedPart(
        _part,
        DartFormatter.latestLanguageVersion,
      );
      // Same body, so the only differences are the marker and the wrapping.
      expect(out.replaceFirst('width=120', 'width=80'), isNot(at80));
    });

    for (final consumerWidth in [80, 100, 120]) {
      test('a consumer formatting at page_width $consumerWidth leaves '
          'width-120 output unchanged', () {
        final out = formatGeneratedPart(
          _part120,
          DartFormatter.latestLanguageVersion,
          pageWidth: 120,
        );
        final consumer = DartFormatter(
          languageVersion: DartFormatter.latestLanguageVersion,
          pageWidth: consumerWidth,
        );
        expect(consumer.format(out), out);
      });
    }

    test('a short-style consumer whose page_width matches the option leaves '
        'the output unchanged', () {
      final out = formatGeneratedPart(_part120, _shortStyle, pageWidth: 120);
      final consumer = DartFormatter(
        languageVersion: _shortStyle,
        pageWidth: 120,
      );
      expect(consumer.format(out), out);
    });

    test('pageWidthFromConfig defaults to 80', () {
      expect(pageWidthFromConfig(const {}), 80);
      expect(pageWidthFromConfig(const {'other': 1}), 80);
    });

    test('pageWidthFromConfig reads an int or a numeric string', () {
      expect(pageWidthFromConfig(const {'page_width': 120}), 120);
      expect(pageWidthFromConfig(const {'page_width': ' 100 '}), 100);
    });

    for (final bad in <Object?>[0, -1, 1.5, 'wide', '', null, true]) {
      test('pageWidthFromConfig rejects ${bad is String ? "'$bad'" : bad}', () {
        expect(
          () => pageWidthFromConfig({'page_width': bad}),
          throwsA(
            isA<ArgumentError>().having(
              (e) => e.toString(),
              'message',
              contains('page_width'),
            ),
          ),
        );
      });
    }

    test('keyedFormBuilder fails fast on an invalid page_width', () {
      expect(
        () => keyedFormBuilder(const BuilderOptions({'page_width': 'wide'})),
        throwsArgumentError,
      );
      expect(
        keyedFormBuilder(const BuilderOptions({'page_width': 120})),
        isA<Builder>(),
      );
    });
  });
}
