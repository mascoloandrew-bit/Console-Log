////
////  AMThemeColorHelper.swift
////  AMThemeableViews
////
////  Created by Andrew Mascolo on 7/21/18.
////  Copyright © 2018 Andrew Mascolo. All rights reserved.
////
//
//import Foundation
//import UIKit
//
//public var cobaltBlue = UIColor.init(red: 0, green: 71/255.0, blue: 171/255.0, alpha: 1)
//public var skyBlue = UIColor.init(red: 0.6, green: 0.6, blue: 1, alpha: 1)
//public var rubyRed = UIColor.init(red: 187/255.0, green: 10/255.0, blue: 30/255.0, alpha: 1)
//public var deepGreen = UIColor.init(red: 0, green: 100/255.0, blue: 0, alpha: 1)
//public var uraniumYellow = UIColor.init(red: 189/255.0, green: 168/255.0, blue: 10/255.0, alpha: 1)
//public var violet = UIColor.init(red: 138/255.0, green: 43/255.0, blue: 226/255.0, alpha: 1)
//public var slateBlue = UIColor.init(red: 72/255.0, green: 61/255.0, blue: 139/255.0, alpha: 1)
//public var slateGrey = UIColor.init(red: 0.3, green: 0.3, blue: 0.3, alpha: 1)
//public var duskBlack = UIColor.init(red: 0.2, green: 0.2, blue: 0.2, alpha: 1)
//public var azure = UIColor.init(red: 240/255.0, green: 1, blue: 1, alpha: 1)
//public var beige = UIColor.init(red: 245/255.0, green: 245/255.0, blue: 220/255.0, alpha: 1)
//
//public enum AMColorTheme: Int {
//    case amBlue = 0
//    case amGreen
//    case amRed
//    case amLightBlue
//    case amCarbon
//    case amClassicDigital
//    case amNewDigital
//    case custom
//
//    private static let UserDefaultsKey = "AMColorTheme"
//    private static let UserDefaultsKeyPrimary = "AMColorThemePrimary"
//    private static let UserDefaultsKeySecondary = "AMColorThemeSecondary"
//
//    public static func getThemeList() -> [AMColorTheme] {
//        return [.amBlue, .amGreen, .amRed, .amLightBlue, .amCarbon, .amClassicDigital, .amNewDigital, .custom]
//    }
//
//    public static func getColorThemeName(_ theme: AMColorTheme) -> String {
//        switch theme {
//        case .amBlue: return "Blue"
//        case .amGreen: return "Green"
//        case .amRed: return "Red"
//        case .amLightBlue: return "Light Blue"
//        case .amCarbon: return "Carbon"
//        case .amClassicDigital: return "Classic Digital"
//        case .amNewDigital: return "New Digital"
//        case .custom: return "Custom"
//        }
//    }
//
//    public static func getColorTheme() -> AMColorTheme {
//        let standardUserDefaults = UserDefaults.standard
//        return AMColorTheme(rawValue: standardUserDefaults.integer(forKey: UserDefaultsKey)) ?? .amBlue
//    }
//
//    public static func loadColorTheme() {
//        setColorTheme(getColorTheme())
//    }
//
//    public static func setCustomColorTheme(primaryColor: UIColor, secondaryColor: UIColor) {
//        let standardUserDefaults = UserDefaults.standard
//
//        do {
//            let pColorData = try NSKeyedArchiver.archivedData(withRootObject: primaryColor, requiringSecureCoding: false)
//            let sColorData = try NSKeyedArchiver.archivedData(withRootObject: secondaryColor, requiringSecureCoding: false)
//
//            standardUserDefaults.set(pColorData, forKey: UserDefaultsKeyPrimary)
//            standardUserDefaults.set(sColorData, forKey: UserDefaultsKeySecondary)
//
//            standardUserDefaults.setValue(AMColorTheme.custom.rawValue, forKey: UserDefaultsKey)
//            standardUserDefaults.synchronize()
//
//            loadColorTheme()
//            AMTheme.applyTheme()
//            NotificationCenter.default.post(Notification(name: .AMThemeColorDidChange, object: nil))
//        } catch {
//            print(error, #function)
//        }
//    }
//
//    public static func setColorTheme(_ theme: AMColorTheme) {
//        let standardUserDefaults = UserDefaults.standard
//
//        switch theme {
//        case .amBlue:
//            AMTheme.primaryColor = cobaltBlue
//            AMTheme.secondaryColor = deepGreen
//            AMTheme.darkerPrimaryColor = AMTheme.primaryColor.darkerColor()
//            AMTheme.lighterPrimaryColor = AMTheme.primaryColor.lighterColor()
//            AMTheme.darkerSecondaryColor = AMTheme.secondaryColor.darkerColor()
//            AMTheme.lighterSecondaryColor = AMTheme.secondaryColor.lighterColor()
//            AMTheme.backgroundColor = beige
//        case .amGreen:
//            AMTheme.primaryColor = deepGreen
//            AMTheme.secondaryColor = cobaltBlue
//            AMTheme.darkerPrimaryColor = AMTheme.primaryColor.darkerColor()
//            AMTheme.lighterPrimaryColor = AMTheme.primaryColor.lighterColor()
//            AMTheme.darkerSecondaryColor = AMTheme.secondaryColor.darkerColor()
//            AMTheme.lighterSecondaryColor = AMTheme.secondaryColor.lighterColor()
//            AMTheme.backgroundColor = beige
//        case .amRed:
//            AMTheme.primaryColor = rubyRed
//            AMTheme.secondaryColor = uraniumYellow
//            AMTheme.darkerPrimaryColor = AMTheme.primaryColor.darkerColor()
//            AMTheme.lighterPrimaryColor = AMTheme.primaryColor.lighterColor()
//            AMTheme.darkerSecondaryColor = AMTheme.secondaryColor.darkerColor()
//            AMTheme.lighterSecondaryColor = AMTheme.secondaryColor.lighterColor()
//            AMTheme.backgroundColor = beige
//        case .amLightBlue:
//            AMTheme.primaryColor = skyBlue
//            AMTheme.secondaryColor = skyBlue.darkerColor()
//            AMTheme.darkerPrimaryColor = AMTheme.primaryColor.darkerColor()
//            AMTheme.lighterPrimaryColor = AMTheme.primaryColor.lighterColor()
//            AMTheme.darkerSecondaryColor = AMTheme.secondaryColor.darkerColor()
//            AMTheme.lighterSecondaryColor = AMTheme.secondaryColor.lighterColor()
//            AMTheme.backgroundColor = UIColor.lightGray
//        case .amCarbon:
//            AMTheme.primaryColor = duskBlack
//            AMTheme.secondaryColor = slateGrey
//            AMTheme.darkerPrimaryColor = AMTheme.primaryColor.darkerColor()
//            AMTheme.lighterPrimaryColor = AMTheme.primaryColor.lighterColor()
//            AMTheme.darkerSecondaryColor = AMTheme.secondaryColor.darkerColor()
//            AMTheme.lighterSecondaryColor = AMTheme.secondaryColor.lighterColor()
//            AMTheme.backgroundColor = duskBlack.lighterColor()
//            AMTheme.textColor = UIColor.white
//        case .amClassicDigital:
//            AMTheme.primaryColor = deepGreen.lighterColor()
//            AMTheme.secondaryColor = duskBlack
//            AMTheme.darkerPrimaryColor = AMTheme.primaryColor.darkerColor()
//            AMTheme.lighterPrimaryColor = AMTheme.primaryColor.lighterColor()
//            AMTheme.darkerSecondaryColor = AMTheme.secondaryColor.darkerColor()
//            AMTheme.lighterSecondaryColor = AMTheme.secondaryColor.lighterColor()
//            AMTheme.backgroundColor = duskBlack.lighterColor()
//            AMTheme.textColor = UIColor.white
//        case .amNewDigital:
//            AMTheme.primaryColor = skyBlue.darkerColor()
//            AMTheme.secondaryColor = duskBlack
//            AMTheme.darkerPrimaryColor = AMTheme.primaryColor.darkerColor()
//            AMTheme.lighterPrimaryColor = AMTheme.primaryColor.lighterColor()
//            AMTheme.darkerSecondaryColor = AMTheme.secondaryColor.darkerColor()
//            AMTheme.lighterSecondaryColor = AMTheme.secondaryColor.lighterColor()
//            AMTheme.backgroundColor = duskBlack.lighterColor()
//            AMTheme.textColor = UIColor.white
//        case .custom:
//            let primary = UIColor(red: 2.0/255, green: 64.0/255, blue: 114.0/255, alpha: 1.0)
//            let secondary = UIColor(red: 77.0/255, green: 108.0/255, blue: 9.0/255, alpha: 1.0)
//
//            if let p = standardUserDefaults.object(forKey: UserDefaultsKeyPrimary) as? Data,
//               let s = standardUserDefaults.object(forKey: UserDefaultsKeySecondary) as? Data {
//                AMTheme.primaryColor = try? NSKeyedUnarchiver.unarchivedObject(ofClass: UIColor.self, from: p)
//                AMTheme.secondaryColor = try? NSKeyedUnarchiver.unarchivedObject(ofClass: UIColor.self, from: s)
//                AMTheme.darkerPrimaryColor = AMTheme.primaryColor.darkerColor()
//                AMTheme.lighterPrimaryColor = AMTheme.primaryColor.lighterColor()
//                AMTheme.darkerSecondaryColor = AMTheme.secondaryColor.darkerColor()
//                AMTheme.lighterSecondaryColor = AMTheme.secondaryColor.lighterColor()
//            } else {
//                AMTheme.primaryColor = primary
//                AMTheme.secondaryColor = secondary
//                AMTheme.darkerPrimaryColor = AMTheme.primaryColor.darkerColor()
//                AMTheme.lighterPrimaryColor = AMTheme.primaryColor.lighterColor()
//                AMTheme.darkerSecondaryColor = AMTheme.secondaryColor.darkerColor()
//                AMTheme.lighterSecondaryColor = AMTheme.secondaryColor.lighterColor()
//            }
//        }
//
//        let selectedColorTheme = AMColorTheme(rawValue: standardUserDefaults.integer(forKey: UserDefaultsKey))
//        if selectedColorTheme != theme {
//            standardUserDefaults.setValue(theme.rawValue, forKey: UserDefaultsKey)
//            standardUserDefaults.synchronize()
//        }
//
//        AMTheme.applyTheme()
//        NotificationCenter.default.post(Notification(name: .AMThemeColorDidChange, object: nil))
//    }
//}
//
//
