native_downloader
A high-performance, lightweight Flutter plugin for Android that exports files directly to the public System Downloads folder using the modern Android MediaStore API.

This package is designed to be fully compliant with Flutter 3.44+ and AGP 9.0+, completely bypassing legacy Kotlin Gradle Plugin (KGP) build warnings. It dynamically resolves file types (PDF, ZIP, APK, images, etc.) using native MIME-type mapping.

Features
Zero Storage Permissions Required: On Android 10 (API 29) and above, it seamlessly writes files to the shared public Download/ directory without requiring the user to grant runtime storage access.

Dynamic Channel Registration: Hides complex platform channel setups by initializing with a customized, domain-specific name.

Generic File Support: Automatically maps appropriate web standard MIME categories (e.g., handles .pdf, .zip, .apk, .png out of the box).

Installation
Add native_downloader to your project's pubspec.yaml file:

YAML
dependencies:
  flutter:
    sdk: flutter
  
  # For local/monorepo packages:
  native_downloader:
    path: ../native_downloader
Android Native Configuration
While saving files via the MediaStore requires zero permissions, opening downloaded files externally (using utilities like open_filex) requires setting up a secure content boundary called an Android FileProvider.

1. Update AndroidManifest.xml
Open your application's android/app/src/main/AndroidManifest.xml and insert the <provider> tag inside the <application> element block:

XML
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application ...>
        
        <provider
            android:name="androidx.core.content.FileProvider"
            android:authorities="${applicationId}.fileprovider"
            android:exported="false"
            android:grantUriPermissions="true">
            <meta-data
                android:name="android.support.FILE_PROVIDER_PATHS"
                android:resource="@xml/file_paths" />
        </provider>

    </application>

    <queries>
        <intent>
            <action android:name="android.intent.action.VIEW" />
            <category android:name="android.intent.category.DEFAULT" />
            <data android:mimeType="application/pdf" />
        </intent>
        <intent>
            <action android:name="android.intent.action.VIEW" />
            <category android:name="android.intent.category.DEFAULT" />
            <data android:mimeType="application/zip" />
        </intent>
    </queries>
</manifest>
2. Create file_paths.xml
Create a new file configuration mapping resource to grant secure media access paths.

Navigate to android/app/src/main/res/

Create a folder named xml if it does not exist.

Inside xml/, create a file named file_paths.xml and paste this configuration:

XML
<?xml version="1.0" encoding="utf-8"?>
<paths xmlns:android="http://schemas.android.com/apk/res/android">
    <cache-path name="app_cache" path="." />
    <external-path name="external_files" path="." />
</paths>

for IOS
<key>UISupportsDocumentBrowser</key>
<true/>
<key>LSSupportsOpeningDocumentsInPlace</key>
<true/>
Usage Guide
1. Initialize the Package
Initialize the package exactly once during app startup inside your main() function to bind your custom platform channel naming architecture:

Dart
import 'package:flutter/material.dart';
import 'package:native_downloader/native_downloader.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize with your unique domain identifier channel naming scheme
  await NativeDownloader.initialize(
    channelName: 'com.sawhtunaung/file_downloader_channel',
  );

  runApp(const MyApp());
}
2. Download and Save a File
Here is a production-grade pattern showing how to use Dio to download a file into isolated application cache space, copy it over to the public directory using this package, and open it safely using open_filex:

Dart
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'package:native_downloader/native_downloader.dart';

Future<void> downloadAndExportDocument(String fileUrl, String targetFileName) async {
  try {
    // 1. Download target stream to private sandboxed app cache
    final Directory tempDir = await getTemporaryDirectory();
    final String temporaryPath = "${tempDir.path}/$targetFileName";

    final Dio dio = Dio();
    await dio.download(fileUrl, temporaryPath);

    // 2. Export the cached file directly to the public Downloads folder
    final bool success = await NativeDownloader.saveToPublicDownloads(
      tempFilePath: temporaryPath,
      fileName: targetFileName,
    );

    if (success) {
      // 3. Resolve public Android path mapping targeting standard system directories
      final String publicPath = "/storage/emulated/0/Download/$targetFileName";

      // Allow the MediaStore operating system indexing pipeline to settle down
      await Future.delayed(const Duration(milliseconds: 300));

      // 4. Open the file seamlessly using the default native app context viewer
      await OpenFilex.open(publicPath);
    } else {
      print("Failed to save the target file down to public storage elements.");
    }
  } catch (e) {
    print("Download operation runtime error occurred: $e");
  }
}