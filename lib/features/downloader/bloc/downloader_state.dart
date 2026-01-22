import 'dart:io';
import 'package:equatable/equatable.dart';
import '../models/media_info.dart';

abstract class DownloaderState extends Equatable {
  const DownloaderState();
  
  @override
  List<Object?> get props => [];
}


class DownloaderInitial extends DownloaderState {}

class DownloaderLoading extends DownloaderState {}

class MediaLoaded extends DownloaderState {
  final MediaInfo mediaInfo;

  const MediaLoaded(this.mediaInfo);

  @override
  List<Object?> get props => [mediaInfo];
}

class DownloadInProgress extends DownloaderState {
  final int progress; // 0 to 100

  const DownloadInProgress(this.progress);

  @override
  List<Object?> get props => [progress];
}

class DownloadSuccess extends DownloaderState {
  final String message;

  const DownloadSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class DownloadsListLoaded extends DownloaderState {
  final List<FileSystemEntity> files;

  const DownloadsListLoaded(this.files);

  @override
  List<Object?> get props => [files];
}

class DownloaderError extends DownloaderState {
  final String message;

  const DownloaderError(this.message);

  @override
  List<Object?> get props => [message];
}
