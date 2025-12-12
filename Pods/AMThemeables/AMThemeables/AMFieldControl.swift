//
//  AMFieldControl.swift
//  AMThemeableViews
//
//  Created by Andrew Mascolo on 7/21/18.
//  Copyright © 2018 Andrew Mascolo. All rights reserved.
//

import UIKit

@objc public protocol AMErrorDelegate: AnyObject {
    @objc optional func hasError(_ sender: AMFieldControl)
}

open class AMFieldControl: UIControl {
    public weak var errorDelegate: AMErrorDelegate?
    public var borderStyle: UITextField.BorderStyle = .none { didSet { renderBorder() }}
    public var borderColor: UIColor = UIColor(white: 0.7, alpha: 1) { didSet { renderBorder() }}
    
    public var normalBackgroundColor: UIColor? = nil { didSet { renderBorder() }}
    public var disabledBackgroundColor: UIColor? = UIColor(white: 0.95, alpha: 1) { didSet { renderBorder() }}
    public var errorColor: UIColor? = UIColor(red: 1, green: 0, blue: 0, alpha: 0.3) { didSet { renderBorder() }}
    open override var isEnabled: Bool { didSet { renderBorder() }}
    public var hasError: Bool = false { didSet { renderBorder() }}
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        loadView()
    }
    
    public required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        loadView()
    }
    
    open func loadView() {
        normalBackgroundColor = backgroundColor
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
    
}
