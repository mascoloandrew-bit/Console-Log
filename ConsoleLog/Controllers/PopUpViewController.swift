//
//  PopUpViewController.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 11/9/17.
//  Copyright © 2017 PennDOT. All rights reserved.
//

import UIKit

class ListObject: NSObject {
	var sectionName: String = ""
	var items:[ListItem] = []
	
	init(sectionName: String, items:[ListItem]) {
		super.init()
		self.sectionName = sectionName
		self.items = items
	}
}

class ListItem: NSObject {
	var itemValue: NSObject
	var itemDescription: String
	var itemSubtitle: String?
	var action: Selector?
	
	init(itemDescription: String, itemSubtitle: String? = nil, action: Selector? = nil ) {
		self.itemValue = UUID().uuidString as NSObject
		self.itemDescription = itemDescription
		self.itemSubtitle = itemSubtitle
		self.action = action
	}
	
	init(itemValue: NSObject, itemDescription: String, itemSubtitle: String? = nil, action: Selector? = nil ) {
		self.itemValue = itemValue
		self.itemDescription = itemDescription
		self.itemSubtitle = itemSubtitle
		self.action = action
	}
	
	init(itemValue: NSNumber, itemDescription: String, itemSubtitle: String? = nil, action: Selector? = nil ) {
		self.itemValue = itemValue
		self.itemDescription = itemDescription
		self.itemSubtitle = itemSubtitle
		self.action = action
	}
	
	init(itemValue: String, itemDescription: String, itemSubtitle: String? = nil, action: Selector? = nil ) {
		self.itemValue = itemValue as NSObject
		self.itemDescription = itemDescription
		self.itemSubtitle = itemSubtitle
		self.action = action
	}
}

@objc protocol ListBoxDelegate: AnyObject {
	@objc optional func selectionMade(_ sender: ListBox, selectedValue: NSObject)
	@objc optional func selectionsMade(_ sender: ListBox, selectedValues: [NSObject])
}

class ListBoxView: FieldControl, ListBoxDelegate, UIPopoverPresentationControllerDelegate {
	public weak var delegate: ListBoxDelegate?
	
	public var itemType: String = "Item"
	public var itemLabel : UILabel!
	public var dropdownIndicator: UIImageView!
	private var itemTap : UITapGestureRecognizer?
	public var navLabelLeft : String? = "Clear"
	public var navLabelRight : String? = "Done"
	public var allowMultiSelect = false
	public var textColor: UIColor = .label
	
	//Used to pad itemlabel on dropdowns
	public var labelPadding = UIEdgeInsets.init(top: 0, left: 5, bottom: 0, right: 5)
	
	//Used to pad image on dropdowns
	public var imagePadding = UIEdgeInsets.init(top: 0, left: 8, bottom: 0, right: 8)
	public var popoverArrowDirection = UIPopoverArrowDirection.any
	public var preferredPopoverWidth: CGFloat?
	public var preferredPopoverHeight: CGFloat?
	public var preferredPopoverSize: CGSize? {
		didSet {
			preferredPopoverWidth = preferredPopoverSize?.width
			preferredPopoverHeight = preferredPopoverSize?.height
		}
	}
	
	public var listObjects: [ListObject]?
	public var items: [ListItem] = []
	public var selectedItems: [ListItem] = [] { didSet { renderLabel() } }
	
	public let listBox = ListBox()
	
	override open func loadView() {
		super.loadView()
		
		borderStyle = .roundedRect
		tintColor = .blue
		
		itemTap = UITapGestureRecognizer(target: self, action: #selector(itemTapped))
		if let it = itemTap { addGestureRecognizer(it) }
		
		let fontSize: CGFloat = 17
		itemLabel = UILabel()
		itemLabel.font = UIFont.systemFont(ofSize: fontSize)
		itemLabel.text = "Select \(itemType)"
		itemLabel.textColor = textColor
		
		addSubview(itemLabel)
		
		dropdownIndicator = UIImageView(image: #imageLiteral(resourceName: "downArrow").withTintColor(.white).resizeImage(.init(width: 28, height: 28)))
		dropdownIndicator.contentMode = UIView.ContentMode.center
		addSubview(dropdownIndicator)
		
		tintColorDidChange()
	}
	
	override func layoutSubviews() {
		super.layoutSubviews()
		guard let itemLabel = itemLabel else { return }
		guard let dropdownIndicator = dropdownIndicator else { return }
		
		let frameSize = self.frame.size
		
		let xOffset:CGFloat = 3
		
		let imageWidth = dropdownIndicator.image?.size.width ?? 0
		let labelWidth = frameSize.width - imageWidth - imagePadding.left - imagePadding.right
		let imageOffset = frameSize.width - imageWidth - imagePadding.right
		
		itemLabel.frame = CGRect(x: xOffset, y: xOffset, width: labelWidth, height: frameSize.height - xOffset * 2)
		itemLabel.insetByRect(labelPadding)
		
		dropdownIndicator.frame = CGRect(x: imageOffset, y: xOffset, width: imageWidth, height: frameSize.height - xOffset * 2)
	}
	
	func renderLabel() {
		if selectedItems.count > 0 {
			itemLabel?.text = selectedItems.map({$0.itemDescription}).joined(separator: ", ")
		} else {
			itemLabel?.text = "Select \(itemType)"
		}
	}
	
	@objc public func itemTapped() {
		guard let presentingViewController = self.firstRespondingViewController
		else { return }
		
		presentingViewController.view.endEditing(true)
		
		listBox.delegate = self
		listBox.allowMultiSelect = allowMultiSelect
		listBox.listObjects = listObjects
		listBox.selectedItems = selectedItems
		listBox.items = items
		
		let nav = UINavigationController(rootViewController: listBox)
		
		var headerHeight:CGFloat = 0
		var totalItems:CGFloat = 0
		
		if let objects = listObjects {
			headerHeight = 44
			totalItems = CGFloat(objects.count + objects.compactMap({$0.items.count}).reduce(0, +))
		} else {
			totalItems = CGFloat(items.count)
		}
		
		nav.preferredContentSize = CGSize(width: preferredPopoverWidth ?? 200, height: preferredPopoverHeight ?? (44 * totalItems + headerHeight))
		
		nav.modalPresentationStyle = .popover
		
		if navLabelLeft != nil {
			listBox.navigationItem.leftBarButtonItem = UIBarButtonItem(title: navLabelLeft, style: .plain, target: self, action: #selector(clearPicker(_:)))
		}
		
		if navLabelRight != nil {
			listBox.navigationItem.rightBarButtonItem = UIBarButtonItem(title: navLabelRight, style: .done, target: self, action: #selector(dismissPicker(_:)))
		}
		
		presentingViewController.present(nav, animated: true, completion: nil)
		
		let presentationController = nav.popoverPresentationController
		presentationController?.delegate = self
		presentationController?.sourceView = superview ?? self
		presentationController?.sourceRect = self.frame
		presentationController?.permittedArrowDirections = popoverArrowDirection
	}
	
	func selectionMade(_ sender: ListBox, selectedValue: NSObject) {
		itemLabel.text = items.first(where: {$0.itemValue == selectedValue})?.itemDescription
		delegate?.selectionMade?(sender, selectedValue: selectedValue)
	}
	
	func selectionsMade(_ sender: ListBox, selectedValues: [NSObject]) {
		itemLabel.text = (selectedValues as? [ListItem])?.map({$0.itemDescription}).joined(separator: ", ")
		delegate?.selectionsMade?(sender, selectedValues: selectedValues)
	}
	
	@objc internal func dismissPicker(_ sender: UIBarButtonItem) {
		dismissPicker()
	}
	
	public func dismissPicker() {
		guard let viewController = self.firstRespondingViewController else { return }
		viewController.dismiss(animated: true, completion: nil)
		editingDidEnd()
	}
	
	@objc internal func clearPicker(_ sender: UIBarButtonItem) {
		clearPicker()
	}
	
	// Made this public
	public func clearPicker() {
		listBox.selectedItems = []
		listBox.tableView?.reloadData()
	}
	
	internal func editingDidEnd() {
		sendActions(for: .editingDidEnd)
		listBox.viewWillDisappear(true)
	}
}

class ListBox: UITableViewController {
	
	weak var delegate: ListBoxDelegate?
	var listObjects: [ListObject]?
	var items: [ListItem] = []
	var selectedItems: [ListItem] = []
	var allowMultiSelect = false
	
	static func instance(_ items: [ListItem], delegate: ListBoxDelegate? = nil) -> ListBox {
		let listBox = ListBox()
		listBox.items = items
		listBox.delegate = delegate
		return listBox
	}
	
	static func instance(_ items: [ListObject], delegate: ListBoxDelegate? = nil) -> ListBox {
		let listBox = ListBox()
		listBox.listObjects = items
		listBox.delegate = delegate
		return listBox
	}
	
	deinit {
		print("\(String(describing: self)) is free")
	}
	
	override func viewDidLoad() {
		tableView.tableFooterView = UIView(frame: .zero)
		tableView.bounces = false
		tableView.separatorInset = .zero
		tableView.sectionHeaderTopPadding = 0
		tableView.sectionFooterHeight = 0
		tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
		super.viewDidLoad()
	}
	
	func adaptivePresentationStyle(for controller: UIPresentationController, traitCollection: UITraitCollection) -> UIModalPresentationStyle {
		return UIModalPresentationStyle.none
	}
	
	override func viewWillDisappear(_ animated: Bool) {
		super.viewWillDisappear(animated)
		
		dismiss(animated: true, completion: nil)
		delegate?.selectionsMade?(self, selectedValues: selectedItems)
	}
}

extension ListBox {
	override func numberOfSections(in tableView: UITableView) -> Int {
		return listObjects?.count ?? 1
	}
	
	override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		guard let objects = listObjects, section < objects.count else { return items.count }
		return objects[section].items.count
	}
	
	override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
		return 44
	}
	
	override func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
		guard listObjects != nil else { return 0 }
		return 44
	}
	
	override func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
		let label = UILabel(frame: .zero)
		label.backgroundColor = UIColor(red: 0, green: 0, blue: 0.5, alpha: 1)
		label.autoresizingMask = [.flexibleWidth, .flexibleHeight]
		
		guard let objects = listObjects else { return nil }
		guard section < objects.count else { return nil }
		let name = objects[section].sectionName
		
		label.text = name
		label.textColor = .white
		label.textAlignment = .center
		label.font = UIFont.boldSystemFont(ofSize: 20)
		label.adjustsFontSizeToFitWidth = true
		
		return label
	}
	
	override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		let cell = UITableViewCell(style: UITableViewCell.CellStyle.subtitle, reuseIdentifier: "cell")
		let section = indexPath.section
		let row = indexPath.row
		
		var allItems: [ListItem] = items
		
		if let objects = listObjects, section < objects.count {
			allItems = objects[section].items
		}
		
		guard row < allItems.count else { return cell }
		
		let item = allItems[row]
		cell.textLabel?.text = item.itemDescription
		cell.detailTextLabel?.text = item.itemSubtitle
		cell.accessoryType = selectedItems.contains(where: {$0.itemValue == item.itemValue}) ? .checkmark : .none
		
		return cell
	}
	
	override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
		let section = indexPath.section
		let row = indexPath.row
		
		var allItems: [ListItem] = items
		
		if let objects = listObjects, section < objects.count {
			allItems = objects[section].items
		}
		
		guard row < allItems.count else { return }
		let item = allItems[row]
		
		if allowMultiSelect == true {
			if let index = selectedItems.firstIndex(where: {$0.itemValue == item.itemValue}) {
				selectedItems.remove(at: index)
			} else {
				selectedItems.append(item)
			}
			tableView.reloadData()
		} else {
			selectedItems = [item]
			dismiss(animated: true, completion: {
				[weak self] in
				guard let me = self else { return }
				me.tableView.reloadData()
				me.delegate?.selectionMade?(me, selectedValue: item.itemValue)
			})
		}
	}
}
