import Flutter
import UIKit

public class NativeDownloaderPlugin: NSObject, FlutterPlugin {
    private var bootstrapChannel: FlutterMethodChannel?
    private var customChannel: FlutterMethodChannel?
    private var registrar: FlutterPluginRegistrar?

    public static func register(with registrar: FlutterPluginRegistrar) {
        let instance = NativeDownloaderPlugin()
        instance.registrar = registrar
        
        // 1. Setup the permanent bootstrap channel matching the Dart side config string
        instance.bootstrapChannel = FlutterMethodChannel(
            name: "plugins.yourdomain.com/native_downloader_bootstrap",
            binaryMessenger: registrar.messenger()
        )
        registrar.addMethodCallDelegate(instance, channel: instance.bootstrapChannel!)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        if call.method == "registerCustomChannel" {
            guard let args = call.arguments as? [String: Any],
                  let customName = args["name"] as? String else {
                result(FlutterError(code: "INVALID_NAME", message: "Channel name string was null", details: nil))
                return
            }

            // 2. Dynamically instantiate the custom method channel requested by Flutter
            customChannel = FlutterMethodChannel(name: customName, binaryMessenger: registrar!.messenger())
            
            customChannel?.setMethodCallHandler { [weak self] (customCall, customResult) in
                if customCall.method == "saveToDownloads" {
                    guard let customArgs = customCall.arguments as? [String: Any],
                          let tempFilePath = customArgs["tempFilePath"] as? String else {
                        customResult(FlutterError(code: "BAD_ARGS", message: "Missing file paths", details: nil))
                        return
                    }
                    
                    // 3. Trigger the native iOS sharing/saving activity view sheet
                    self?.presentShareSheet(filePath: tempFilePath, result: customResult)
                } else {
                    customResult(FlutterMethodNotImplemented)
                }
            }
            result(true)
        } else {
            result(FlutterMethodNotImplemented)
        }
    }

    private func presentShareSheet(filePath: String, result: @escaping FlutterResult) {
        let fileURL = URL(fileURLWithPath: filePath)
        
        if !FileManager.default.fileExists(atPath: fileURL.path) {
            result(false)
            return
        }

        DispatchQueue.main.async {
            let activityViewController = UIActivityViewController(activityItems: [fileURL], applicationActivities: nil)
            
            // Required fallback configuration anchor properties for structural iPad compatibility
            if let popoverController = activityViewController.popoverPresentationController {
                popoverController.sourceView = UIApplication.shared.windows.first?.rootViewController?.view
                popoverController.sourceRect = CGRect(x: UIScreen.main.bounds.midX, y: UIScreen.main.bounds.midY, width: 0, height: 0)
                popoverController.permittedArrowDirections = []
            }

            // Fire result callback back to Dart when the user completes or closes the sheet
            activityViewController.completionWithItemsHandler = { (activityType, completed, returnedItems, error) in
                result(completed)
            }

            UIApplication.shared.windows.first?.rootViewController?.present(activityViewController, animated: true, completion: nil)
        }
    }
}