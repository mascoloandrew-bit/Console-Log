//
//  AMExtensions.swift
//  AMThemeableViews
//
//  Created by Andrew Mascolo on 7/21/18.
//  Copyright © 2018 Andrew Mascolo. All rights reserved.
//

import UIKit

public extension UIColor {
    func darkerColor() -> UIColor {
        var h: CGFloat = 0.0, s: CGFloat = 0.0, b: CGFloat = 0.0, a: CGFloat = 0.0
        if self.getHue(&h, saturation: &s, brightness: &b, alpha: &a) {
            return UIColor(hue: h, saturation: s, brightness: b * 0.8, alpha: a)
        } else {
            return self
        }
    }
    
    func lighterColor() -> UIColor {
        var h: CGFloat = 0.0, s: CGFloat = 0.0, b: CGFloat = 0.0, a: CGFloat = 0.0
        if self.getHue(&h, saturation: &s, brightness: &b, alpha: &a) {
            return UIColor(hue: h, saturation: s, brightness: b * 1.2, alpha: a)
        } else {
            return self
        }
    }
}

public extension UIImage {
    func tintedImageWithColor(_ tintColor: UIColor) -> UIImage {
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        tintColor.setFill()
        let bounds = CGRect(x: 0, y: 0, width: size.width, height: size.height)
        UIRectFill(bounds)
        draw(in: bounds, blendMode: .destinationIn, alpha: 1.0)
        let tintedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return tintedImage!
    }
}



public extension NSNotification.Name {
    static let AMThemeColorDidChange = NSNotification.Name(rawValue: "AMThemeColorDidChangeNotification")
}

public extension UIView {
    func fadeIn(duration: TimeInterval = 1.0, delay: TimeInterval = 0.0, completion: @escaping ((Bool) -> Void) = {(finished: Bool) -> Void in}) {
        UIView.animate(withDuration: duration, delay: delay, options: UIView.AnimationOptions.curveEaseIn, animations: {
            self.alpha = 1.0
        }, completion: completion)  }
    
    func fadeOut(duration: TimeInterval = 1.0, delay: TimeInterval = 3.0, completion: @escaping (Bool) -> Void = {(finished: Bool) -> Void in}) {
        UIView.animate(withDuration: duration, delay: delay, options: UIView.AnimationOptions.curveEaseIn, animations: {
            self.alpha = 0.0
        }, completion: completion)
    }
    
    func addSubviews(_ views: [UIView?]) {
        views.forEach({
            guard let view = $0 else { return }
            addSubview(view)
        })
    }
    
    func addSubviewIfDoesNotExist(_ view: UIView?) {
        guard let view = view else { print("View was nil"); return }
        guard !subviews.contains(where: {$0.tag == view.tag})
            else { print("View with tag: \(view.tag) already exists"); return }
        addSubview(view)
    }
    
    func getView(withTag tag: Int) -> UIView? {
        return subviews.first(where: {$0.tag == tag})
    }

}

extension UILabel {
    func insetByRect(_ rect: UIEdgeInsets) {
        self.frame = self.frame.insetBy(dx: (rect.left + rect.right) / 2, dy: (rect.top + rect.bottom) / 2)
    }
}

extension String {
    func ranges(of string: String, options: CompareOptions = .literal) -> [NSRange] {
        var result: [NSRange] = []
        var start = startIndex
        while let mRange = range(of: string, options: options, range: start..<endIndex) {
            let lower: Int = self.distance(from: self.startIndex, to: mRange.lowerBound )
            let upper: Int = self.distance(from: self.startIndex, to: mRange.upperBound )
            let range = NSRange.init(location: lower, length: upper - lower)
            result.append(range)
            start = mRange.upperBound
        }
        return result
    }
    
    public func highLightText(from searchedString: String, exactMatch: Bool = false, withColor: UIColor = UIColor.yellow, withFont: UIFont = UIFont.systemFont(ofSize: 16, weight: UIFont.Weight.bold)) -> NSAttributedString {
        let attributedString = NSMutableAttributedString(string: self)
        let text = exactMatch ? self : self.lowercased()
        
        for match in text.ranges(of: searchedString) {
            attributedString.addAttribute(NSAttributedString.Key.font, value: withFont, range: match)
            attributedString.addAttribute(NSAttributedString.Key.backgroundColor, value: withColor, range: match)
        }
        return attributedString
    }
}

extension UIImage {
    func resizeImage(_ targetSize: CGSize) -> UIImage {
        let size = self.size
        
        let widthRatio  = targetSize.width  / size.width
        let heightRatio = targetSize.height / size.height
        
        // Figure out what our orientation is, and use that to form the rectangle
        var newSize: CGSize
        if widthRatio > heightRatio {
            newSize = CGSize(width: size.width * heightRatio, height: size.height * heightRatio)
        } else {
            newSize = CGSize(width: size.width * widthRatio,  height: size.height * widthRatio)
        }
        
        // This is the rect that we've calculated out and this is what is actually used below
        let rect = CGRect(x: 0, y: 0, width: newSize.width, height: newSize.height)
        
        // Actually do the resizing to the rect using the ImageContext stuff
        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        self.draw(in: rect)
        guard let newImage = UIGraphicsGetImageFromCurrentImageContext() else { return self }
        UIGraphicsEndImageContext()
        
        return newImage
    }
}
