import 'dart:io';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

class NativeDownloader {
  static const MethodChannel _bootstrapChannel = MethodChannel(
    'plugins.yourdomain.com/native_downloader_bootstrap',
  );
  static MethodChannel? _customChannel;

  static Future<void> initialize({required String channelName}) async {
    _customChannel = MethodChannel(channelName);

    try {
      await _bootstrapChannel.invokeMethod('registerCustomChannel', {
        'name': channelName,
      });
    } on PlatformException catch (e) {
      print("NativeDownloader Bootstrap Exception: ${e.message}");
    }
  }

  static Future<bool> saveToPublicDownloads({
    required String tempFilePath,
    required String fileName,
  }) async {
    if (!Platform.isAndroid) return false;

    if (_customChannel == null) {
      debugPrint(
        "NativeDownloader Error: Package not initialized. Call NativeDownloader.initialize() first.",
      );
      return false;
    }

    try {
      final bool? success = await _customChannel!.invokeMethod<bool>(
        'saveToDownloads',
        {'tempFilePath': tempFilePath, 'fileName': fileName},
      );
      return success ?? false;
    } on PlatformException catch (e) {
      debugPrint("NativeDownloader Invocation Exception: ${e.message}");
      return false;
    }
  }
}
