import 'package:flutter_test/flutter_test.dart';
import 'package:vihi/core/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('development defaults point to dev endpoints', () {
      expect(AppConfig.development.environment, Environment.development);
      expect(
        AppConfig.development.apiBaseUrl,
        'https://api.vihi.now',
      );
      expect(
        AppConfig.development.shareLinkBaseUrl,
        'https://vihi.now',
      );
    });

    test('production defaults point to prod endpoints', () {
      expect(AppConfig.production.environment, Environment.production);
      expect(AppConfig.production.apiBaseUrl, 'https://api.vihi.now');
      expect(
        AppConfig.production.shareLinkBaseUrl,
        'https://vihi.now',
      );
    });
  });
}
