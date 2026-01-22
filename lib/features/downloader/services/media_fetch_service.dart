import 'package:dio/dio.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

import '../../../../core/utils/logger.dart';
import '../../../../core/utils/validators.dart';
import '../models/media_info.dart';

class MediaFetchService {
  final YoutubeExplode _yt;

  MediaFetchService({Dio? dio})
      : _yt = YoutubeExplode();

  Future<MediaInfo> fetchMediaInfo(String url) async {
    DevLogger.log("Fetching media for URL: $url");

    if (Validators.isYouTubeUrl(url)) {
      DevLogger.log("Detected YouTube URL");
      return _fetchYouTubeMedia(url);
    } else {
      DevLogger.log("Unsupported URL format: $url", error: "Validation Failed");
      throw Exception("Unsupported URL. Please provide a valid YouTube URL.");
    }
  }

  Future<MediaInfo> _fetchYouTubeMedia(String url) async {
    try {
      DevLogger.log("Starting YouTube extraction...");
      final video = await _yt.videos.get(url);
      DevLogger.log("Video metadata fetched: ${video.title}");

      StreamManifest manifest;
      try {
        manifest = await _yt.videos.streamsClient.getManifest(video.id);
      } catch (e) {
        throw Exception("Failed to get stream manifest: $e");
      }
      DevLogger.log("Stream manifest fetched");

      // Get Muxed streams (Video + Audio)
      final muxedStreams = manifest.muxed.toList();

      final Map<String, String> qualities = {};
      if (muxedStreams.isNotEmpty) {
        muxedStreams.sort(
            (a, b) => b.videoQuality.index.compareTo(a.videoQuality.index));

        for (var stream in muxedStreams) {
          final qualityLabel = stream.videoQuality.name;
          if (!qualities.containsKey(qualityLabel)) {
            qualities[qualityLabel] = stream.url.toString();
          }
        }
        DevLogger.log("Found ${qualities.length} qualities: ${qualities.keys}");
      } else {
        DevLogger.log("No muxed streams found. Checking video-only...");
        final videoStreams = manifest.video.toList();
        if (videoStreams.isNotEmpty) {
          videoStreams.sort(
              (a, b) => b.videoQuality.index.compareTo(a.videoQuality.index));
          for (var stream in videoStreams) {
            final qualityLabel = "${stream.videoQuality.name} (No Audio)";
            if (!qualities.containsKey(qualityLabel)) {
              qualities[qualityLabel] = stream.url.toString();
            }
          }
        }

        if (qualities.isEmpty) {
          throw Exception("No downloadable streams found.");
        }
      }

      return MediaInfo(
        id: video.id.value,
        title: video.title,
        thumbnailUrl: video.thumbnails.highResUrl,
        type: MediaType.video,
        platform: 'YouTube',
        duration: video.duration?.toString().split('.').first ?? "00:00",
        availableQualities: qualities,
      );
    } catch (e) {
      DevLogger.log("YouTube Fetch Error", error: e);
      throw Exception("Failed to fetch YouTube video: $e");
    }
  }
}