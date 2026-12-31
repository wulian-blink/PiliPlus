import 'package:PiliPlus/models/video/play/url.dart';
import 'package:PiliPlus/pages/video/controller.dart';
import 'package:PiliPlus/plugin/pl_player/controller.dart';
import 'package:PiliPlus/utils/bitrate_utils.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart' show VideoParams;

/// 打开「播放信息」面板。
Future<void>? showPlayerInfoSheet(
  BuildContext context, {
  required PlPlayerController controller,
  VideoDetailController? videoDetailCtr,
}) {
  final child = _PlayerInfoSheet(
    controller: controller,
    videoDetailCtr: videoDetailCtr,
  );
  return PageUtils.showVideoBottomSheet(
    context,
    maxWidth: 512,
    child: controller.darkVideoPage
        ? Theme(data: ThemeUtils.darkTheme, child: child)
        : child,
  );
}

class _PlayerInfoSheet extends StatelessWidget {
  const _PlayerInfoSheet({
    required this.controller,
    required this.videoDetailCtr,
  });

  final PlPlayerController controller;
  final VideoDetailController? videoDetailCtr;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final data = _InfoData.build(controller, videoDetailCtr);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Material(
        clipBehavior: Clip.hardEdge,
        color: colorScheme.surface,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 4, 0),
              child: Row(
                children: [
                  const Text(
                    '播放信息',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Utils.copyText(
                      _InfoData.build(
                        controller,
                        videoDetailCtr,
                      ).allText,
                    ),
                    child: const Text('复制全部'),
                  ),
                  IconButton(
                    tooltip: '关闭',
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: Get.back,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Text(
                    data.summary,
                    style: TextStyle(fontSize: 13, color: colorScheme.outline),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _Metric(
                          label: '视频实时码率',
                          child: Obx(
                            () => Text(
                              formatBitrate(controller.videoBitrate.value),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Metric(
                          label: '音频实时码率',
                          child: Obx(
                            () => Text(
                              formatBitrate(controller.audioBitrate.value),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const _SectionTitle('视频'),
                  ...data.video.map(
                    (row) => row.$1 == '实时码率'
                        ? Obx(
                            () => _InfoRow(
                              label: row.$1,
                              value: formatBitrate(
                                controller.videoBitrate.value,
                              ),
                            ),
                          )
                        : _InfoRow(label: row.$1, value: row.$2),
                  ),
                  const _SectionTitle('音频'),
                  ...data.audio.map(
                    (row) => row.$1 == '实时码率'
                        ? Obx(
                            () => _InfoRow(
                              label: row.$1,
                              value: formatBitrate(
                                controller.audioBitrate.value,
                              ),
                            ),
                          )
                        : _InfoRow(label: row.$1, value: row.$2),
                  ),
                  const _SectionTitle('更多'),
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: EdgeInsets.zero,
                    shape: const Border(),
                    collapsedShape: const Border(),
                    title: const Text('更多信息', style: TextStyle(fontSize: 14)),
                    children: data.more
                        .map((row) => _InfoRow(label: row.$1, value: row.$2))
                        .toList(),
                  ),
                  const _SectionTitle('原始信息'),
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: EdgeInsets.zero,
                    shape: const Border(),
                    collapsedShape: const Border(),
                    title: const Text('mpv 原始信息', style: TextStyle(fontSize: 14)),
                    children: data.raw
                        .map((row) => _InfoRow(label: row.$1, value: row.$2))
                        .toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: colorScheme.outline),
          ),
          const SizedBox(height: 4),
          DefaultTextStyle(
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            child: child,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: value == '--' ? null : () => Utils.copyText('$label: $value'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 88,
              child: Text(
                label,
                style: TextStyle(fontSize: 13, color: colorScheme.outline),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: const TextStyle(
                  fontSize: 13,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 面板所需的静态信息与码率快照。
class _InfoData {
  _InfoData({
    required this.summary,
    required this.video,
    required this.audio,
    required this.more,
    required this.raw,
  });

  final String summary;
  final List<(String, String)> video;
  final List<(String, String)> audio;
  final List<(String, String)> more;
  final List<(String, String)> raw;

  String get allText {
    final buffer = StringBuffer()
      ..writeln('播放信息')
      ..writeln(summary);
    void section(String title, List<(String, String)> rows) {
      if (rows.isEmpty) return;
      buffer
        ..writeln()
        ..writeln('[$title]');
      for (final (label, value) in rows) {
        buffer.writeln('$label: $value');
      }
    }

    section('视频', video);
    section('音频', audio);
    section('更多', more);
    section('原始信息', raw);
    return buffer.toString();
  }

  static _InfoData build(
    PlPlayerController controller,
    VideoDetailController? vdc,
  ) {
    final player = controller.videoPlayerController;
    final state = player?.state;
    final vp = state?.videoParams;
    final ap = state?.audioParams;

    VideoItem? firstVideo;
    PlayUrlModel? playData;
    if (vdc != null && !vdc.isFileSource) {
      try {
        firstVideo = vdc.firstVideo;
      } catch (_) {}
      try {
        playData = vdc.data;
      } catch (_) {}
    }
    final videoQaDesc = vdc?.currentVideoQa.value?.desc;
    final audioQa = vdc?.currentAudioQa;
    AudioItem? audioItem;
    final audioList = playData?.dash?.audio;
    if (audioList != null && audioQa != null) {
      for (final item in audioList) {
        if (item.id == audioQa.code) {
          audioItem = item;
          break;
        }
      }
    }

    final stateWidth = state?.width ?? 0;
    final stateHeight = state?.height ?? 0;
    final width = stateWidth > 0 ? stateWidth : (firstVideo?.width ?? 0);
    final height = stateHeight > 0 ? stateHeight : (firstVideo?.height ?? 0);
    final fps = state?.track.video.fps ?? _parseFps(firstVideo?.frameRate);
    final videoCodecs = firstVideo?.codecs ?? state?.track.video.codec;
    final videoCodec = _codecName(videoCodecs);
    final hdr = _hdrLabel(vp);
    final bitDepth = _bitDepth(vp, videoCodecs);
    final hwdec = player?.getProperty('hwdec-current') ?? '';
    final decode = hwdec.isEmpty || hwdec == 'no' ? '软解' : '硬解（$hwdec）';

    final summaryParts = <String>[
      videoQaDesc ?? (width > 0 && height > 0 ? '${height}P' : '未知画质'),
      if (fps != null) '${_fpsLabel(fps)}帧',
      if (videoCodec != '--') videoCodec,
      hdr,
    ];
    final summary = summaryParts.join(' · ');

    final videoRows = <(String, String)>[
      ('分辨率', width > 0 && height > 0 ? '${width}x$height' : '--'),
      ('帧率', fps != null ? '${_fpsLabel(fps)} fps' : '--'),
      (
        '编码',
        videoCodecs?.isNotEmpty == true
            ? '$videoCodec（$videoCodecs）'
            : videoCodec,
      ),
      ('实时码率', formatBitrate(controller.videoBitrate.value)),
      (
        '档位码率',
        firstVideo?.bandWidth != null
            ? formatBitrate(firstVideo!.bandWidth!)
            : '--',
      ),
      ('解码方式', decode),
    ];

    final audioCodecs = audioItem?.codecs ?? state?.track.audio.codec;
    final channelText = ap?.channelCount != null
        ? '${ap!.channelCount}${ap.channels?.isNotEmpty == true ? '（${ap.channels}）' : ''}'
        : (ap?.channels?.isNotEmpty == true ? ap!.channels! : '--');
    final audioRows = <(String, String)>[
      ('音质', audioQa?.desc ?? '--'),
      (
        '编码',
        audioCodecs?.isNotEmpty == true
            ? '${_codecName(audioCodecs)}（$audioCodecs）'
            : '--',
      ),
      ('实时码率', formatBitrate(controller.audioBitrate.value)),
      (
        '档位码率',
        audioItem?.bandWidth != null
            ? formatBitrate(audioItem!.bandWidth!)
            : '--',
      ),
      ('采样率', ap?.sampleRate != null ? '${ap!.sampleRate} Hz' : '--'),
      ('声道', channelText),
    ];

    String cdn = '--';
    try {
      final url = vdc?.videoUrl ?? firstVideo?.baseUrl;
      if (url != null && url.isNotEmpty) {
        cdn = Uri.tryParse(url)?.host ?? '--';
      }
    } catch (_) {}

    final colorText = [vp?.colormatrix, vp?.primaries, vp?.gamma]
        .where((e) => e != null && e.isNotEmpty)
        .join(' / ');
    final peak = vp?.sigPeak;
    final moreRows = <(String, String)>[
      ('色深', bitDepth ?? '--'),
      ('像素格式', vp?.pixelformat ?? vp?.hwPixelformat ?? '--'),
      (
        '色域 / HDR',
        colorText.isEmpty
            ? hdr
            : '$hdr（$colorText${peak != null ? '，峰值 $peak' : ''}）',
      ),
      ('缓冲', '${controller.buffered.value} s'),
      ('倍速', state != null ? '${state.rate.toStringAsFixed(2)}x' : '--'),
      ('音量', state != null ? '${state.volume.toStringAsFixed(0)}%' : '--'),
      ('CDN 节点', cdn),
      ('视频流 ID', firstVideo?.id.toString() ?? '--'),
      ('音频流 ID', audioQa?.code.toString() ?? '--'),
    ];

    final rawRows = <(String, String)>[
      ('Resolution', state != null ? '${state.width}x${state.height}' : '--'),
      ('VideoParams', state?.videoParams.toString() ?? '--'),
      ('AudioParams', state?.audioParams.toString() ?? '--'),
      ('Media', state?.playlist.toString() ?? '--'),
      ('AudioTrack', state?.track.audio.toString() ?? '--'),
      ('VideoTrack', state?.track.video.toString() ?? '--'),
      ('rate', state?.rate.toString() ?? '--'),
      ('Volume', player?.getProperty('volume') ?? '--'),
      ('hwdec', hwdec.isEmpty ? '--' : hwdec),
    ];

    return _InfoData(
      summary: summary,
      video: videoRows,
      audio: audioRows,
      more: moreRows,
      raw: rawRows,
    );
  }
}

String _codecName(String? codecs) {
  final codec = codecs?.toLowerCase() ?? '';
  if (codec.isEmpty) return '--';
  if (codec.startsWith('hev1') || codec.startsWith('hvc1')) return 'HEVC';
  if (codec.startsWith('avc1') || codec.startsWith('avc3')) return 'H.264';
  if (codec.startsWith('av01')) return 'AV1';
  if (codec.startsWith('vp09')) return 'VP9';
  if (codec.startsWith('mp4a')) return 'AAC';
  if (codec.startsWith('flac')) return 'FLAC';
  if (codec.startsWith('ec-3')) return 'E-AC-3';
  if (codec.startsWith('ac-3')) return 'AC-3';
  return codecs!;
}

double? _parseFps(String? frameRate) {
  if (frameRate == null || frameRate.isEmpty) return null;
  final parts = frameRate.split('/');
  if (parts.length == 2) {
    final numerator = double.tryParse(parts[0]);
    final denominator = double.tryParse(parts[1]);
    if (numerator != null && denominator != null && denominator != 0) {
      return numerator / denominator;
    }
    return null;
  }
  return double.tryParse(frameRate);
}

String _fpsLabel(double fps) {
  if ((fps - fps.roundToDouble()).abs() < 0.01) {
    return fps.round().toString();
  }
  return fps.toStringAsFixed(2);
}

String _hdrLabel(VideoParams? vp) {
  final text = ('${vp?.primaries ?? ''} ${vp?.colormatrix ?? ''} '
          '${vp?.gamma ?? ''} ${vp?.light ?? ''}')
      .toLowerCase();
  final peak = vp?.sigPeak;
  if (text.contains('hdr') ||
      text.contains('smpte2084') ||
      text.contains('arib-std-b67') ||
      text.contains('bt2020') ||
      (peak != null && peak > 1.0)) {
    if (text.contains('arib-std-b67') || text.contains('hlg')) return 'HLG';
    if (text.contains('smpte2084') || text.contains('pq')) return 'HDR10';
    return 'HDR';
  }
  return 'SDR';
}

String? _bitDepth(VideoParams? vp, String? codecs) {
  final pixelFormat = (vp?.hwPixelformat ?? vp?.pixelformat ?? '')
      .toString()
      .toLowerCase();
  if (pixelFormat.isNotEmpty && pixelFormat != 'mediacodec') {
    if (pixelFormat.contains('10') ||
        pixelFormat.contains('p010') ||
        pixelFormat.contains('p016')) {
      return '10-bit';
    }
    if (pixelFormat.contains('yuv') ||
        pixelFormat.contains('nv12') ||
        pixelFormat.contains('rgb')) {
      return '8-bit';
    }
  }
  final codec = codecs?.toLowerCase() ?? '';
  if (codec.startsWith('av01')) {
    final match = RegExp(r'^av01\.\d+\.\d+[MH]\.(\d+)').firstMatch(codec);
    if (match != null) {
      return match.group(1) == '10' ? '10-bit' : '8-bit';
    }
  }
  if (codec.startsWith('hev1') || codec.startsWith('hvc1')) {
    final match = RegExp(r'^h(?:ev1|vc1)\.(\d)').firstMatch(codec);
    if (match != null) {
      return match.group(1) == '2' ? '10-bit' : '8-bit';
    }
  }
  if (codec.startsWith('avc1') || codec.startsWith('avc3')) {
    return '8-bit';
  }
  return null;
}
