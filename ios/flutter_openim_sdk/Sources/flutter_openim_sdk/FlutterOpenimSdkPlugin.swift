import Flutter

/// Entry point named by `pluginClass` in pubspec.yaml.
///
/// The Objective-C name is pinned so that the generated plugin registrant resolves the same class
/// under both CocoaPods and Swift Package Manager.
@objc(FlutterOpenimSdkPlugin)
public class FlutterOpenimSdkPlugin: NSObject, FlutterPlugin {
    public static func register(with registrar: FlutterPluginRegistrar) {
        SwiftFlutterOpenimSdkPlugin.register(with: registrar)
    }
}
