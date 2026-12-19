import 'package:flutter_test/flutter_test.dart';

import '../../tool/check_imports.dart';

void main() {
  late StringBuffer out;
  late StringBuffer err;

  setUp(() {
    out = StringBuffer();
    err = StringBuffer();
  });

  test('the repository respects the import boundaries', () {
    expect(
      runCheckImports(const [], out: out, err: err),
      0,
      reason: '$err',
    );
    expect(out.toString(), contains('Import boundaries OK.'));
  });

  test('--help prints usage and exits 0', () {
    expect(runCheckImports(['-h'], out: out, err: err), 0);
    expect(out.toString(), contains('Usage:'));
  });

  test('unknown arguments exit 64 with usage on stderr', () {
    expect(runCheckImports(['lib'], out: out, err: err), 64);
    expect(err.toString(), contains('Unknown argument: lib'));
    expect(err.toString(), contains('Usage:'));
  });
}
