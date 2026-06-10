import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'native_downloader_method_channel.dart';

abstract class NativeDownloaderPlatform extends PlatformInterface {
  /// Constructs a NativeDownloaderPlatform.
  NativeDownloaderPlatform() : super(token: _token);

  static final Object _token = Object();

  static NativeDownloaderPlatform _instance = MethodChannelNativeDownloader();

  /// The default instance of [NativeDownloaderPlatform] to use.
  ///
  /// Defaults to [MethodChannelNativeDownloader].
  static NativeDownloaderPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [NativeDownloaderPlatform] when
  /// they register themselves.
  static set instance(NativeDownloaderPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
