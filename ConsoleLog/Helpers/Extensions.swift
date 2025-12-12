//
//  Extensions.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 6/9/19.
//  Copyright © 2019 PennDOT. All rights reserved.
//

import Foundation
import UIKit
import CoreData


extension UILabel {
	func insetByRect(_ rect: UIEdgeInsets) {
		self.frame = self.frame.insetBy(dx: (rect.left + rect.right) / 2, dy: (rect.top + rect.bottom) / 2)
	}
}

extension UIImage {
	func orientation(_ orient: UIImage.Orientation) -> UIImage {
		guard let image = self.cgImage else { return UIImage.init() }
		return UIImage.init(cgImage: image, scale: self.scale, orientation: orient)
	}
	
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
	
	func resizeImage(_ targetSize: CGSize) -> UIImage {
		let size = self.size
		
		let widthRatio  = targetSize.width  / size.width
		let heightRatio = targetSize.height / size.height
		
		// Figure out what our orientation is, and use that to form the rectangle
		var newSize: CGSize
		if(widthRatio > heightRatio) {
			newSize = CGSize(width: size.width * heightRatio, height: size.height * heightRatio)
		} else {
			newSize = CGSize(width: size.width * widthRatio,  height: size.height * widthRatio)
		}
		
		// This is the rect that we've calculated out and this is what is actually used below
		let rect = CGRect(x: 0, y: 0, width: newSize.width, height: newSize.height)
		
		// Actually do the resizing to the rect using the ImageContext stuff
		UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
		self.draw(in: rect)
		guard let newImage = UIGraphicsGetImageFromCurrentImageContext() else { return self}
		UIGraphicsEndImageContext()
		
		return newImage
	}
}



extension UIResponder {
	public var firstRespondingViewController: UIViewController? {
		if let vc = self as? UIViewController { return vc }
		if let next = self.next { return next.firstRespondingViewController }
		return nil
	}
}

extension UIViewController {
	public var childViewControllersRecursive: [UIViewController] {
		var result = [self]
		for child in children {
			result.append(contentsOf: child.childViewControllersRecursive)
		}
		return result
	}
	
	public var isAttachedToKeyWindow: Bool {
		guard let root = SceneDelegate.sharedDelegate.keyWindow?.rootViewController else { return false }
		return root.childViewControllersRecursive.contains(self)
	}
}

extension UIView {
	func addSubviewIfDoesNotExist(_ view: UIView?) {
		guard let view = view else { return }
		guard !self.subviews.contains(view) else { return }
		self.addSubview(view)
	}
	
	func addSubviewIfDoesNotExist(_ view: UIView?, withTag tag : Int) {
		guard let view = view else { return }
		if  let _ = self.viewWithTag(tag){
			return
		}
		self.addSubview(view)
	}
	
	func addSubviews(_ views: [UIView?]) {
		views.forEach({
			view in
			self.addSubviewIfDoesNotExist(view)
		})
	}
	
	public var v_Width: CGFloat {
		return self.frame.size.width
	}
	
	public var v_Height: CGFloat {
		return self.frame.size.height
	}
	
	public var v_OriginX: CGFloat {
		return self.frame.origin.x
	}
	
	public var v_OriginY: CGFloat {
		return self.frame.origin.y
	}
	
	public var tableViewCell: UITableViewCell? {
		var current = self.superview
		while current != nil {
			if let current = current as? UITableViewCell { return current }
			current = current?.superview
		}
		return nil
	}
	
	public var tableView: UITableView? {
		var current = self.superview
		while current != nil {
			if let current = current as? UITableView { return current }
			current = current?.superview
		}
		return nil
	}
	
	public var tableViewIndexPath: IndexPath? {
		guard let cell = self.tableViewCell, let tableView = cell.tableView else { return nil }
		return tableView.indexPath(for: cell)
	}
	
	
	//MARK: - CollectionView Helpers
	
	public var collectionViewCell:UICollectionViewCell? {
		var current = self.superview
		while (current != nil) {
			if let current = current as? UICollectionViewCell { return current }
			current = current?.superview
		}
		return nil
	}
	
	public var collectionView: UICollectionView? {
		var current = self.superview
		while (current != nil) {
			if let current = current as? UICollectionView { return current }
			current = current?.superview
		}
		return nil
	}
	
	public var collectionViewIndexPath: IndexPath? {
		guard let cell = self.collectionViewCell, let collectionView = cell.collectionView else { return nil }
		return collectionView.indexPath(for: cell)
	}
}

extension NSManagedObjectContext {
	func deleteAll(_ entityName: String) throws -> Int {
		let objects = try findAll(entityName)
		for object in objects {
			delete(object)
		}
		return objects.count
	}
	
	func deleteAll(_ entityName: String, predicate: NSPredicate) throws -> Int {
		let objects = try findAll(entityName, predicate: predicate)
		for object in objects {
			delete(object)
		}
		return objects.count
	}
	
	func findAll(_ entityName: String) throws -> [NSManagedObject] {
		let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: entityName)
		return try fetch(fetchRequest)
	}
	
	func findAll(_ entityName: String, predicate: NSPredicate) throws -> [NSManagedObject] {
		let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: entityName)
		fetchRequest.predicate = predicate
		return try fetch(fetchRequest)
	}
	
	func findAll(_ entityName: String, sort: NSSortDescriptor, predicate: NSPredicate) throws -> [NSManagedObject] {
		let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: entityName)
		fetchRequest.sortDescriptors = [sort]
		fetchRequest.predicate = predicate
		return try fetch(fetchRequest)
	}
}

extension Sequence {
	func sorted<T: Comparable>(by keyPath: KeyPath<Element, T>) -> [Element] {
		return sorted { a, b in
			return a[keyPath: keyPath] < b[keyPath: keyPath]
		}
	}
}

extension Array where Element: Equatable {
	func asList() -> [ListItem] {
		return self.compactMap({ value -> ListItem? in
			guard let val = value as? NSObject else { return nil }
			return ListItem(itemValue: val, itemDescription: val.description)
		})
	}
}
