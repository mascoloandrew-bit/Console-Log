//
//  AMLabel.swift
//  AMThemeableViews
//
//  Created by Andrew Mascolo on 7/21/18.
//  Copyright © 2018 Andrew Mascolo. All rights reserved.
//

import UIKit

@IBDesignable open class AMLabel: UIView {
    @IBInspectable public var text: String = ""
    @IBInspectable public var attributedText: NSAttributedString? = nil
    public var label: UILabel!
    public var rectInsets: UIEdgeInsets = UIEdgeInsets.init(top: 0, left: 4, bottom: 0, right: 4)
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required public init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setup()
    }
    
    func setup() {
        let nframe = CGRect(x: rectInsets.left,
                            y: rectInsets.top,
                            width: frame.size.width - abs(rectInsets.left + rectInsets.right),
                            height: frame.size.height - abs(rectInsets.top + rectInsets.bottom))
        
        label = UILabel(frame: nframe)
        label.text = text
        label.attributedText = attributedText
        
        self.addSubview(label)
    }
}
