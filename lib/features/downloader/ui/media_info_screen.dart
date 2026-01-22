import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';
import '../models/media_info.dart';
import '../bloc/downloader_bloc.dart';
import '../bloc/downloader_event.dart';
import '../bloc/downloader_state.dart';
import '../widgets/download_button.dart';

class MediaInfoScreen extends StatefulWidget {
  final MediaInfo mediaInfo;

  const MediaInfoScreen({super.key, required this.mediaInfo});

  @override
  State<MediaInfoScreen> createState() => _MediaInfoScreenState();
}

class _MediaInfoScreenState extends State<MediaInfoScreen> {
  String? _selectedQuality;
  late VideoPlayerController _videoController;
  bool _isPlaying = false;
  bool _isPlayerInitialized = false;

  @override
  void initState() {
    super.initState();
    // Default to the first available quality
    if (widget.mediaInfo.availableQualities.isNotEmpty) {
      _selectedQuality = widget.mediaInfo.availableQualities.keys.first;
      _initializePlayer(widget.mediaInfo.availableQualities[_selectedQuality]!);
    }
  }

  void _initializePlayer(String url) {
    _videoController = VideoPlayerController.networkUrl(Uri.parse(url))
      ..initialize().then((_) {
        setState(() {
          _isPlayerInitialized = true;
        });
      });
  }

  @override
  void dispose() {
    _videoController.dispose();
    super.dispose();
  }

  void _onQualityChanged(String? newValue) {
    if (newValue != null) {
      setState(() {
        _selectedQuality = newValue;
        _isPlayerInitialized = false;
        _isPlaying = false;
        _videoController.dispose();
        _initializePlayer(widget.mediaInfo.availableQualities[newValue]!);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Media Preview')),
      body: BlocListener<DownloaderBloc, DownloaderState>(
        listener: (context, state) {
          if (state is DownloadSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          } else if (state is DownloaderError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Preview Area
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Container(
                  color: Colors.black,
                  child: _isPlayerInitialized
                      ? Stack(
                          alignment: Alignment.center,
                          children: [
                            VideoPlayer(_videoController),
                            IconButton(
                              icon: Icon(
                                _isPlaying ? Icons.pause : Icons.play_arrow,
                                size: 50,
                                color: Colors.white,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isPlaying = !_isPlaying;
                                  _isPlaying
                                      ? _videoController.play()
                                      : _videoController.pause();
                                });
                              },
                            ),
                          ],
                        )
                      : const Center(child: CircularProgressIndicator()),
                ),
              ),
              const SizedBox(height: 16),
              
              Text(
                widget.mediaInfo.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text("Duration: ${widget.mediaInfo.duration}"),
              const SizedBox(height: 24),
              
              // Quality Selector
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Select Quality',
                  border: OutlineInputBorder(),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedQuality,
                    isDense: true,
                    items: widget.mediaInfo.availableQualities.keys
                        .map((quality) => DropdownMenuItem(
                              value: quality,
                              child: Text(quality),
                            ))
                        .toList(),
                    onChanged: _onQualityChanged,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Download Action
              DownloadButton(
                icon: Icons.download,
                label: 'Download Video',
                onPressed: () {
                  if (_selectedQuality != null) {
                    context.read<DownloaderBloc>().add(
                      StartDownloadEvent(
                        widget.mediaInfo,
                        widget.mediaInfo.availableQualities[_selectedQuality]!,
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}