import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:gallery_saver_plus/files.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';

class GallerySaver {
  static const String channelName = 'gallery_saver';
  static const String methodSaveImage = 'saveImage';
  static const String methodSaveVideo = 'saveVideo';

  static const String pleaseProvidePath = 'Please provide valid file path.';
  static const String fileIsNotVideo = 'File on path is not a video.';
  static const String fileIsNotImage = 'File on path is not an image.';
  static const MethodChannel _channel = const MethodChannel(channelName);

  ///saves video from provided temp path and optional album name in gallery
  static Future<bool?> saveVideo(
    String path, {
    String? albumName,
    bool toDcim = false,
    Map<String, String>? headers,
  }) async {
    File? tempFile;
    if (path.isEmpty) {
      throw ArgumentError(pleaseProvidePath);
    }
    if (!isVideo(path)) {
      // Remote URLs may not carry an extension (e.g. CDN urls ending in
      // "@jpeg") - fall back to checking the Content-Type header.
      String? extension = isLocalFilePath(path)
          ? null
          : extensionFromContentType(
              await _fetchContentType(path, headers: headers));
      if (extension == null || !videoFormats.contains(extension)) {
        throw ArgumentError(fileIsNotVideo);
      }
    }
    if (!isLocalFilePath(path)) {
      tempFile = await _downloadFile(path, headers: headers);
      path = tempFile.path;
    }
    bool? result = await _channel.invokeMethod(
      methodSaveVideo,
      <String, dynamic>{'path': path, 'albumName': albumName, 'toDcim': toDcim},
    );
    if (tempFile != null) {
      tempFile.delete();
    }
    return result;
  }

  ///saves image from provided temp path and optional album name in gallery
  static Future<bool?> saveImage(
    String path, {
    String? albumName,
    bool toDcim = false,
    Map<String, String>? headers,
  }) async {
    File? tempFile;
    if (path.isEmpty) {
      throw ArgumentError(pleaseProvidePath);
    }
    if (!isImage(path)) {
      // Remote URLs may not carry an extension (e.g. CDN urls ending in
      // "@jpeg") - fall back to checking the Content-Type header.
      String? extension = isLocalFilePath(path)
          ? null
          : extensionFromContentType(
              await _fetchContentType(path, headers: headers));
      if (extension == null || !imageFormats.contains(extension)) {
        throw ArgumentError(fileIsNotImage);
      }
    }
    if (!isLocalFilePath(path)) {
      tempFile = await _downloadFile(path, headers: headers);
      path = tempFile.path;
    }

    bool? result = await _channel.invokeMethod(
      methodSaveImage,
      <String, dynamic>{'path': path, 'albumName': albumName, 'toDcim': toDcim},
    );
    if (tempFile != null) {
      tempFile.delete();
    }

    return result;
  }

  static Future<File> _downloadFile(String url,
      {Map<String, String>? headers}) async {
    print(url);
    print(headers);
    http.Client _client = new http.Client();
    var req = await _client.get(Uri.parse(url), headers: headers);
    if (req.statusCode >= 400) {
      throw HttpException(req.statusCode.toString());
    }
    var bytes = req.bodyBytes;
    String dir = (await getTemporaryDirectory()).path;

    // Remove query parameters to get a clean file name
    String cleanUrl = url.split('?').first;
    String fileName = basename(cleanUrl);

    // If the file name has no recognized extension, derive one from the
    // response Content-Type header.
    if (!isImage(fileName) && !isVideo(fileName)) {
      String? extension =
          extensionFromContentType(req.headers['content-type']);
      if (extension != null) {
        fileName = '$fileName$extension';
      }
    }
    File file = new File('$dir/$fileName');

    await file.writeAsBytes(bytes);
    print('File size:${await file.length()}');
    print(file.path);
    return file;
  }

  static Future<String?> _fetchContentType(String url,
      {Map<String, String>? headers}) async {
    http.Client _client = new http.Client();
    try {
      var req = await _client.head(Uri.parse(url), headers: headers);
      if (req.statusCode == 405 || req.statusCode == 501) {
        var getReq = await _client.get(Uri.parse(url), headers: headers);
        if (getReq.statusCode >= 400) {
          throw HttpException(getReq.statusCode.toString());
        }
        return getReq.headers['content-type'];
      }
      if (req.statusCode >= 400) {
        throw HttpException(req.statusCode.toString());
      }
      return req.headers['content-type'];
    } finally {
      _client.close();
    }
  }
}
