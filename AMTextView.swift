//
//  AMTextView.swift
//  AMThemeableViews
//
//  Created by Andrew Mascolo on 7/21/18.
//  Copyright © 2018 Andrew Mascolo. All rights reserved.
//

import Foundation
import UIKit

public class AMTextView: UITextView {
    @IBInspectable public var maxLength: NSNumber?
    @IBInspectable public var minLength: NSNumber?
    @IBInspectable public var allowSpaces: Bool = true
    @IBInspectable public var allowUnicode: Bool = true
    @IBInspectable public var textTag: String?
    @IBInspectable public var required: Bool = false
    @IBInspectable public var rectInsets: UIEdgeInsets = .zero {
        didSet { self.setNeedsDisplay() }}
    
//    public var borderStyle: UITextField.BorderStyle = .none {
//        didSet { renderBorder() }}
    @IBInspectable public var borderColor: UIColor = UIColor(white: 0.7, alpha: 1) {
        didSet { renderBorder() }}
    @IBInspectable public var normalBackgroundColor: UIColor? = nil {
        didSet { renderBorder() }}
    @IBInspectable public var disabledBackgroundColor: UIColor? = UIColor(white: 0.95, alpha: 1) {
        didSet { renderBorder() }}
    @IBInspectable public var isEnabled: Bool = true {
        didSet { renderBorder() }}
    @IBInspectable public var errorColor: UIColor? = UIColor(red: 1, green: 0, blue: 0, alpha: 0.3) {
        didSet { renderBorder() }}
    
    public var hasError: Bool = false { didSet { renderBorder() }}
    
    public override init(frame: CGRect, textContainer: NSTextContainer?) {
        super.init(frame: frame, textContainer: textContainer)
    }
    
    required public init?(coder:NSCoder) {
        super.init(coder: coder)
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
		if #available(iOS 17.0, *) {
			switch borderStyle {
					//        case .line:
					//            layer.borderColor = borderColor.cgColor
					//            layer.borderWidth = 1
					//            layer.cornerRadius = 0
					//        case .bezel:
					//            layer.borderColor = borderColor.cgColor
					//            layer.borderWidth = 2
					//            layer.cornerRadius = 0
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
		} else {
			layer.borderColor = borderColor.cgColor
			layer.borderWidth = 0.5
			layer.cornerRadius = 5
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
    
    public func requirementsMet() -> Bool {
        guard let text = self.text else { return false }
        if !required || (isValidText(text) && !text.isEmpty) {
            return true
        } else {
            self.hasError = true // if neither of the above conditions are true, then there was an error
        }
        return false
    }
    
}
