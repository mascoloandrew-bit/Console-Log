////
////  AMDropDown.swift
////  PennySaver
////
////  Created by Andrew Mascolo on 7/28/18.
////  Copyright © 2018 Andrew Mascolo. All rights reserved.
////
//
//import Foundation
//import UIKit
//
//public struct ListObject {
//    var sectionName: String
//    var items:[ListItem]
//}
//
//public struct ListItem {
//    public var itemValue: NSObject
//    public var itemDescription: String
//    public var itemSubtitle: String?
//    public var accessoryView: UIView?
//
//    public init(itemValue: NSObject, itemDescription: String, itemSubtitle: String? = nil, accessoryView: UIView? = nil) {
//        self.itemValue = itemValue
//        self.itemDescription = itemDescription
//        self.itemSubtitle = itemSubtitle
//        self.accessoryView = accessoryView
//    }
//
//    // Added auto-boxing initializers
//
//    public init(itemValue: NSNumber, itemDescription: String, itemSubtitle: String? = nil, accessoryView: UIView? = nil) {
//        self.itemValue = itemValue
//        self.itemDescription = itemDescription
//        self.itemSubtitle = itemSubtitle
//        self.accessoryView = accessoryView
//    }
//
//    public init(itemValue: String, itemDescription: String, itemSubtitle: String? = nil, accessoryView: UIView? = nil) {
//        self.itemValue = itemValue as NSString
//        self.itemDescription = itemDescription
//        self.itemSubtitle = itemSubtitle
//        self.accessoryView = accessoryView
//    }
//
//}
//
//@objc public protocol AMDropDownDatasource: NSObjectProtocol {
//    @objc optional func dismissUponSelection() -> Bool
//    @objc optional func showCustomAccessoryOnSelection() -> Bool
//    @objc optional func pinSearchBarToTop() -> Bool
//    @objc optional func backGroundColorForHeader(in section: Int) -> UIColor?
//    @objc optional func textColorForHeader(in section: Int) -> UIColor?
//}
//
//@objc public protocol AMDropDownDelegate : NSObjectProtocol {
//    @objc optional func shouldAllowSelection(_ listbox: AMDropDownView, indexPath: IndexPath) -> Bool
//    @objc optional func selectionChanged(_ listbox: AMDropDownView)
//    func selectionFinished(_ listbox: AMDropDownView)
//}
//
//public enum MultiSelectLabelFormats {
//    case total
//    case values
//}
//
//open class AMDropDownView: AMFieldControl, UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate, UIPopoverPresentationControllerDelegate {
//    public weak var dataSource: AMDropDownDatasource?
//    public weak var delegate: AMDropDownDelegate?
//
//    static let rectBorderWidth: CGFloat = 2
//    static let bezelBorderWidth: CGFloat = 4
//
//    public var objects : [ListObject] = [] { didSet { renderItemLabel() }}
//    public var defaultValues: [NSObject] = []
//    public var selectedMultipleValues: [NSObject?] = [] { didSet { renderItemLabel() }}
//
//    public var itemLabel : UILabel!
//    public var dropdownIndicator: UIImageView!
//    public var currentTableView: UITableView?
//
//    public var navLabelLeft : String? = "Clear"
//    public var navLabelRight : String? = "Done"
//    public var titlePrefix : String = "Select "
//    public var searchBar : UISearchBar?
//
//    public var textColor: UIColor = UIColor.black
//    public var textFont: UIFont? { didSet { itemLabel.font = textFont; renderItemLabel() }}
//    public var cellStyle: UITableViewCell.CellStyle = .value1
//    public var dropDownIndicatorAssetName: String = "arrow-down"
//
//    // Format when using MultiSelect
//    public var multiSelectLabelFormat: MultiSelectLabelFormats = .total
//    public var multiSelectLabelStr = "Multiple Selections: "
//    public var maxSelectAmount = -1
//    private var itemTap : UITapGestureRecognizer?
//
//    //Used to pad itemlabel on dropdowns
//    public var labelPadding = UIEdgeInsets.init(top: 0, left: 5, bottom: 0, right: 5)
//
//    //Used to pad image on dropdowns
//    public var imagePadding = UIEdgeInsets.init(top: 0, left: 8, bottom: 0, right: 8)
//
//    // Filtering
//    public var showSearchField: Bool = false
//    public var searchHeight: CGFloat = 64
//    public var filteredObjects: [ListObject] = []
//
//    // Title-style
//    public var titled: Bool = false
//    public var itemType: String = "Item"
//
//    public var searchedString = ""
//    public var allowDismissal = true
//
//    public var popoverArrowDirection = UIPopoverArrowDirection.any
//    public var preferredPopoverWidth: CGFloat?
//    public var preferredPopoverHeight: CGFloat?
//    public var preferredPopoverSize: CGSize? {
//        didSet {
//            preferredPopoverWidth = preferredPopoverSize?.width
//            preferredPopoverHeight = preferredPopoverSize?.height
//        }
//    }
//
//    override open var isEnabled: Bool { didSet { renderItemLabel() }}
//
//    override open func loadView() {
//        super.loadView()
//
//        borderStyle = .roundedRect
//        tintColor = .blue
//
//        itemTap = UITapGestureRecognizer(target: self, action: #selector(AMDropDownView.itemTapped))
//        if let it = itemTap { addGestureRecognizer(it) }
//
//        let fontSize: CGFloat = 17
//        itemLabel = UILabel()
//        itemLabel.font = textFont ?? UIFont(name: "HelveticaNeue-Bold", size: fontSize) ?? UIFont.systemFont(ofSize: fontSize)
//        addSubview(itemLabel)
//
//        dropdownIndicator = UIImageView(image: nil)
//        dropdownIndicator.contentMode = UIView.ContentMode.center
//        addSubview(dropdownIndicator)
//
//        tintColorDidChange()
//    }
//
//    override open func layoutSubviews() {
//        super.layoutSubviews()
//
//        guard let itemLabel = itemLabel else { return }
//        guard let dropdownIndicator = dropdownIndicator else { return }
//
//        renderItemLabel()
//        let frameSize = self.frame.size
//        let (_, borderWidth, cornerRadius) = getBorderInfo()
//        let xOffset = borderWidth > cornerRadius ? borderWidth : cornerRadius
//
//        let imageWidth = dropdownIndicator.image?.size.width ?? 0
//        let labelWidth = frameSize.width - imageWidth - imagePadding.left - imagePadding.right
//        let imageOffset = frameSize.width - imageWidth - imagePadding.right
//
//        itemLabel.frame = CGRect(x: xOffset, y: xOffset, width: labelWidth, height: frameSize.height - xOffset * 2)
//        itemLabel.insetByRect(labelPadding)
//
//        dropdownIndicator.frame = CGRect(x: imageOffset, y: xOffset, width: imageWidth, height: frameSize.height - xOffset * 2)
//
//        currentTableView?.allowsMultipleSelection = true
//        currentTableView?.separatorInset = UIEdgeInsets.zero
//    }
//
//    open override func tintColorDidChange() {
//        super.tintColorDidChange()
//
//        borderColor = tintColor
//        renderBorder()
//
//        if let image = UIImage(named: dropDownIndicatorAssetName, in: Bundle.main, compatibleWith: nil) {
//            dropdownIndicator?.image = image.tintedImageWithColor(tintColor)
//        }
//    }
//}
//
//extension AMDropDownView {
//
//    public func renderItemLabel() {
//
//        let temporaryValues = selectedMultipleValues
//
//        let nTextColor = isEnabled ? textColor : .lightGray
//
//        if temporaryValues.count == 0 {
//            if titled {
//                itemLabel.text = itemType
//            } else {
//                itemLabel.text = ""
//            }
//            itemLabel.textColor = nTextColor
//        }
//
//        if temporaryValues.count > 1 {
//            switch multiSelectLabelFormat {
//            case .total:
//                itemLabel.text = "\(multiSelectLabelStr)\(temporaryValues.count)"
//                break
//
//            case .values:
//                itemLabel.text = multiSelectLabelStr + temporaryValues.map({"\($0 ?? NSNull())"}).sorted().joined(separator: ", ")
//                break
//            }
//            itemLabel.textColor = nTextColor
//        }
//
//        dropdownIndicator.isHidden = !shouldShowList
//    }
//
//    internal func getBorderInfo() -> (CGColor, CGFloat, CGFloat) {
//        return (layer.borderColor ?? tintColor.cgColor, layer.borderWidth, layer.cornerRadius)
//    }
//
//    internal func renderBorder() {
//        let (borderColor, borderWidth, cornerRadius) = getBorderInfo()
//
//        layer.borderColor = borderColor
//        layer.borderWidth = borderWidth
//        layer.cornerRadius = cornerRadius
//    }
//
//    var shouldShowList: Bool {
//        return isEnabled && objects.count > 0
//    }
//
//    // MARK: - List picker
//
//    @objc public func itemTapped() {
//        if !shouldShowList { return }
//
//        if let presentingViewController = self.firstRespondingViewController {
//            presentingViewController.view.endEditing(true)
//
//            let vc = UIViewController()
//            let nav = UINavigationController(rootViewController: vc)
//            let tv = UITableView()
//            let presentingView = superview ?? self
//            let preferredPopoverWidth = self.preferredPopoverWidth ?? max(frame.size.width, 320)
//
//            selectedMultipleValues = defaultValues
//            filteredObjects = objects
//
//            tv.dataSource = self
//            tv.delegate = self
//            tv.frame = vc.view.frame
//            tv.autoresizingMask = [.flexibleWidth, .flexibleHeight]
//            tv.sectionHeaderHeight = 0
//            tv.sectionFooterHeight = 0
//            currentTableView = tv
//
//            if showSearchField {
//                searchBar = UISearchBar(frame: CGRect(x: 0, y: 0, width: preferredPopoverWidth, height: searchHeight))
//                searchBar?.delegate = self
//
//                if let sb = searchBar, dataSource?.pinSearchBarToTop?() ?? false {
//                    vc.view.addSubview(sb)
//                }
//            }
//
//            vc.view.addSubview(tv)
//            vc.title = titlePrefix + itemType
//
//            if navLabelLeft != nil {
//                vc.navigationItem.leftBarButtonItem = UIBarButtonItem(title: navLabelLeft, style: .plain, target: self, action: #selector(AMDropDownView.clearPicker(_:)))
//            }
//
//            if navLabelRight != nil {
//                vc.navigationItem.rightBarButtonItem = UIBarButtonItem(title: navLabelRight, style: .done, target: self, action: #selector(AMDropDownView.dismissPicker(_:)))
//            }
//
//            let headerHeight = tv.tableHeaderView?.frame.size.height ?? 0
//            nav.preferredContentSize = CGSize(width: preferredPopoverWidth, height: preferredPopoverHeight ?? (44 * CGFloat(objects.compactMap({$0.items}).count) + headerHeight))
//            nav.modalPresentationStyle = .popover
//
//            presentingViewController.present(nav, animated: true, completion: nil)
//            if let presentationController = nav.popoverPresentationController {
//                editingDidBegin()
//                presentationController.delegate = self
//                presentationController.sourceView = presentingView
//                presentationController.sourceRect = self.frame
//                presentationController.permittedArrowDirections = popoverArrowDirection
//            }
//        }
//    }
//
//    @objc internal func dismissPicker(_ sender: UIBarButtonItem) {
//        dismissPicker()
//    }
//
//    public func dismissPicker() {
//        guard let viewController = self.firstRespondingViewController else { return }
//        viewController.dismiss(animated: true, completion: nil)
//        editingDidEnd()
//    }
//
//    @objc internal func clearPicker(_ sender: UIBarButtonItem) {
//        clearPicker()
//    }
//
//    // Made this public
//    public func clearPicker() {
//        guard selectedMultipleValues.count > 0 else { return }
//        clearAll()
//    }
//
//    func clearAll() {
//        selectedMultipleValues = []
//        if let viewController = self.firstRespondingViewController {
//            viewController.dismiss(animated: true, completion: nil)
//            editingDidEnd()
//        }
//        selectionDidUpdate()
//    }
//
//    public func numberOfSections(in tableView: UITableView) -> Int {
//        return filteredObjects.count
//    }
//
//    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        guard section < filteredObjects.count else { return 0 }
//        let items = filteredObjects[section].items
//        return items.count
//    }
//
//    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
//        let pinToTop = dataSource?.pinSearchBarToTop?() ?? false
//        return pinToTop ? searchHeight : 0
//    }
//
//    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
//        guard section < filteredObjects.count else { return nil }
//
//        let sectionName = filteredObjects[section].sectionName
//        let headerView = tableView.viewWithTag(section + 1000) as? UILabel ?? UILabel()
//
//        headerView.tag = section + 1000
//        headerView.text = sectionName
//        headerView.textAlignment = .center
//        headerView.backgroundColor = dataSource?.backGroundColorForHeader?(in: section) ?? .lightGray
//        headerView.textColor = dataSource?.textColorForHeader?(in: section) ?? .black
//
//        return headerView
//    }
//
//    public func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
//        return 44
//    }
//
//    /// Source: http://stackoverflow.com/questions/36878212/ios-swift-issues-with-uitableviewcell-height
//    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
//        return UITableView.automaticDimension
//    }
//
//    open func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        var cell: UITableViewCell! = tableView.dequeueReusableCell(withIdentifier: "Cell")
//        if cell == nil { cell = UITableViewCell(style: cellStyle, reuseIdentifier: "Cell") }
//
//        let enabled = delegate?.shouldAllowSelection?(self, indexPath: indexPath) ?? true
//        let section = indexPath.section
//        let row = indexPath.row
//
//        guard section < filteredObjects.count else { return cell }
//        let object = filteredObjects[section]
//
//        guard row < object.items.count else { return cell }
//        let item = object.items[indexPath.row]
//
//        if let label = cell.textLabel {
//            label.adjustsFontSizeToFitWidth = true
//            label.numberOfLines = 0
//
//            if searchedString != "" {
//                label.attributedText = item.itemDescription.highLightText(from: searchedString)
//            } else {
//                label.attributedText = nil
//                label.text = item.itemDescription
//            }
//            label.textColor = enabled ? UIColor.black : UIColor.gray
//        }
//
//        if let detailLabel = cell.detailTextLabel { detailLabel.text = item.itemSubtitle }
//
//        if dataSource?.showCustomAccessoryOnSelection?() ?? false {
//            if let index = selectedMultipleValues.firstIndex(of: item.itemValue) {
//                if let accView = item.accessoryView {
//                    cell.accessoryView = accView
//                } else {
//                    cell.accessoryType = (selectedMultipleValues[index] == item.itemValue) ? .checkmark : .none
//                }
//            }
//        } else {
//            if let accView = item.accessoryView {
//                cell.accessoryView = accView
//            }
//        }
//        cell.selectionStyle = .none
//
//        cell.imageView?.contentMode = .scaleAspectFill
//
//        return cell!
//    }
//
//    public func tableView(_ tableView: UITableView, willSelectRowAt indexPath: IndexPath) -> IndexPath? {
//        let enabled = delegate?.shouldAllowSelection?(self, indexPath: indexPath) ?? true
//        return enabled ? indexPath : nil
//    }
//
//    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        let section = indexPath.section
//        let row = indexPath.row
//
//        guard section < filteredObjects.count else { return }
//        let object = filteredObjects[section]
//
//        guard row < object.items.count else { return }
//        let item = object.items[indexPath.row]
//
//        if maxSelectAmount > -1 {
//            let doesExist = selectedMultipleValues.contains(where: { (args)-> Bool in return args == item.itemValue})
//            self.isEnabled = maxSelectAmount > 0 || doesExist
//            guard (selectedMultipleValues.count < maxSelectAmount ) || doesExist else { hasError = true; return }
//        }
//
//        if let index = selectedMultipleValues.firstIndex(of: item.itemValue) {
//            selectedMultipleValues.remove(at: index)
//        } else {
//            selectedMultipleValues.append(item.itemValue)
//        }
//
//        selectionDidUpdate()
//
//        if (maxSelectAmount == 1) && dataSource?.dismissUponSelection?() ?? false,
//            let viewController = self.firstRespondingViewController {
//            viewController.dismiss(animated: true, completion: nil)
//            editingDidEnd()
//        }
//    }
//
//    // MARK: - Search
//
//    public func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
//        if searchText.count > 0 {
//            // this makes it easier to find things by character rather than by Ascii value
//            let searchCleaned = searchText.lowercased()
//            searchedString = searchCleaned
//
//            filteredObjects = objects.filter({
//                $0.items.contains(where: {
//                    $0.itemDescription.lowercased().contains(searchCleaned)
//                })
//            })
//        } else {
//            searchedString = ""
//            filteredObjects = objects
//        }
//        currentTableView?.reloadData()
//    }
//
//    // MARK: - Control events
//
//    internal func editingDidBegin() {
//        sendActions(for: .editingDidBegin)
//    }
//
//    internal func selectionDidUpdate() {
//        if let currentTableView = currentTableView {
//            currentTableView.reloadData() // Fix checkmarks
//        }
//        sendActions(for: .valueChanged)
//    }
//
//    internal func editingDidEnd() {
//        sendActions(for: .editingDidEnd)
//        currentTableView = nil
//        delegate?.selectionFinished(self)
//    }
//
//    public func popoverPresentationControllerShouldDismissPopover(_ popoverPresentationController: UIPopoverPresentationController) -> Bool {
//        return allowDismissal
//    }
//
//    public func popoverPresentationControllerDidDismissPopover(_ popoverPresentationController: UIPopoverPresentationController) {
//        editingDidEnd()
//    }
//
//    public func scrollViewDidScroll(_ scrollView: UIScrollView) {
//        guard let searchBar = searchBar else { return }
//        var rect = searchBar.frame
//        rect.origin.y = min(0, scrollView.contentOffset.y)
//        searchBar.frame = rect
//    }
//
//}
