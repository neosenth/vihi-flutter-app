import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const locales = <String>[
    'en_IN',
    'bn_IN',
    'gu_IN',
    'hi_IN',
    'kn_IN',
    'ml_IN',
    'mr_IN',
    'or_IN',
    'ta_IN',
    'te_IN',
  ];
  const requiredStringKeys = <String>[
    'alertsFilterQuotes',
    'reject',
    'alertTitleQuoteAlert',
    'alertQuoteBestMatch',
    'alertQuoteHighlyRated',
    'alertQuoteSubtitle',
    'alertQuoteSubtitleFallback',
    'alertQuoteOutcomeAccepted',
    'alertQuoteOutcomeRejected',
    'alertQuoteQuotaRefunded',
    'alertSectionToday',
    'alertSectionYesterday',
    'alertSectionLast7Days',
    'alertSectionOlder',
    'alertActorAnd',
    'alertActorOthers',
    'alertTailLikedYourVideo',
    'alertTailStartedFollowingYou',
    'alertTailCommented',
    'alertTailCommentedOnYourVideo',
    'alertTailMentionedYou',
    'alertTailMentionedYouInComments',
    'alertTailRepliedToYourComment',
    'alertTailRepliedToYourCommentGrouped',
    'alertTailSentAQuote',
    'alertTailSharedYourVideo',
    'alertGenericLikedYourVideo',
    'alertGenericStartedFollowingYou',
    'alertGenericCommented',
    'alertGenericCommentedOnYourVideo',
    'alertGenericMentionedYou',
    'alertGenericMentionedYouInComments',
    'alertGenericRepliedToYourComment',
    'alertGenericRepliedToYourCommentGrouped',
    'alertGenericSentAQuote',
    'alertGenericSharedYourVideo',
    'viewQuoteTitle',
    'viewQuoteQuotedPrice',
    'viewQuoteWithdrawn',
  ];
  const requiredMetadataKeys = <String>[
    '@alertQuoteSubtitle',
    '@alertActorOthers',
  ];

  test('all supported locale ARBs include required notification strings', () {
    for (final locale in locales) {
      final file = File('lib/l10n/app_$locale.arb');
      expect(
        file.existsSync(),
        isTrue,
        reason: 'missing ARB for locale $locale',
      );
      final jsonMap =
          json.decode(file.readAsStringSync()) as Map<String, dynamic>;

      expect(
        jsonMap['@@locale'],
        locale,
        reason: 'ARB locale header mismatch for $locale',
      );

      for (final key in requiredStringKeys) {
        expect(
          jsonMap.containsKey(key),
          isTrue,
          reason: 'missing notification key $key in locale $locale',
        );
        final value = jsonMap[key];
        expect(
          value is String && value.trim().isNotEmpty,
          isTrue,
          reason: 'empty notification value for $key in locale $locale',
        );
      }

      for (final key in requiredMetadataKeys) {
        expect(
          jsonMap.containsKey(key),
          isTrue,
          reason: 'missing notification metadata key $key in locale $locale',
        );
        expect(
          jsonMap[key],
          isA<Map<String, dynamic>>(),
          reason: 'invalid notification metadata for $key in locale $locale',
        );
      }
    }
  });
}
