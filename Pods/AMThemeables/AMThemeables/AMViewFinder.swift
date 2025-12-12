//
//  AMViewFinder.swift
//  AMThemeableViews
//
//  Created by Andrew Mascolo on 7/27/18.
//  Copyright © 2018 Andrew Mascolo. All rights reserved.
//

import UIKit

extension UIView {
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
        if let cell = self.tableViewCell {
            if let tableView = cell.tableView {
                return tableView.indexPath(for: cell)
            }
        }
        return nil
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
        if let cell = self.collectionViewCell {
            if let collectionView = cell.collectionView {
                return collectionView.indexPath(for: cell)
            }
        }
        return nil
    }
    
}

// Given a responder, find its view controller
// Used to present popovers from controls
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
        guard let root = UIApplication.shared.keyWindow?.rootViewController else { return false }
        return root.childViewControllersRecursive.contains(self)
    }
}
