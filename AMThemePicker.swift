////
////  AMThemePicker.swift
////  AMThemeableViews
////
////  Created by Andrew Mascolo on 7/21/18.
////  Copyright © 2018 Andrew Mascolo. All rights reserved.
////
//
//import UIKit
//
//public protocol AMColorThemeDelegate: AnyObject {
//    func colorThemeDidChange()
//}
//
//class AMColorHeaderCell: UITableViewCell {
//    @IBOutlet weak var nameLbl: UILabel!
//    @IBOutlet weak var primaryLbl: UILabel!
//    @IBOutlet weak var secondaryLbl: UILabel!
//}
//
//class AMColorCell: UITableViewCell {
//    @IBOutlet weak var nameLbl: UILabel!
//    @IBOutlet weak var primaryColorView: UIView!
//    @IBOutlet weak var darkPrimaryColorView: UIView!
//    @IBOutlet weak var lightPrimaryColorView: UIView!
//    
//    @IBOutlet weak var secondaryColorView: UIView!
//    @IBOutlet weak var darkSecondaryColorView: UIView!
//    @IBOutlet weak var lightSecondaryColorView: UIView!
//    
//    var selectedCell: Bool = false {
//        didSet {
//            nameLbl.font = selectedCell == true ? UIFont.boldSystemFont(ofSize: 17) : UIFont.systemFont(ofSize: 17)
//            self.layer.borderColor = selectedCell == true ? UIColor.green.cgColor : UIColor.clear.cgColor
//            self.layer.borderWidth = selectedCell == true ? 1 : 0
//        }
//    }
//}
//
//public class AMThemeViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
//    @IBOutlet weak var tableView: UITableView!
//    public weak var delegate: AMColorThemeDelegate?
//    private var removeCustomTheme: Bool = false
//    private var lastTheme: AMColorTheme?
//    private let checkmarkOffset: CGFloat = 30
//    private var customColorView: UIView!
//    private var nav: UINavigationController?
//    private var cPrimeColor: UIColor?
//    private var cSecondColor: UIColor?
//    private var primeView: UIView?
//    private var secondView: UIView?
//    
//    static func instance() -> AMThemeViewController {
//        let storyboard = UIStoryboard(name: "AMThemeSB", bundle: Bundle(for: AMThemeViewController.self))
//        let viewController = storyboard.instantiateViewController(withIdentifier:"AMThemePickerSB") as! AMThemeViewController
//        return viewController
//    }
//    
//    public override func viewDidLoad() {
//        super.viewDidLoad()
//        
//        title = "Theme Picker"
//        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Done", style: .done, target: self, action: #selector(AMThemeViewController.dismissThemePicker))
//        tableView.tableFooterView = UIView.init(frame: .zero)
//        tableView.bounces = false
//    }
//    
//    public override func viewWillAppear(_ animated: Bool) {
//        super.viewWillAppear(animated)
//        
//        // Save the current theme
//        lastTheme = AMColorTheme.getColorTheme()
//        tableView.reloadData()
//    }
//    
//    func addCustomColorView() {
//        customColorView = UIView.init(frame: self.view.bounds)
//        primeView = UIView.init(frame: CGRect(x: 4, y: 50, width: 80, height: 30))
//        secondView = UIView.init(frame: CGRect.zero)
//        let primeLbl = UILabel.init(frame: CGRect(x: 4, y: 50, width: 80, height: 30))
//        let secondLbl = UILabel.init(frame: CGRect.zero)
//        
//        // Identifers
//        primeView?.tag = 0
//        secondView?.tag = 1
//        
//        primeView?.addGestureRecognizer(UITapGestureRecognizer.init(target: self, action: #selector(selectColor(_:))))
//        secondView?.addGestureRecognizer(UITapGestureRecognizer.init(target: self, action: #selector(selectColor(_:))))
//        
//        primeView?.backgroundColor = AMTheme.primaryColor
//        primeLbl.text = "Primary"
//        primeLbl.textAlignment = .center
//        
//        secondView?.backgroundColor = AMTheme.secondaryColor
//        secondLbl.text = "Secondary"
//        secondLbl.textAlignment = .center
//        
//        /// LEFT STACK
//        let leftStackView = UIStackView.init(frame: CGRect(x: 4, y: 50, width: 80, height: 60))
//        leftStackView.alignment = .fill
//        leftStackView.distribution = .fillEqually
//        leftStackView.axis = .vertical
//        leftStackView.spacing = 5
//        
//        // add the views to the stackview
//        leftStackView.addArrangedSubview(primeLbl)
//        if let pv = primeView { leftStackView.addArrangedSubview(pv) }
//        
//        /// RIGHT STACK
//        let rightStackView = UIStackView.init(frame: CGRect(x: 4, y: 50, width: 80, height: 60))
//        rightStackView.alignment = .fill
//        rightStackView.distribution = .fillEqually
//        rightStackView.axis = .vertical
//        rightStackView.spacing = 5
//        
//        // add the views to the stackview
//        rightStackView.addArrangedSubview(secondLbl)
//        if let sv = secondView { rightStackView.addArrangedSubview(sv) }
//        
//        /// MAIN STACK
//        let mainStackView = UIStackView.init(frame: CGRect(x: 4, y: 50, width: self.view.bounds.width - 8, height: 120))
//        mainStackView.alignment = .fill
//        mainStackView.distribution = .fillEqually
//        mainStackView.axis = .horizontal
//        mainStackView.spacing = 5
//        
//        // add the views to the stackview
//        mainStackView.addArrangedSubview(leftStackView)
//        mainStackView.addArrangedSubview(rightStackView)
//        
//        // add the stackview to the customColorView
//        customColorView.addSubview(mainStackView)
//        
//        // Hide the view until the "custom" theme is selected
//        customColorView.isHidden = true
//        
//        view.addSubview(customColorView)
//    }
//    
//    @objc public func dismissThemePicker() {
//        if customColorView != nil,
//            customColorView.isHidden == false {
//            customColorView.isHidden = true
//            tableView.isHidden = false
//            tableView.reloadData()
//        } else {
//            dismiss(animated: true, completion: nil)
//        }
//    }
//
//    @objc func selectColor(_ sender: UIGestureRecognizer) {
//        //        guard let view = sender.view else { return }
//        //
//        //        let storyboard = UIStoryboard(name: "colorPickerSB", bundle: Bundle(for: AMColorPicker.self))
//        //        let vc = storyboard.instantiateViewController(withIdentifier:"colorPickerVC") as! ColorPickerViewController
//        //        nav = UINavigationController(rootViewController: vc)
//        //
//        //        vc.delegate = self
//        //        vc.title = "Color Picker"
//        //        let tempButton = UIButton()
//        //        tempButton.tag = view.tag
//        //        vc.sender = tempButton
//        //
//        //        vc.navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Done", style: .done, target: self, action: #selector(dismissColorPicker))
//        //        vc.currentColor = (view.tag == 0 ? AMTheme.primaryColor : AMTheme.secondaryColor)
//        //
//        //        if let nav = nav {
//        //            nav.preferredContentSize = CGSize(width: preferredContentSize.width, height: preferredContentSize.height)
//        //            nav.modalPresentationStyle = .formSheet
//        //            nav.view.layer.borderWidth = 1
//        //            nav.view.layer.cornerRadius = 10
//        //
//        //            present(nav, animated: true, completion: nil)
//        //        }
//    }
//    
//    func dismissColorPicker() {
//        nav?.dismiss(animated: true, completion: {
//            self.primeView?.backgroundColor = AMTheme.primaryColor
//            self.primeView?.setNeedsDisplay()
//            
//            self.secondView?.backgroundColor = AMTheme.secondaryColor
//            self.secondView?.setNeedsDisplay()
//        })
//    }
//    
//    public func getThemeCount() -> Int {
//        return AMColorTheme.getThemeList().count - (removeCustomTheme ? 1 : 0)
//    }
//    
//    public func numberOfSections(in tableView: UITableView) -> Int {
//        return 1
//    }
//    
//    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        return getThemeCount()
//    }
//    
//    public func tableView(_ tableView: UITableView, estimatedHeightForHeaderInSection section: Int) -> CGFloat {
//        return 60
//    }
//    
//    public func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
//        return 80
//    }
//    
//    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
//        return 60
//    }
//    
//    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
//        return 80
//    }
//    
//    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
//        let view = tableView.dequeueReusableCell(withIdentifier: "AMHeaderCell") as? AMColorHeaderCell
//        view?.backgroundColor = self.view.backgroundColor
//        return view
//    }
//    
//    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        let cell = tableView.dequeueReusableCell(withIdentifier: "AMColorCell", for: indexPath) as! AMColorCell
//        
//        guard let theme = AMColorTheme(rawValue: (indexPath as NSIndexPath).row) else { return cell }
//        
//        AMColorTheme.setColorTheme(theme)
//        cell.selectionStyle = .none
//        
//        cell.nameLbl.text = AMColorTheme.getColorThemeName(theme)
//        cell.primaryColorView.backgroundColor = AMTheme.primaryColor
//        cell.darkPrimaryColorView.backgroundColor = AMTheme.darkerPrimaryColor
//        cell.lightPrimaryColorView.backgroundColor = AMTheme.lighterPrimaryColor
//        
//        cell.secondaryColorView.backgroundColor = AMTheme.secondaryColor
//        cell.darkSecondaryColorView.backgroundColor = AMTheme.darkerSecondaryColor
//        cell.lightSecondaryColorView.backgroundColor = AMTheme.lighterSecondaryColor
//        
//        cell.selectedCell = (lastTheme == theme)
//        
//        // Restore the last theme
//        if let lt = lastTheme { AMColorTheme.setColorTheme(lt) }
//        
//        return cell
//    }
//    
//    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        if let theme = AMColorTheme(rawValue: (indexPath as NSIndexPath).row) {
//            AMColorTheme.setColorTheme(theme)
//            delegate?.colorThemeDidChange()
//            
////            if theme == .custom {
////                addCustomColorView()
////                tableView.isHidden = true
////                customColorView.isHidden = false
////            }
//            
//            lastTheme = theme
//            
//            navigationController?.navigationBar.barTintColor = AMTheme.primaryColor
//            tableView.reloadData() // moves the checkmark
//        }
//    }
//}
//
////extension AMColorExtendedThemeViewController : ColorPickerDelegate {
////    internal func SavedColors(sender: UIButton?, colors: [UIColor]) {
////
////    }
////
////    internal func PickedColor(sender: UIButton?, color: UIColor) {
////        guard let view = sender else { return }
////
////        if view.tag == 0 {
////            cPrimeColor = color
////            cSecondColor = AMTheme.secondaryColor
////        } else {
////            cPrimeColor = AMTheme.primaryColor
////            cSecondColor = color
////        }
////
////        guard let primeColor = cPrimeColor, let secondColor = cSecondColor else { return }
////        AMColorTheme.setCustomColorTheme(primaryColor: primeColor, secondaryColor: secondColor)
////    }
////}
//
