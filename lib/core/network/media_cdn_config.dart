const Set<String> kAllowedMediaCdnHosts = {
  'media.vihi.neosenth.com',
  'media.dev.vihi.neosenth.com',
};

bool isAllowedMediaCdnHost(String host) {
  final normalizedHost = host.trim().toLowerCase();
  if (normalizedHost.isEmpty) return false;
  return kAllowedMediaCdnHosts.contains(normalizedHost);
}
