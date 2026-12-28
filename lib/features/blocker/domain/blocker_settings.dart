/// What the app blocker does during focus (#7).
class BlockerSettings {
  const BlockerSettings({this.blockApps = false, this.doNotDisturb = false, this.blockedPackages = const {}});

  static const off = BlockerSettings();

  final bool blockApps;
  final bool doNotDisturb;

  /// Package names of the apps to block.
  final Set<String> blockedPackages;

  BlockerSettings copyWith({bool? blockApps, bool? doNotDisturb, Set<String>? blockedPackages}) {
    return BlockerSettings(blockApps: blockApps ?? this.blockApps, doNotDisturb: doNotDisturb ?? this.doNotDisturb, blockedPackages: blockedPackages ?? this.blockedPackages);
  }
}
