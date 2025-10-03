import Flutter
import UIKit
import FirebaseCore
import FirebaseMessaging
import flutter_local_notifications
import GoogleMaps
var globalVariable: String? = nil
@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
   FirebaseApp.configure()
     GMSServices.provideAPIKey("AIzaSyD2ox6XpAJdfAHZoLC1QaU7q7jvYR0NzjU")
     FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { (registry) in
                 GeneratedPluginRegistrant.register(with: registry)
             }
     if #available(iOS 10.0, *) {
           UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
         }
       GeneratedPluginRegistrant.register(with: self)
         let controller = window?.rootViewController as! FlutterViewController
             let methodChannel = FlutterMethodChannel(name: "samples.flutter.dev/battery", binaryMessenger: controller.binaryMessenger)

             methodChannel.setMethodCallHandler { (call: FlutterMethodCall, result: @escaping FlutterResult) in
                 // Handle method calls from Flutter
                 if call.method == "intentCall" {
                     result(globalVariable)
                     globalVariable=nil
                 } else {
                     result(FlutterMethodNotImplemented)
                 }
             }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
  override func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
      completionHandler([.alert, .badge, .sound])
    }
      override func application(_ application: UIApplication,
              continue userActivity: NSUserActivity,
              restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
          if let name = userActivity.userInfo?["message"] as? String {
              globalVariable=name

          }

              let controller = window?.rootViewController as! FlutterViewController
                  let methodChannel = FlutterMethodChannel(name: "samples.flutter.dev/battery", binaryMessenger: controller.binaryMessenger)

                  methodChannel.setMethodCallHandler { (call: FlutterMethodCall, result: @escaping FlutterResult) in
                      // Handle method calls from Flutter
                      if call.method == "intentCall" {
                          result(globalVariable)
                          globalVariable=nil
                      } else {
                          result(FlutterMethodNotImplemented)
                      }
                  }
                  // Handle the Siri shortcut for opening the app here.
                  // You can trigger navigation or specific actions within the Flutter app


              return true
          }
}
