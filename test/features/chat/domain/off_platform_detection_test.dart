import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/features/chat/domain/off_platform_detection.dart';

void main() {
  test('detects Indian phone numbers in common formats', () {
    expect(looksLikeContactExchange('call me 9876543210'), isTrue);
    expect(looksLikeContactExchange('+91 98765 43210 pe baat karo'), isTrue);
    expect(looksLikeContactExchange('mera number 098765-43210 hai'), isTrue);
  });

  test('detects UPI handles but not e-mail addresses', () {
    expect(looksLikeContactExchange('pay to rahul123@ybl'), isTrue);
    expect(looksLikeContactExchange('send to shop.4u@okicici please'), isTrue);
    expect(looksLikeContactExchange('mail me at rahul@gmail.com'), isFalse);
  });

  test('detects payment app mentions', () {
    expect(looksLikeContactExchange('gpay kar do advance'), isTrue);
    expect(looksLikeContactExchange('PhonePe pe bhej dena'), isTrue);
    expect(looksLikeContactExchange('Paytm number dena'), isTrue);
  });

  test('ignores normal work conversation', () {
    expect(looksLikeContactExchange('I can come tomorrow at 10'), isFalse);
    expect(looksLikeContactExchange('price 500 final'), isFalse);
    expect(looksLikeContactExchange(''), isFalse);
    expect(
      looksLikeContactExchange('the wall is 12 feet, need 2 coats'),
      isFalse,
    );
  });
}
