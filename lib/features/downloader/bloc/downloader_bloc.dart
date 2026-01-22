import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'downloader_event.dart';
import 'downloader_state.dart';
import '../services/media_fetch_service.dart';
import '../services/download_service.dart';
import '../../../../core/utils/file_utils.dart';
import '../../../../core/utils/permissions.dart';
import '../../../../core/utils/logger.dart';

class DownloaderBloc extends Bloc<DownloaderEvent, DownloaderState> {
  final MediaFetchService mediaFetchService;
  final DownloadService downloadService;

  DownloaderBloc({
    required this.mediaFetchService,
    required this.downloadService,
  }) : super(DownloaderInitial()) {
    on<FetchMediaEvent>(_onFetchMedia);
    on<StartDownloadEvent>(_onStartDownload);
    on<LoadDownloadsEvent>(_onLoadDownloads);
  }

  Future<void> _onFetchMedia(
    FetchMediaEvent event,
    Emitter<DownloaderState> emit,
  ) async {
    DevLogger.log("Bloc: Processing FetchMediaEvent for ${event.url}");
    emit(DownloaderLoading());
    try {
      final mediaInfo = await mediaFetchService.fetchMediaInfo(event.url);
      DevLogger.log("Bloc: Media fetched successfully");
      emit(MediaLoaded(mediaInfo));
    } catch (e) {
      DevLogger.log("Bloc: Fetch failed", error: e);
      emit(DownloaderError(e.toString()));
    }
  }

  Future<void> _onStartDownload(
    StartDownloadEvent event,
    Emitter<DownloaderState> emit,
  ) async {
    DevLogger.log("Bloc: Starting download for ${event.mediaInfo.title}");
    
    final hasPermission = await PermissionHelper.requestStoragePermission();
    if (!hasPermission) {
      DevLogger.log("Bloc: Permission denied");
      emit(const DownloaderError("Storage permission denied"));
      return;
    }

                try {

                  final timestamp = DateTime.now().millisecondsSinceEpoch;

                  final fileName = "${event.mediaInfo.title.replaceAll(RegExp(r'[^\w\s]+'), '').replaceAll(' ', '_')}_$timestamp.mp4";

            

                  await downloadService.startDownload(

                    url: event.selectedUrl, 

                    fileName: fileName,

                  );

                  DevLogger.log("Bloc: Download enqueued");

                  emit(const DownloadSuccess("Download started! Check notifications."));
      emit(MediaLoaded(event.mediaInfo));
    } catch (e) {
      DevLogger.log("Bloc: Download start failed", error: e);
      emit(DownloaderError("Failed to start download: $e"));
    }
  }

  Future<void> _onLoadDownloads(
    LoadDownloadsEvent event,
    Emitter<DownloaderState> emit,
  ) async {
    DevLogger.log("Bloc: Loading downloads list");
    emit(DownloaderLoading());
    try {
      final path = await FileUtils.getDownloadPath();
      final directory = Directory(path);
      if (await directory.exists()) {
        final List<FileSystemEntity> files = directory.listSync()
          .where((e) => e.path.endsWith('.mp4') || e.path.endsWith('.jpg'))
          .toList();
        
        files.sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
        DevLogger.log("Bloc: Loaded ${files.length} files");
        emit(DownloadsListLoaded(files));
      } else {
        DevLogger.log("Bloc: Downloads directory empty or not found");
        emit(const DownloadsListLoaded([]));
      }
    } catch (e) {
      DevLogger.log("Bloc: Failed to load downloads", error: e);
      emit(DownloaderError("Failed to load downloads: $e"));
    }
  }
}
