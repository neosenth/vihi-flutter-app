import 'package:vihi_api/gig/v1/gig.pb.dart' as gigv1;

const String gigTypeOnsiteKey = 'onsite';
const String gigTypeRemoteKey = 'remote';
const String gigTypeHybridKey = 'hybrid';

gigv1.GigType gigTypeFromKey(String? value) {
  switch ((value ?? '').trim().toLowerCase()) {
    case gigTypeOnsiteKey:
      return gigv1.GigType.GIG_TYPE_ONSITE;
    case gigTypeRemoteKey:
      return gigv1.GigType.GIG_TYPE_REMOTE;
    case gigTypeHybridKey:
      return gigv1.GigType.GIG_TYPE_HYBRID;
    default:
      return gigv1.GigType.GIG_TYPE_UNSPECIFIED;
  }
}

String gigTypeKey(gigv1.GigType gigType) {
  switch (gigType) {
    case gigv1.GigType.GIG_TYPE_ONSITE:
      return gigTypeOnsiteKey;
    case gigv1.GigType.GIG_TYPE_REMOTE:
      return gigTypeRemoteKey;
    case gigv1.GigType.GIG_TYPE_HYBRID:
      return gigTypeHybridKey;
    default:
      return '';
  }
}

String gigTypeLabel(gigv1.GigType gigType) {
  switch (gigType) {
    case gigv1.GigType.GIG_TYPE_ONSITE:
      return 'Onsite';
    case gigv1.GigType.GIG_TYPE_REMOTE:
      return 'Remote';
    case gigv1.GigType.GIG_TYPE_HYBRID:
      return 'Hybrid';
    default:
      return '';
  }
}

String normalizedGigTypeSelection(String? value) {
  final key = gigTypeKey(gigTypeFromKey(value));
  return key.isEmpty ? gigTypeOnsiteKey : key;
}

bool gigTypeIsRemote(String? value) {
  return gigTypeFromKey(value) == gigv1.GigType.GIG_TYPE_REMOTE;
}
