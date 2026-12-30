import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';

void main() {
  void gone(String input, List<String> secrets) {
    final out = scrubText(input);
    for (final s in secrets) {
      expect(out, isNot(contains(s)), reason: '"$input" became "$out"');
    }
  }

  test('emails, phone numbers and one-time codes are removed', () {
    gone('No account for test.user+1@example.com.', [
      'test.user',
      'example.com',
    ]);
    gone('to=a@b.example', ['a@b']);
    gone('Call 9876543210 now', ['9876543210']);
    gone('Call +91 98765 43210 now', ['98765', '43210']);
    gone('Call +91-98765-43210 now', ['98765', '43210']);
    gone('Code 482913 is wrong', ['482913']);
    gone('Code 482 913 is wrong', ['482', '913']);
    gone('Code:482913.', ['482913']);
  });

  test('links, ids and tokens are removed; the host stays', () {
    const id = '3f2504e0-4f89-41d3-9a0c-0305e82c3301';
    gone('GET https://api.example.test/v1/people/$id?q=kavi failed', [
      id,
      'kavi',
      '/v1/people',
    ]);
    expect(
      scrubText('GET https://api.example.test/v1/people/7?q=kavi failed'),
      'GET https://api.example.test/[path] failed',
    );
    gone('https://user:pw@host.test/x', ['user', 'pw']);
    gone('no route for /people/$id?name=kavi', [id, 'kavi']);
    gone('Authorization: Bearer abc.def-ghi', ['abc.def']);
    gone('token eyJhbGciOiJ.eyJzdWIi.c2ln', ['eyJ']);
  });

  test('the text a parser failed on is dropped with the lines below', () {
    expect(
      scrubText(
        'FormatException: Unexpected character (at character 1)\nKavi said hello\n^',
      ),
      'FormatException: Unexpected character (at character 1)',
    );
  });

  test('useful parts of an error stay', () {
    const keep =
        "type 'Null' is not a subtype of type 'String' in type cast (code 404, line 12)";
    expect(scrubText(keep), keep);
    expect(scrubText('x' * 900).length, maxScrubbedLength);
    expect(scrubText(''), '');
  });
}
