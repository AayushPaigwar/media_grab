import 'package:flutter_downloader/flutter_downloader.dart';
import '../../../../core/utils/file_utils.dart';

class DownloadService {
  Future<String?> startDownload({
    required String url,
    required String fileName,
    Map<String, String>? headers,
  }) async {
    final saveDir = await FileUtils.getDownloadPath();
    
    final taskId = await FlutterDownloader.enqueue(
      url: url,
      headers: headers ?? {},
      savedDir: saveDir,
      fileName: fileName,
      showNotification: true,
      openFileFromNotification: true,
      saveInPublicStorage: true,
    );
    
    return taskId;
  }
}
