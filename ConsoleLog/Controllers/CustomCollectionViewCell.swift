//
//  CustomCollecitonViewCell.swift
//  ConsoleLog
//
//  Created by Mascolo, Andrew on 7/10/18.
//  Copyright © 2018 PennDOT. All rights reserved.
//

import Foundation
import UIKit

class custCollectionHeaderViewCell: UICollectionReusableView {
    @IBOutlet weak var label: UILabel! {
        didSet {
            label?.textColor = AppDelegate.shared.primaryColor
        }
    }
}

class custCollectionFooterViewCell: UICollectionReusableView {
    @IBOutlet weak var label: UILabel! {
        didSet {
            label?.textColor = AppDelegate.shared.primaryColor
        }
    }
}

class custCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var cellImage: UIImageView!
    @IBOutlet weak var deleteBtn: UIButton!
    @IBOutlet weak var cellLabel: UILabel! {
        didSet {
            cellLabel?.textColor = AppDelegate.shared.primaryColor
        }
    }
    weak var delegate: removeCellDelegate?
    
    let animationRotateDegres: CGFloat = 0.5
    let animationTranslateX: CGFloat = 1.0
    let animationTranslateY: CGFloat = 1.0
    let count: Int = 1
    
    func wobble(_ start: Bool) {
        let leftOrRight: CGFloat = (count % 2 == 0 ? 1 : -1)
        let rightOrLeft: CGFloat = leftOrRight * -1
        
        let leftWobble: CGAffineTransform = CGAffineTransform(rotationAngle: degreesToRadians(x: animationRotateDegres * leftOrRight))
        let rightWobble: CGAffineTransform = CGAffineTransform(rotationAngle: degreesToRadians(x: animationRotateDegres * rightOrLeft))
        let moveTransform: CGAffineTransform = leftWobble.translatedBy(x: -animationTranslateX, y: -animationTranslateY)
        let conCatTransform: CGAffineTransform = leftWobble.concatenating(moveTransform)
        
        transform = rightWobble // starting point
        let options:UIView.AnimationOptions = start ? [.allowUserInteraction, .repeat, .autoreverse] : []
        UIView.animate(withDuration: 0.2, delay: 0.08, options: options , animations: { () -> Void in
            self.transform = conCatTransform
        }, completion: nil)
    }
    
    func startWobble() {
        deleteBtn.isHidden = false
        //wobble(true)
    }
    
    func stopWobble() {
        deleteBtn.isHidden = true
        //wobble(false)
    }
    
    func degreesToRadians(x: CGFloat) -> CGFloat {
        return CGFloat(Double.pi) * x / 180.0
    }
    
    @IBAction func deleteBtn(_ sender: UIButton) {
        delegate?.removeCollectionCell?(self)
    }
    
}
