//
//  SettingsViewModel.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 1/17/22.
//

import Foundation
import UIKit

// Settings Models

enum SettingsTypes {
    case button(_ title: String, _ target: Any?, action: Any?)
}

struct SettingsObject {
    var title: String
    var type: SettingsTypes
}

struct SettingsGroup {
    var title: String?
    var objects: [SettingsObject]
}

class SettingsViewModel {
    
    var groupedItems: [SettingsGroup] {
        return [
            SettingsGroup(title: "Basic Settings",
                          objects: [
                            saveData,
                            viewStats,
                            checkiCloudStatus
                          ]
                         ),
//            SettingsGroup(title: "Other",
//                          objects: [
//                            openFileBrowser
//                          ]
//                         )
        ]
    }
    
    // Objects
    var checkiCloudStatus: SettingsObject {
        return SettingsObject(title: "Check iCloud Status", type: .button("Check Status", self, action: {
            CloudKitUtilities.checkStatus() {
                status in
                
                var statusStr = ""
                switch status {
                case .success(_):
                    statusStr = "iCloud is Available"
                case .failure(let error):
                    statusStr = error.localizedDescription
                }
                
                DispatchQueue.main.async {
                    guard let topVC = AppDelegate.shared.getTopViewController() else { return }
                    Alert().showAlertMSG(statusStr, OK_Btn: "Ok", View: topVC)
                }
                
            }
        }))
    }
    
    var saveData: SettingsObject {
        return SettingsObject(title: "Save Data", type: .button("Save", self, action: {
            let vc = Storyboards.Main_Storyboard.exportImportVC_ViewController()
            vc.textToShow = ""
            let nav = UINavigationController(rootViewController: vc)
            nav.modalPresentationStyle = .fullScreen
            
            guard let topVC = AppDelegate.shared.getTopViewController() else { return }
            topVC.present(nav, animated: true, completion: nil)
        }))
    }
    
    var viewStats: SettingsObject {
        return SettingsObject(title: "View Stats", type: .button("View", self, action: {
            let vc = Storyboards.Main_Storyboard.statsVC_ViewController()
            let nav = UINavigationController(rootViewController: vc)
            nav.modalPresentationStyle = .fullScreen
            
            guard let topVC = AppDelegate.shared.getTopViewController() else { return }
            topVC.present(nav, animated: true, completion: nil)
        }))
    }
    
    var openFileBrowser: SettingsObject {
        return SettingsObject(title: "Open File Browser", type: .button("View", self, action: {
//            let FileVC = Storyboards.FileBrowser_Storyboard.fileBrowserVC_ViewController()
//            AppDelegate.shared.getTopNavigationController()?.pushViewController(FileVC, animated: true)
        }))
    }
}
