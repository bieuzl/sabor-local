import UIKit
import Flutter
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  @available(iOS 10.0, *)
  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    let threadId = notification.request.content.threadIdentifier
    let currentId = notification.request.identifier

    func presentNotification() {
      if #available(iOS 14.0, *) {
        completionHandler([.banner, .list, .sound, .badge])
      } else {
        completionHandler([.alert, .sound, .badge])
      }
    }

    if !threadId.isEmpty {
      center.getDeliveredNotifications { delivered in
        let previousIds = delivered
          .filter {
            $0.request.content.threadIdentifier == threadId &&
            $0.request.identifier != currentId
          }
          .map { $0.request.identifier }
        if !previousIds.isEmpty {
          center.removeDeliveredNotifications(withIdentifiers: previousIds)
        }
        DispatchQueue.main.async {
          presentNotification()
        }
      }
    } else {
      presentNotification()
    }
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}

@objc(SceneDelegate)
class SceneDelegate: FlutterSceneDelegate {
}
