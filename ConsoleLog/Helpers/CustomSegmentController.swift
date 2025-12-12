//
//  CustomSegmentController.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 3/27/20.
//

import Foundation
import UIKit

protocol CustomSegmentDelegate: AnyObject {
    func resultString(_ sender: CustomSegmentController, finalString: String)
}

class CustomSegmentController: UIView {
    weak var delegate: CustomSegmentDelegate?
    
    struct _CustSegment {
        var view: PaddingLabel
        var id: String
        var state: Bool
    }
    
    var selectedString = "" {
        didSet {
            for index in 0..<itemStates.count {
                var item = itemStates[index]
                if selectedString.contains(item.id) {
                    item.state = true
                    itemStates[index] = item
                }
            }
            
            updateStates()
        }
    }
    
    var items: [String] = [] {
        didSet {
            renderViews()
        }
    }
    
    private var itemStates: [_CustSegment] = []
    private let mainStack = UIStackView()
    
    var selectedColors = (UIColor.white, UIColor.darkGray)
    var unselectedColors = (UIColor.darkGray, UIColor.white)
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    func setup() {
        mainStack.axis = .horizontal
        mainStack.distribution = .fillEqually
        mainStack.spacing = 1
        self.addSubview(mainStack)
        mainStack.anchor(toSuper: self)
    }
    
    func renderViews() {
        itemStates.removeAll()
        mainStack.arrangedSubviews.forEach({ $0.removeFromSuperview() })
        
        for (i, item) in items.enumerated() {
            let label = PaddingLabel()
            label.text = item
            label.tag = i
            label.font = UIFont.systemFont(ofSize: 12)
            label.isUserInteractionEnabled = true
            
            label.textAlignment = .center
            label.layer.cornerRadius = 5
            label.layer.borderWidth = 0.5
            label.layer.borderColor = UIColor.white.cgColor
            
            label.layer.backgroundColor = unselectedColors.0.cgColor
            label.textColor = unselectedColors.1
            
            let tapGR = UITapGestureRecognizer(target: self, action: #selector(toggleState(_:)))
            label.addGestureRecognizer(tapGR)
            
            mainStack.addArrangedSubview(label)
            let newSegment = _CustSegment(view: label, id: item, state: false)
            itemStates.append(newSegment)
        }
    }
    
    @objc func toggleState(_ sender: UITapGestureRecognizer) {
        guard let text = (sender.view as? UILabel)?.text else { return }
        guard let index = itemStates.firstIndex(where: {$0.id == text }) else { return }
        itemStates[index].state.toggle()
        
        updateStates()
        
        checkStates()
    }
    
    func updateStates() {
        for index in 0..<itemStates.count {
            let item = itemStates[index]
            let newState = item.state
            item.view.layer.backgroundColor = (newState ? selectedColors.0 : unselectedColors.0).cgColor
            item.view.textColor = newState ? selectedColors.1 : unselectedColors.1
            item.view.setNeedsDisplay()
        }
    }
    
    func checkStates() {
        let str = itemStates.filter({$0.state == true})
            .map({$0.id})
            .joined(separator: ", ")
        delegate?.resultString(self, finalString: str)
    }
}
