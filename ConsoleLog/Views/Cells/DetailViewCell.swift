//
//  DetailViewCell.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 2/26/20.
//

import Foundation
import UIKit

class DetailViewCell: UITableViewCell {
    let label = UILabel()
    let packagingView = UIImageView()
    var game: Game? {
        didSet {
            label.text = game?.name
            packagingView.image = getPackagingImage()
			setTextColor()
        }
    }
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style:style, reuseIdentifier:reuseIdentifier)
        setup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    func setup() {
        addViews()
		setTextColor()
    }
	
	func setTextColor() {
		label.textColor = game?.owned == true ? AppDelegate.shared.primaryColor : UIColor.red
	}
	
    func addViews() {
        contentView.addSubviews([label, packagingView])
        label.anchor(topAnchor: contentView.topAnchor, rightAnchor: nil, bottomAnchor: contentView.bottomAnchor, leftAnchor: contentView.leftAnchor, anchorConstants: .init(top: 0, left: 8, bottom: 0, right: 0), sizeConstants: .init(width: 0, height: 44))
        packagingView.anchor(topAnchor: nil, rightAnchor: contentView.rightAnchor, bottomAnchor: nil, leftAnchor: label.rightAnchor, anchorConstants: .init(top: 0, left: 0, bottom: 0, right: 8), sizeConstants: .init(width: 28, height: 28))
        packagingView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor).isActive = true
    }
    
    func getPackagingImage() -> UIImage? {
        switch game?.packaging {
        case "Loose": return nil
        case "Box", "Boxed": return #imageLiteral(resourceName: "boxedIcon")
        case "Digital", "Downloaded": return #imageLiteral(resourceName: "downloadedIcon").tintedImageWithColor(.white)
        case "Damaged": return #imageLiteral(resourceName: "removeIcon")
        default: return nil
        }
    }
}
