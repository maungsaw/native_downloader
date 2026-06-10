import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:native_downloader/native_downloader.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isInitialized = false;
  bool _isProcessing = false;
  String _statusMessage = 'Initializing native downloader...';

  @override
  void initState() {
    super.initState();
    _initDownloaderPackage();
  }

  /// Registers your custom package channel dynamically on startup
  Future<void> _initDownloaderPackage() async {
    try {
      // 1. Initialize the package with your custom domain-tied channel name
      await NativeDownloader.initialize(
        channelName: 'com.sawhtunaung/file_downloader_channel',
      );

      if (!mounted) return;
      setState(() {
        _isInitialized = true;
        _statusMessage = 'Ready to test downloads!';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _statusMessage = 'Initialization failed: $e';
      });
    }
  }

  /// Simulates generating/downloading a file to temporary space and exporting it
  Future<void> _testExportFile(String fileName, String fileContent) async {
    if (!_isInitialized) return;

    setState(() {
      _isProcessing = true;
      _statusMessage = 'Creating temporary file data...';
    });

    try {
      // 2. Write dummy sample bytes to the application's isolated temporary sandboxed directory
      final Directory tempDir = await getTemporaryDirectory();
      final File tempFile = File('${tempDir.path}/$fileName');
      await tempFile.writeAsString(fileContent);

      setState(() => _statusMessage = 'Exporting via native MediaStore API...');

      // 3. Invoke your package to pipe it cleanly to the public Download directory
      final bool success = await NativeDownloader.saveToPublicDownloads(
        tempFilePath: tempFile.path,
        fileName: fileName,
      );

      setState(() {
        _statusMessage = success
            ? 'Success! "$fileName" saved to public Downloads folder.'
            : 'Native export failed.';
      });
    } catch (e) {
      setState(() => _statusMessage = 'An error occurred: $e');
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Native Downloader Test Build'),
          backgroundColor: Colors.blueAccent,
        ),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Status Box Display Panel
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _statusMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                if (_isProcessing)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  // Test Button 1: PDF Export Run
                  ElevatedButton.icon(
                    onPressed: _isInitialized
                        ? () => _testExportFile(
                            'Sample_Document.pdf',
                            '%PDF-1.4 Fake PDF Content',
                          )
                        : null,
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('Test Save PDF File'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Test Button 2: Generic ZIP Archive Run
                  ElevatedButton.icon(
                    onPressed: _isInitialized
                        ? () => _testExportFile(
                            'Backup_Archive.zip',
                            'PK...Fake Zip Compressed Content Stream',
                          )
                        : null,
                    icon: const Icon(Icons.folder_zip),
                    label: const Text('Test Save ZIP File'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: Colors.orangeAccent,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
