import 'package:flutter/material.dart';
import '../models/media_info.dart';

class MediaCard extends StatelessWidget {
  final MediaInfo mediaInfo;
  final VoidCallback onTap;

  const MediaCard({
    super.key,
    required this.mediaInfo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                mediaInfo.thumbnailUrl,
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, stack) => Container(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: const Center(child: Icon(Icons.broken_image)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mediaInfo.title,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        mediaInfo.platform == 'YouTube' ? Icons.play_circle_fill : Icons.camera_alt,
                        size: 16,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        mediaInfo.platform,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      const Spacer(),
                      const Icon(Icons.timer, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        mediaInfo.duration,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ],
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
