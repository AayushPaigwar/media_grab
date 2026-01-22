import 'package:equatable/equatable.dart';
import '../models/media_info.dart';

abstract class DownloaderEvent extends Equatable {
  const DownloaderEvent();

  @override
  List<Object> get props => [];
}

class FetchMediaEvent extends DownloaderEvent {
  final String url;

  const FetchMediaEvent(this.url);

  @override
  List<Object> get props => [url];
}

class StartDownloadEvent extends DownloaderEvent {
  final MediaInfo mediaInfo;
  final String selectedUrl; // The specific quality URL selected by user

  const StartDownloadEvent(this.mediaInfo, this.selectedUrl);

  @override
  List<Object> get props => [mediaInfo, selectedUrl];
}

class LoadDownloadsEvent extends DownloaderEvent {}