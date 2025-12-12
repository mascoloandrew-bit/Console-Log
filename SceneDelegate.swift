//
//  SceneDelegate.swift
//  DEPCore
//
//  Created by Andrew Mascolo on 1/26/21.
//  Copyright © 2021 DEP. All rights reserved.
//

import Foundation

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    
    var keyWindow: UIWindow? {
        let scenes = UIApplication.shared.connectedScenes
        var foundWindow: UIWindow?
        for scene in scenes {
            guard let windowScene = scene as? UIWindowScene else { continue }
            guard let fw = windowScene.windows.first(where: {$0.isKind( of: UIWindow.self ) }) else { continue }
            foundWindow = fw
            AppDelegate.shared.window = foundWindow
            break
        }
        return foundWindow
    }
    
    static var tDelegate: SceneDelegate?
    static var sharedDelegate: SceneDelegate {
        guard let delegate = tDelegate else {
            tDelegate = SceneDelegate()
            return tDelegate!
        }
        return delegate
    }
    
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        // Use this method to optionally configure and attach the UIWindow `window` to the provided UIWindowScene `scene`.
        // If using a storyboard, the `window` property will automatically be initialized and attached to the scene.
        // This delegate does not imply the connecting scene or session are new (see `application:configurationForConnectingSceneSession` instead).
        guard let _ = (scene as? UIWindowScene) else { return }
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }
    
    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let urlContext = URLContexts.first else {
            return
        }
        
        let fileManager = FileManager.default
        
        // source url
        let sourceURL = urlContext.url
        // get destination url
        let fileName = sourceURL.lastPathComponent
        let destinationPath = PDFileImportManager.uniquePathForFIMFile(fileName: fileName)
        // move the file to ImportedDocuments
        do {
            try fileManager.copyItem(at: sourceURL, to: URL.init(fileURLWithPath: destinationPath as String))
        } catch {
            SceneDelegate.showAlert(title: "Failed to move imported file from Temp Directory to ImportedDocuments", error: error as NSError)
        }
        //remove the file from the default 'Inbox' folder
        //PDFileImportManager.purgeInboxDirectory(fileName:fileName)
        //fire a notification to update the collection list if FIM screen is currently displaying
        NotificationCenter.default.post(name: NSNotification.Name.FIMImportedFile, object: nil)
    }
    
    static func showAlert(title:String, error:NSError) {
        guard let topVC = AppDelegate.shared.getTopViewController() else { return }
        Alert().showAlertMSG(title, message: error.localizedDescription, OK_Btn: "OK", useStandardTextSize: false, View: topVC)
    }

}
