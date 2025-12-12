//
//  AlertController.swift
//  OGSAIR
//
//  Created by Andrew Mascolo on 7/19/16.
//  Copyright © 2016 DEP. All rights reserved.
//

import Foundation
import UIKit

struct PDDateFormatter {
    static func createLocalFormatter(_ dateFormat: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = dateFormat
        return formatter
    }
    static let MMddyyyy_Formatter : DateFormatter = PDDateFormatter.createLocalFormatter("MM/dd/yyyy")
    static let MMddyyyy_hha_Formatter : DateFormatter = PDDateFormatter.createLocalFormatter("MM/dd/yyyy : h a")
    static let MMddyyyy_hhmma_Formatter : DateFormatter = PDDateFormatter.createLocalFormatter("MM/dd/yyyy hh:mm a")
    static let MMddyyyy_hhmmssa_Formatter : DateFormatter = PDDateFormatter.createLocalFormatter("MM/dd/yyyy hh:mm:ss a")
}

extension Date {
   
    func as_MMddyyyy_hha_String() -> String {
        return PDDateFormatter.MMddyyyy_hha_Formatter.string(from: self)
    }
    
    func as_MMddyyyy_hhmmssa_String() -> String {
        return PDDateFormatter.MMddyyyy_hhmmssa_Formatter.string(from: self)
    }
}

extension UISegmentedControl {
    
    func setFontSize(_ fontSize: CGFloat, color: UIColor = .black) {
        
        let normalTextAttributes: [NSAttributedString.Key : Any] = [
            NSAttributedString.Key.foregroundColor: color,
            NSAttributedString.Key.font: UIFont.systemFont(ofSize: fontSize, weight: UIFont.Weight.regular)
        ]
        
        let boldTextAttributes: [NSAttributedString.Key : Any] = [
            NSAttributedString.Key.foregroundColor: (self.backgroundColor ?? self.layer.backgroundColor) ?? UIColor.black,
            NSAttributedString.Key.font: UIFont.systemFont(ofSize: fontSize, weight: UIFont.Weight.medium)
        ]
        
        self.setTitleTextAttributes(normalTextAttributes, for: .highlighted)
        self.setTitleTextAttributes(normalTextAttributes, for: .normal)
        self.setTitleTextAttributes(boldTextAttributes, for: .selected)
    }
    
}


class CustomActivity: UIActivity {
    var customActivityType = ""
    var activityName = ""
    var activityImageName = ""
    var customActionWhenTapped:(() -> Void)!
    
    init(title: String, imageName:String, performAction: @escaping (() -> ()) ) {
        self.activityName = title
        self.activityImageName = imageName
        self.customActivityType = "Action \(title)"
        self.customActionWhenTapped = performAction
        super.init()
    }
    
    override var activityType: UIActivity.ActivityType? {
        return UIActivity.ActivityType(rawValue: customActivityType)
    }
    
    override var activityTitle: String? {
        return activityName
    }
    
    override var activityImage: UIImage? {
        return UIImage(named: activityImageName)
    }
    
    override func canPerform(withActivityItems activityItems: [Any]) -> Bool {
        return true
    }
    
    override var activityViewController: UIViewController? {
        return nil
    }
    
    override func perform() {
        customActionWhenTapped()
    }
}

class Alert {
    
    var alert : UIAlertController?
    
    func showAlertMSG(_ title: String? = nil,
                      message: String? = nil,
                      OK_Btn: String? = nil,
                      OK_Style: UIAlertAction.Style = .default,
                      OK_Handler:((UIAlertAction?) -> Void)? = nil ,
                      Cancel_Btn: String? = nil,
                      Cancel_Style: UIAlertAction.Style = .default,
                      Cancel_Handler:((UIAlertAction?) -> Void)? = nil,
                      Completion_Handler:(() -> Void)? = nil,
                      DismissDelay: Double? = 1.0,
                      useStandardTextSize: Bool = true,
                      titleTextSize: CGFloat = 22,
                      messageTextSize: CGFloat = 18,
                      enableManual: Bool = false,
                      titleAlignment: NSTextAlignment = .center,
                      messageAlignment: NSTextAlignment = .center,
                      View : UIViewController) {
        
        if (Cancel_Btn == nil && OK_Btn == nil) || enableManual == false {
            dismissAlert()
        }
        
        if useStandardTextSize {
            alert = UIAlertController(title: title, message: message, preferredStyle: UIAlertController.Style.alert)
        } else {
            alert = UIAlertController(title: "", message: "", preferredStyle: UIAlertController.Style.alert)
        }
        
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = titleAlignment
        // set the attributes for the title and message text
        let attributedTitleString = NSAttributedString(string: title ?? "",
                                                       attributes: [ NSAttributedString.Key.paragraphStyle: paragraphStyle,
                                                                     NSAttributedString.Key.font : UIFont.boldSystemFont(ofSize: titleTextSize) ])
        
        paragraphStyle.alignment = messageAlignment
        let attributedMessageString = NSAttributedString(string: "\n" + (message ?? ""),
                                                         attributes: [ NSAttributedString.Key.paragraphStyle: paragraphStyle,
                                                                       NSAttributedString.Key.font : UIFont.systemFont(ofSize: messageTextSize) ])
        
        
        if OK_Btn != nil { alert?.addAction(UIAlertAction(title: OK_Btn, style: OK_Style, handler: OK_Handler)) }
        if Cancel_Btn != nil { alert?.addAction( UIAlertAction(title: Cancel_Btn, style: Cancel_Style, handler: Cancel_Handler)) }
        
        if View.presentedViewController == nil {
            DispatchQueue.main.async(execute: {
                if !useStandardTextSize {
                    self.alert?.setValue(attributedTitleString, forKey: "attributedTitle")
                    self.alert?.setValue(attributedMessageString, forKey: "attributedMessage")
                }
                guard let nAlert = self.alert else { return }
                View.present(nAlert, animated: true, completion: ((Cancel_Btn != nil || OK_Btn != nil) || enableManual != false ? Completion_Handler : nil))
            })
        }
        
        // Auto dismiss alert with delay if no buttons were added
        if (Cancel_Btn == nil && OK_Btn == nil) && enableManual == false {
            // Delay the dismissal by 1 seconds
            let delay = (DismissDelay ?? 1) * Double(NSEC_PER_SEC)
            let time = DispatchTime.now() + Double(Int64(delay)) / Double(NSEC_PER_SEC)
            DispatchQueue.main.asyncAfter(deadline: time, execute: {
                self.alert?.dismiss(animated: true, completion: Completion_Handler)
            })
        }
    }
    
    func dismissAlert(_ Completion_Handler:(() -> Void)? = nil) {
        alert?.dismiss(animated: true, completion: Completion_Handler)
    }
    
}

extension String {
    func trim() -> String {
        return self.trimmingCharacters(in: NSCharacterSet.whitespacesAndNewlines)
    }
    
    func contains(_ array: [String]) -> Bool {
        var found = false
        
        array.forEach({
            str in
            guard self.contains(str) else { return }
            found = true
            return 
        })
        
        return found
    }
    
    func matches(_ array: [String]) -> Int? {
        var index = 0
        var found = false
        
        array.forEach({
            str in
            if self == str {
                found = true
            } else {
                index += 1
            }
        })
        
        return found ? index : nil
    }
    
    func index(of string: String, options: CompareOptions = .literal) -> Index? {
        return range(of: string, options: options)?.lowerBound
    }
    
    func subString(start: Int, end: Int) -> String {
        guard start >= 0 && start < self.count else { return "" }
        guard end < self.count else { return ""}
        
        let S = self.index(self.startIndex, offsetBy: start)
        let E = self.index(self.startIndex, offsetBy: end)
        return String(self[S...E])
    }
}

extension UIViewController {
    func delay(_ time: Double, _ completion:( () -> Void)?) {
        let delay = time * Double(NSEC_PER_SEC)
        let time = DispatchTime.now() + Double(Int64(delay)) / Double(NSEC_PER_SEC)
        DispatchQueue.main.asyncAfter(deadline: time, execute: {
            completion?()
        })
    }
}

open class PaddingLabel: UILabel {
    
    public var rectInsets: UIEdgeInsets = .init(top: 0, left: 4, bottom: 0, right: 4)
    
    open override func drawText(in rect: CGRect) {
        super.drawText(in: rect.insetBy(dx: (rectInsets.left + rectInsets.right)/2, dy: (rectInsets.top + rectInsets.bottom)/2))
    }
    
    open override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + rectInsets.left + rectInsets.right,
                      height: size.height + rectInsets.top + rectInsets.bottom)
    }
}
