import 'package:PiliPlus/models_new/ugreen/transcode.dart';

class UgreenSubtitleCue {
  final int startAt;
  final int endAt;
  final List<String> lines;

  const UgreenSubtitleCue({
    required this.startAt,
    required this.endAt,
    required this.lines,
  });

  static UgreenSubtitleCue? fromJson(Map<String, dynamic> json) {
    return UgreenSubtitleCue(
      startAt: json['StartAt'] as int,
      endAt: json['EndAt'] as int,
      lines: (json['Lines'] as List?)?.cast() ?? const [],
    );
  }
}

String buildUgreenSubtitleVtt(List<UgreenSubtitleCue> cues) {
  final buffer = StringBuffer('WEBVTT\n\n');
  for (final cue in cues) {
    final text = _cueText(cue.lines);
    if (text.isEmpty) {
      continue;
    }
    buffer
      ..write(_vttTime(cue.startAt))
      ..write(' --> ')
      ..write(_vttTime(cue.endAt))
      ..write('\n')
      ..write(text)
      ..write('\n\n');
  }
  return buffer.toString();
}

String _cueText(List<String> lines) {
  final result = <String>[];
  for (final line in lines) {
    final text = _sanitizeCueLine(line);
    for (final part in text.split('\n')) {
      final value = part.trim();
      if (value.isNotEmpty) {
        result.add(value);
      }
    }
  }
  return result.join('\n').trim();
}

String _sanitizeCueLine(String line) {
  return line
      .replaceAll(r'\N', '\n')
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&nbsp;', ' ');
}

String _vttTime(int nanoseconds) {
  final totalMilliseconds = nanoseconds ~/ 1000000;
  final hours = totalMilliseconds ~/ 3600000;
  final minutes = (totalMilliseconds % 3600000) ~/ 60000;
  final seconds = (totalMilliseconds % 60000) ~/ 1000;
  final milliseconds = totalMilliseconds % 1000;
  return '${hours.toString().padLeft(2, '0')}:'
      '${minutes.toString().padLeft(2, '0')}:'
      '${seconds.toString().padLeft(2, '0')}.'
      '${milliseconds.toString().padLeft(3, '0')}';
}

sealed class UgreenSubtitleChoice {
  const UgreenSubtitleChoice();
}

final class UgreenSubtitleOff extends UgreenSubtitleChoice {
  const UgreenSubtitleOff();

  @override
  bool operator ==(Object other) => other is UgreenSubtitleOff;

  @override
  int get hashCode => 0;
}

final class UgreenEmbeddedSubtitle extends UgreenSubtitleChoice {
  final UgreenSubtitleTrack track;

  const UgreenEmbeddedSubtitle(this.track);

  @override
  bool operator ==(Object other) =>
      other is UgreenEmbeddedSubtitle && other.track.id == track.id;

  @override
  int get hashCode => track.id.hashCode;
}

final class UgreenExternalSubtitle extends UgreenSubtitleChoice {
  final String path;

  const UgreenExternalSubtitle(this.path);

  String get name {
    final index = path.lastIndexOf(RegExp(r'[/\\]'));
    return index == -1 ? path : path.substring(index + 1);
  }

  @override
  bool operator ==(Object other) =>
      other is UgreenExternalSubtitle && other.path == path;

  @override
  int get hashCode => path.hashCode;
}
