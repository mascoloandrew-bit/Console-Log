//
//  AppDelegate.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 10/2/17.
//  Copyright © 2017 PennDOT. All rights reserved.
//

import UIKit
import CoreData

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate, UISplitViewControllerDelegate {
    
    var window: UIWindow?
    let imageDirectory = "Images"
    var managedObjectContext: NSManagedObjectContext? {
        return persistentContainer.viewContext
    }
    var backgroundColor: UIColor = UIColor(patternImage: #imageLiteral(resourceName: "carbonBackground"))
    var primaryColor: UIColor = .white
    
    static var shared: AppDelegate {
        return UIApplication.shared.delegate! as! AppDelegate
    }
    
    static var cShared: ConsoleManager?
    static var gShared: GameManager?
    
    lazy var managedObjectModel:NSManagedObjectModel? = {
        guard let modelURL = Bundle.main.url(forResource: "ConsoleLog", withExtension: "momd") else { return nil }
        return NSManagedObjectModel(contentsOf: modelURL)
    }()
    
    @objc func triggerRefresh() {
        DispatchQueue.main.async {
            [weak self] in
            guard let self = self else { return }
            guard let masterVC = self.getTopViewController() as? MasterViewController else { return }
            masterVC.forceRefresh()
            Alert().showAlertMSG("Core Data Refreshed", View: masterVC)
        }
    }
    
    @objc func alertOfRefresh() {
        DispatchQueue.main.async {
            [weak self] in
            guard let self = self else { return }
            guard let topVC = self.getTopViewController() else { return }
            Alert().showAlertMSG("Refreshing Core Data from iCloud", View: topVC)
        }
    }
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
		UINavigationBar.appearance().tintColor = .white
		UINavigationBar.appearance().titleTextAttributes = [.foregroundColor: UIColor.white]
        return true
    }
    
    func applicationWillResignActive(_ application: UIApplication) {
        // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
        // Use this method to pause ongoing tasks, disable timers, and invalidate graphics rendering callbacks. Game should use this method to pause the game.
    }
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
        // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
    }
    
    func applicationWillEnterForeground(_ application: UIApplication) {
        // Called as part of the transition from the background to the active state; here you can undo many of the changes made on entering the background.
    }
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
        // Saves changes in the application's managed object context before the application terminates.
        NotificationCenter.default.removeObserver(self, name: .NSPersistentStoreCoordinatorStoresWillChange, object: nil)
        NotificationCenter.default.removeObserver(self, name: .NSPersistentStoreRemoteChange, object: nil)
        self.saveContext()
    }
    
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }
    
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        guard let topViewController = self.getTopViewController() else { return false }
        
        let fileName = url.lastPathComponent
        if (!fileName.isEmpty) {
            let aSourceAppName = options[UIApplication.OpenURLOptionsKey.sourceApplication]
            var importMsg:String?
            let sourceAppName = aSourceAppName ?? "No Source App"
            importMsg = "The app \(sourceAppName) wants to send you file named \(fileName)"
            let destinationPath = PDFileImportManager.uniquePathForFIMFile(fileName: fileName)
            let toBeSavedName = destinationPath
            
            if fileName != toBeSavedName {
                importMsg = "The app \(sourceAppName) wants to send you file named \(fileName).\n\nDo you want to accept it?"
            }
            
            let alertController = UIAlertController(title: "Notice", message: importMsg, preferredStyle: .alert)
            alertController.addAction(UIAlertAction(title: "YES", style: .default, handler: {
                (action) -> Void in
                let fileManager = FileManager.default
                do {
                    let alert = Alert()
                    alert.showAlertMSG("Saving File to Device", message: "Please Wait", useStandardTextSize: false, View: topViewController)
                    try fileManager.copyItem(at: url, to: URL.init(fileURLWithPath: destinationPath as String))
                    //remove the file from the defauly 'Inbox' folder
                    PDFileImportManager.purgeInboxDirectory(fileName:fileName)
                    //fire a notification to update the collection list if FIM screen is currently displaying
                    NotificationCenter.default.post(name: NSNotification.Name.FIMImportedFile, object: nil)
                    
                    alert.dismissAlert({
                        (topViewController as? MasterViewController)?.collectionView.reloadData()
                    })
                }
                catch {
                    print("File \(toBeSavedName) cannot be copied to OGSAIR app. Error: \(error)")
                    Alert().showAlertMSG("File Did Not Save", useStandardTextSize: false, View: topViewController)
                }
            }))
            alertController.addAction(UIAlertAction(title: "NO", style: .cancel, handler: nil))
            //present this controller on top of current VC
            topViewController.present(alertController, animated: true, completion: nil)
            return true
            
        }
        return false
    }
    
    // MARK - View Utilities
    func getTopNavigationController() -> UINavigationController? {
        
        guard let window = SceneDelegate.sharedDelegate.keyWindow
        else { print("AppDelegate Window was nil"); return nil }
        
        guard let rootController = window.rootViewController
        else { print("AppDelegate Window RootViewController was nil"); return nil }
        
        guard rootController.isKind(of: UINavigationController.self)
        else { print("RootViewController is not of kind UINavigationController"); return nil }
        
        return rootController as? UINavigationController
    }
    
    func getTopViewController() -> UIViewController? {
        var currentVC:UIViewController?
        
        guard let window = SceneDelegate.sharedDelegate.keyWindow else { return nil }
        guard let rootController = window.rootViewController else { return nil }
        
        let rootVC = rootController as UIViewController
        if rootVC.isKind(of: UINavigationController.self) {
            guard let rootVC = rootVC as? UINavigationController, let cVC = rootVC.visibleViewController else { return nil }
            currentVC = cVC
            return currentVC
        }
        
        //If it is generic View controller then loop though to get presented view controller
        while currentVC?.presentedViewController != nil {
            return (currentVC?.presentedViewController)
        }
        
        return nil
    }
    // MARK: - Core Data stack
    
    lazy var persistentContainer: NSPersistentCloudKitContainer = {
        let container = NSPersistentCloudKitContainer(name: "ConsoleLog")
        
        let description = container.persistentStoreDescriptions.first
        description?.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
        description?.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)
        NotificationCenter.default.addObserver(self, selector: #selector(alertOfRefresh), name: .NSPersistentStoreCoordinatorStoresWillChange, object: container.persistentStoreCoordinator)
        NotificationCenter.default.addObserver(self, selector: #selector(triggerRefresh), name: .NSPersistentStoreRemoteChange, object: container.persistentStoreCoordinator)
        
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                print(error)
                //fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        
        return container
    }()
    
    // MARK: - Core Data Saving support
    
    func saveContext () {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }
    
}

extension Notification.Name {
    static let FIMImportedFile = Notification.Name(rawValue: "FIMImportedFile")
}

