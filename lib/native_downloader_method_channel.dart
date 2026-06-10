import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'native_downloader_platform_interface.dart';

/// An implementation of [NativeDownloaderPlatform] that uses method channels.
class MethodChannelNativeDownloader extends NativeDownloaderPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('native_downloader');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>(
      'getPlatformVersion',
    );
    return version;
  }
}
