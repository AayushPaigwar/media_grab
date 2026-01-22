import 'package:equatable/equatable.dart';

enum MediaType { video, image }

class MediaInfo extends Equatable {
  final String id;
  final String title;
  final String thumbnailUrl;
  final MediaType type;
  final String platform;
  final String duration;
  final Map<String, String> availableQualities; // Map of '720p' -> 'url'

  const MediaInfo({
    required this.id,
    required this.title,
    required this.thumbnailUrl,
    required this.type,
    required this.platform,
    required this.duration,
    required this.availableQualities,
  });

  @override
  List<Object> get props => [id, title, thumbnailUrl, type, platform, duration, availableQualities];
}