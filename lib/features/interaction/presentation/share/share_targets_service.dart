import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

@immutable
class NativeShareTarget {
  const NativeShareTarget({
    required this.packageName,
    required this.label,
    this.brandKey,
    this.iconBytes,
  });

  final String packageName;
  final String label;
  final String? brandKey;
  final Uint8List? iconBytes;

  factory NativeShareTarget.fromMap(Map<dynamic, dynamic> map) {
    final iconBase64 = (map['iconBase64'] as String? ?? '').trim();
    return NativeShareTarget(
      packageName: (map['packageName'] as String? ?? '').trim(),
      label: (map['label'] as String? ?? '').trim(),
      brandKey: (map['brandKey'] as String?)?.trim(),
      iconBytes: iconBase64.isEmpty ? null : base64Decode(iconBase64),
    );
  }
}

class ShareTargetVisualSpec {
  const ShareTargetVisualSpec({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;
}

class ShareTargetsService {
  ShareTargetsService();

  static const MethodChannel _channel = MethodChannel(
    'com.neosenth.vihi/share_targets',
  );

  Future<List<NativeShareTarget>> getShareTargets() async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      return const [];
    }
    try {
      final raw = await _channel.invokeListMethod<dynamic>('getShareTargets');
      if (raw == null) {
        return const [];
      }
      return raw
          .whereType<Map<dynamic, dynamic>>()
          .map(NativeShareTarget.fromMap)
          .where(
            (target) =>
                target.packageName.isNotEmpty &&
                target.label.isNotEmpty &&
                !_isClipboardLikeTarget(target),
          )
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<bool> shareTextToTarget({
    required String packageName,
    required String text,
    String? subject,
  }) async {
    if ((!Platform.isAndroid && !Platform.isIOS) ||
        packageName.trim().isEmpty ||
        text.trim().isEmpty) {
      return false;
    }
    try {
      final didShare = await _channel.invokeMethod<bool>('shareTextToTarget', {
        'packageName': packageName.trim(),
        'text': text.trim(),
        'subject': subject?.trim(),
      });
      return didShare ?? false;
    } catch (_) {
      return false;
    }
  }
}

final shareTargetsServiceProvider = Provider<ShareTargetsService>((ref) {
  return ShareTargetsService();
});

bool _isClipboardLikeTarget(NativeShareTarget target) {
  final packageName = target.packageName.toLowerCase();
  final label = target.label.toLowerCase();
  return packageName.contains('clipboard') ||
      label.contains('copy to clipboard') ||
      label == 'clipboard';
}

ShareTargetVisualSpec shareTargetVisualSpecFor(NativeShareTarget target) {
  final packageName = target.packageName.toLowerCase();
  final brandKey = (target.brandKey ?? '').toLowerCase();
  final label = target.label.trim().isEmpty ? 'Share' : target.label.trim();

  bool hasAny(Iterable<String> patterns) {
    for (final pattern in patterns) {
      if (packageName.contains(pattern) || brandKey == pattern) {
        return true;
      }
    }
    return false;
  }

  if (hasAny(const ['whatsapp', 'com.whatsapp'])) {
    return const ShareTargetVisualSpec(
      label: 'WhatsApp',
      icon: Iconsax.whatsapp_copy,
      color: Color(0xFF25D366),
    );
  }
  if (hasAny(const ['instagram', 'com.instagram.android'])) {
    return const ShareTargetVisualSpec(
      label: 'Instagram',
      icon: Iconsax.instagram_copy,
      color: Color(0xFFE1306C),
    );
  }
  // Messenger must be matched before the generic Facebook case because its
  // package (com.facebook.orca) also contains "facebook".
  if (hasAny(const ['messenger', 'orca', 'com.facebook.orca'])) {
    return const ShareTargetVisualSpec(
      label: 'Messenger',
      icon: Iconsax.message_copy,
      color: Color(0xFF0084FF),
    );
  }
  if (hasAny(const ['facebook', 'com.facebook.katana'])) {
    return const ShareTargetVisualSpec(
      label: 'Facebook',
      icon: Iconsax.facebook_copy,
      color: Color(0xFF1877F2),
    );
  }
  if (hasAny(const ['snapchat', 'com.snapchat.android'])) {
    return const ShareTargetVisualSpec(
      label: 'Snapchat',
      icon: Iconsax.messages_2_copy,
      color: Color(0xFFFFFC00),
    );
  }
  if (hasAny(const ['telegram', 'org.telegram.messenger'])) {
    return const ShareTargetVisualSpec(
      label: 'Telegram',
      icon: Iconsax.send_2_copy,
      color: Color(0xFF229ED9),
    );
  }
  if (hasAny(const ['gmail', 'com.google.android.gm'])) {
    return const ShareTargetVisualSpec(
      label: 'Gmail',
      icon: Iconsax.sms_copy,
      color: Color(0xFFEA4335),
    );
  }
  if (hasAny(const ['messages', 'sms', 'mms'])) {
    return const ShareTargetVisualSpec(
      label: 'Messages',
      icon: Iconsax.sms_copy,
      color: Color(0xFF34B7F1),
    );
  }
  if (hasAny(const ['x', 'twitter'])) {
    return const ShareTargetVisualSpec(
      label: 'X',
      icon: Iconsax.message_copy,
      color: Color(0xFF101010),
    );
  }
  if (hasAny(const ['threads'])) {
    return const ShareTargetVisualSpec(
      label: 'Threads',
      icon: Iconsax.message_copy,
      color: Color(0xFF101010),
    );
  }
  return ShareTargetVisualSpec(
    label: label,
    icon: Iconsax.share_copy,
    color: const Color(0xFF343A40),
  );
}
