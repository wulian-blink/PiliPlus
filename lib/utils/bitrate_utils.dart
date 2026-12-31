/// 码率格式化工具。
///
/// 顶部栏使用紧凑格式（如 `1.76M/187K`），信息面板使用带单位的完整格式。
String formatBitrateCompact(int bps) {
  if (bps <= 0) return '--';
  if (bps >= 1000000) return '${(bps / 1000000).toStringAsFixed(2)}M';
  if (bps >= 1000) return '${(bps / 1000).round()}K';
  return '${bps}B';
}

String formatBitrate(int bps) {
  if (bps <= 0) return '--';
  if (bps >= 1000000) return '${(bps / 1000000).toStringAsFixed(2)} Mbps';
  if (bps >= 1000) return '${(bps / 1000).toStringAsFixed(0)} kbps';
  return '$bps bps';
}
