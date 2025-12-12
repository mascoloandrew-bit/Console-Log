//
//  SettingViewController.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 1/17/22.
//

import Foundation
import UIKit
 

class SettingViewController: UITableViewController {
    let viewModel = SettingsViewModel()
    
    lazy var groups: [SettingsGroup] = {
        return viewModel.groupedItems
    }()
    
    static func instance() -> SettingViewController {
        let vc = SettingViewController()
        vc.title = "App Settings"
        return vc
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setup()
    }
    
    func setup() {
        view.backgroundColor = AppDelegate.shared.backgroundColor
        
        tableView.tableFooterView = UIView(frame: .zero)
        tableView.allowsSelection = false
        tableView.bounces = false
        tableView.sectionHeaderTopPadding = 0
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
    }
    
    override func numberOfSections(in tableView: UITableView) -> Int {
        return groups.count
    }
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        guard section < groups.count else { return 0 }
        return groups[section].objects.count
    }
    
    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        guard section < groups.count else { return nil }
        return groups[section].title
    }
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let section = indexPath.section
        let row = indexPath.row
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        
        guard section < groups.count else { return cell }
        let groupObjects = groups[section].objects
        
        guard row < groupObjects.count else { return cell }
        let object = groupObjects[row]
        
        cell.contentView.subviews.forEach({$0.removeFromSuperview()})
        cell.contentView.backgroundColor = .clear
        cell.backgroundColor = .systemGray6
        
        let titleLabel = PaddingLabel()
        titleLabel.text = object.title
        
        var typeView: UIView
        
        switch object.type {
        case .button(let title, let target, let action):
            
            if let action = action as? Selector {
                let button = UIButton()
                button.backgroundColor = AMTheme.primaryColor
                button.setTitle(title, for: .normal)
                button.setTitleColor(.white, for: .normal)
                button.addTarget(target, action: action, for: [.touchUpInside])
                typeView = button
            } else if let action = action as? (() -> Void) {
                let button = UIButton(primaryAction: UIAction(handler: { _ in action() }))
                button.backgroundColor = AMTheme.primaryColor
                button.setTitle(title, for: .normal)
                button.setTitleColor(.white, for: .normal)
                typeView = button
            } else {
                typeView = UIView()
            }
            
        }
        
        typeView.layer.cornerRadius = 5
        typeView.layer.borderWidth = 0.5
        
        cell.contentView.addSubviews([titleLabel, typeView])
        
        let safeArea = cell.contentView.safeAreaLayoutGuide
        
        titleLabel.anchor(topAnchor: safeArea.topAnchor, rightAnchor: typeView.leftAnchor, bottomAnchor: safeArea.bottomAnchor, leftAnchor: safeArea.leftAnchor,
                          anchorConstants: .init(top: 4, left: 4, bottom: 4, right: 4) )
        typeView.anchor(topAnchor: safeArea.topAnchor, rightAnchor: safeArea.rightAnchor, bottomAnchor: safeArea.bottomAnchor,  leftAnchor: titleLabel.rightAnchor,
                        anchorConstants: .init(top: 4, left: 4, bottom: 4, right: 4),
                        sizeConstants: .init(width: 120, height: 0))
        
        return cell
    }
    
    override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 44
    }
    
    override func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 30
    }
}
