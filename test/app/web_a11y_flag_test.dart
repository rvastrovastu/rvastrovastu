import 'package:flutter_test/flutter_test.dart';
import 'package:rv_astro_vastu/main.dart';

void main() {
  test('?a11y=1 asks for the accessibility layer', () {
    expect(
      webAccessibilityRequested(
        Uri.parse('https://www.rvastrovastu.com/app/?a11y=1#/home'),
      ),
      isTrue,
    );
    expect(
      webAccessibilityRequested(Uri.parse('https://x.com/app/?a11y=on')),
      isTrue,
    );
  });

  test('without it, nothing changes', () {
    expect(
      webAccessibilityRequested(
        Uri.parse('https://www.rvastrovastu.com/app/#/home'),
      ),
      isFalse,
    );
    expect(
      webAccessibilityRequested(Uri.parse('https://x.com/app/?a11y=0')),
      isFalse,
    );
  });
}
