import UIKit
import Flutter
import GoogleMaps

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Google Maps API key — replace with your actual key
    GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_IOS_API_KEY")

    GeneratedPluginRegistrant.register(with: self)

    // Enable transparent status bar
    if #available(iOS 13.0, *) {
      let appearance = UINavigationBarAppearance()
      appearance.configureWithTransparentBackground()
      UINavigationBar.appearance().standardAppearance = appearance
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // FCM push notification support
  override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
  }
}
