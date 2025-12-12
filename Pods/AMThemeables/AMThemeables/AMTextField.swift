//
//  AMTextField.swift
//  AMThemeableViews
//
//  Created by Andrew Mascolo on 7/21/18.
//  Copyright © 2018 Andrew Mascolo. All rights reserved.
//

import Foundation
import UIKit

public class AMTextField: UITextField {
    @IBInspectable public var maxLength: NSNumber?
    @IBInspectable public var minLength: NSNumber?
    @IBInspectable public var allowSpaces: Bool = true
    @IBInspectable public var allowUnicode: Bool = true
    @IBInspectable public var textTag: String?
    @IBInspectable public var required: Bool = false
    @IBInspectable public var rectInsets: UIEdgeInsets = .zero { didSet { self.setNeedsDisplay() }}
    @IBInspectable public var borderColor: UIColor = UIColor(white: 0.7, alpha: 1) { didSet { renderBorder() }}
    
    @IBInspectable public var normalBackgroundColor: UIColor? = nil { didSet { renderBorder() }}
    @IBInspectable public var disabledBackgroundColor: UIColor? = UIColor(white: 0.95, alpha: 1) { didSet { renderBorder() }}
    @IBInspectable public var errorColor: UIColor? = UIColor(red: 1, green: 0, blue: 0, alpha: 0.3) { didSet { renderBorder() }}
    @IBInspectable public var memoryKey: String?
    
    public var hasError: Bool = false { didSet { renderBorder() }}
    
    private let userDefaults = UserDefaults.standard
    private var memoryEntries: [String] = []
    
    
    override public init(frame:CGRect) {
        super.init(frame: frame)
    }
    
    required public init?(coder:NSCoder) {
        super.init(coder: coder)
    }
    
    private func setup() {
        guard let memoryKey = memoryKey else { return }
        memoryEntries = userDefaults.array(forKey: memoryKey) as? [String] ?? []
    }
    
    public func isValidText(_ text: String) -> Bool {
        if let minLength = minLength?.intValue,
            text.count <= minLength {
            return false
        }
        
        if let maxLength = maxLength?.intValue,
            text.count > maxLength {
            return false
        }
        
        if !allowSpaces {
            let textWithoutSpaces = text.replacingOccurrences(of: " ", with: "")
            if textWithoutSpaces.count != text.count {
                return false
            }
        }
        
        if !allowUnicode {
            for c in text.unicodeScalars {
                if !c.isASCII { return false }
            }
        }
        
        return true
    }
    
    private func renderBorder() {
        switch borderStyle {
        case .line:
            layer.borderColor = borderColor.cgColor
            layer.borderWidth = 1
            layer.cornerRadius = 0
        case .bezel:
            layer.borderColor = borderColor.cgColor
            layer.borderWidth = 2
            layer.cornerRadius = 0
        case .roundedRect:
            layer.borderColor = borderColor.cgColor
            layer.borderWidth = 0.5
            layer.cornerRadius = 5
        case .none:
            layer.borderColor = nil
            layer.borderWidth = 0
            layer.cornerRadius = 0
        default: break
        }
        
        if isEnabled == false {
            backgroundColor = disabledBackgroundColor ?? backgroundColor
        } else if hasError == true {
            layer.borderColor = errorColor?.cgColor
            if layer.borderWidth == 0 { layer.borderWidth = 0.5 }
            if layer.cornerRadius == 0 { layer.cornerRadius = 5 }
        } else {
            backgroundColor = normalBackgroundColor ?? backgroundColor
        }
        
        setNeedsLayout()
    }
    
    // For placeholder
    override public func textRect(forBounds rect: CGRect) -> CGRect {
        return rect.inset(by: rectInsets)
    }
    
    // For editable text
    override public func editingRect(forBounds rect: CGRect) -> CGRect {
        return rect.inset(by: rectInsets)
    }
    
    public func requirementsMet() -> Bool {
        guard let text = self.text else { return false }
        if !required || (isValidText(text) && !text.isEmpty) {
            return true
        } else {
            self.hasError = true // if neither of the above conditions are true, then there was an error
        }
        return false
    }
    
    public func flashError() {
        DispatchQueue.main.async { [weak self] in
            guard let me = self else { return }
            
            me.hasError = true
            
            me.delay(0.5) {
                me.hasError = false
            }
        }
    }
    
    private func delay(_ time: Double, _ completion:( () -> Void)?) {
        let delay = time * Double(NSEC_PER_SEC)
        let time = DispatchTime.now() + Double(Int64(delay)) / Double(NSEC_PER_SEC)
        DispatchQueue.main.asyncAfter(deadline: time, execute: {
            completion?()
        })
    }
}
