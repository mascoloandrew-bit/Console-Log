//
//  AMTheme.swift
//  AMThemeableViews
//
//  Created by Andrew Mascolo on 7/21/18.
//  Copyright © 2018 Andrew Mascolo. All rights reserved.
//

import Foundation
import UIKit

@objc public class AMTheme: NSObject {
    public static var primaryColor: UIColor! = UIColor.init(red: 0.1, green: 0, blue: 0.6, alpha: 1)
    public static var darkerPrimaryColor: UIColor! = UIColor.init(red: 0, green: 0, blue: 0.4, alpha: 1)
    public static var lighterPrimaryColor: UIColor! = UIColor.init(red: 0.3, green: 0.2, blue: 0.9, alpha: 1)
    
    public static var secondaryColor: UIColor! = UIColor.init(red: 0.2, green: 0.5, blue: 0.7, alpha: 1)
    public static var darkerSecondaryColor: UIColor! = UIColor.init(red: 0, green: 0.3, blue: 0.5, alpha: 1)
    public static var lighterSecondaryColor: UIColor! = UIColor.init(red: 0.5, green: 0.7, blue: 0.9, alpha: 1)
    
    public static var backgroundColor: UIColor! = UIColor.init(red: 0.7, green: 0.7, blue: 0.85, alpha: 1)
    public static var tintColor: UIColor! = UIColor.blue
    public static var shadowColor: UIColor! = UIColor.init(red: 0.3, green: 0.3, blue: 0.4, alpha: 1)
    
    public static var deleteColor: UIColor! = UIColor.init(red: 0.8, green: 0.2, blue: 0.2, alpha: 1)
    public static var errorColor: UIColor! = UIColor.red
    public static var warningColor: UIColor = UIColor.init(red: 0.8, green: 0.5, blue: 0, alpha: 1)
    
    public static var fontSize: CGFloat! = 17 { didSet { AMTheme.font = UIFont.systemFont(ofSize: fontSize) }}
    public static var font: UIFont! = UIFont.systemFont(ofSize: 17)
    public static var textColor: UIColor! = UIColor.black
    public static var detailTextColor: UIColor! = UIColor.black
    public static var backgroundPattern: UIImage? = nil {
        didSet {
            guard let bgPattern = backgroundPattern else { return }
            backgroundColor = UIColor.init(patternImage: bgPattern)
        }
    }
    
    public static func applyTheme() {
        //UIApplication.shared.statusBarStyle = UIStatusBarStyle.lightContent
        
        UINavigationBar.appearance().barTintColor = self.primaryColor
        UINavigationBar.appearance().backgroundColor = self.primaryColor
        UINavigationBar.appearance().tintColor = UIColor.white
        UINavigationBar.appearance().titleTextAttributes = [NSAttributedString.Key.foregroundColor: UIColor.white]
        UINavigationBar.appearance().isTranslucent = false
        
        UIPageControl.appearance().backgroundColor = UIColor.white
        UIPageControl.appearance().pageIndicatorTintColor = UIColor.lightGray
        UIPageControl.appearance().currentPageIndicatorTintColor = self.primaryColor
        
    }
}
