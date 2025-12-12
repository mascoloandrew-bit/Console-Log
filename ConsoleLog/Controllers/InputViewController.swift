//
//  InputViewController.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 10/2/17.
//  Copyright © 2017 PennDOT. All rights reserved.
//

import UIKit
import CoreData

@objc protocol passBackDelegate: AnyObject {
    func passBackName( _ name: String)
    func changeNumOfPlayers(_ game: Game?, _ players: Int16)
    func replaceName( _ oldName: String, _ newName: String, _ images:[String]?)
    func setGenres(_ game: Game?, genres:[String])
    func setPackaging(_ game: Game?, packaging:String?)
	func setOwned(_ game: Game?, owned: Bool)
	
    @objc optional func didDismiss()
}

enum gameTypes {
    case new
    case replace
    case search
}

class InputViewController: UIViewController, NSFetchedResultsControllerDelegate, UIPopoverPresentationControllerDelegate {
    @IBOutlet weak var textField: MyTextField!
    @IBOutlet weak var segment: UISegmentedControl!
    @IBOutlet weak var viewTitle: UILabel!
    @IBOutlet weak var tableView: UITableView!
    
    @IBOutlet weak var optionsStack: UIStackView!
    
    @IBOutlet weak var numOfPlayersView: UIView!
    @IBOutlet weak var numOfPlayersLbl: UILabel!
    @IBOutlet weak var numOfPlayers: UISegmentedControl!
    
    @IBOutlet weak var genreView: UIView!
    @IBOutlet weak var genreLbl: UILabel!
    @IBOutlet weak var genreDDL: ListBoxView!
    
	@IBOutlet weak var ownedSegmentPicker: UISegmentedControl!
	@IBOutlet weak var packagingSegmentPicker: CustomSegmentController!
    
    @IBOutlet weak var discardBottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var appendBtn: UIButton!
    let players: [String] = ["1", "2", "4", "8", "+"]
    var titleName : String = ""
    var gameName: String?
    var type: gameTypes = .new
    var game: Game? = nil
    var gameList:[String] = []
    var rawGameList:[Game] = []
    var allImagePaths:[String] = []
    var selectedItem: IndexPath? = nil
    var consoleImages: [String: UIImage] = [:]
    let imageDir = AppDelegate.shared.imageDirectory
    
    var genres: [String] = []
    var numOfPlayerCount: Int16 = -1
    
    weak var delegate: passBackDelegate?
    var managedObjectContext: NSManagedObjectContext? {
        return AppDelegate.shared.managedObjectContext
    }
    
    deinit {
        print("\(String(describing: self)) is free")
    }
    
    static func instance(_ name: String) -> InputViewController {
        let vc = Storyboards.Main_Storyboard.inputVC_ViewController()
        vc.titleName = name
        
        return vc
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return UIStatusBarStyle.lightContent
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(patternImage: #imageLiteral(resourceName: "carbonBackground"))
        viewTitle.backgroundColor = .white
        viewTitle.textColor = .black
        
        textField.delegate = self
        textField.layer.cornerRadius = 3
        textField.textColor = .black
        textField.clearButtonMode = .whileEditing
        noError()
        
        segment.layer.cornerRadius = 5
        segment.addTarget(self, action: #selector(doAction(_:)), for: .valueChanged)
        segment.backgroundColor = .darkGray
        segment.selectedSegmentTintColor = AppDelegate.shared.primaryColor
        segment.setFontSize(20, color: AppDelegate.shared.primaryColor)
        
        numOfPlayers.layer.cornerRadius = 5
        numOfPlayers.backgroundColor = .darkGray
        numOfPlayers.selectedSegmentTintColor = AppDelegate.shared.primaryColor
        numOfPlayers.setFontSize(20, color: AppDelegate.shared.primaryColor)
        
        tableView.isHidden = true
        tableView.tableFooterView = UIView.init(frame: .zero)
        tableView.separatorColor = AppDelegate.shared.primaryColor
        tableView.backgroundColor = .clear
        tableView.tintColor = .gray
        
        numOfPlayers.selectedSegmentIndex = players.firstIndex(of: game?.numOfPlayers.description ?? "") ?? -1
        
        let objects = GameGenre.listObjects
        genreDDL.delegate = self
        genreDDL.allowMultiSelect = true
        genreDDL.itemType = "Genre(s)"
        genreDDL.listObjects = objects
        
        packagingSegmentPicker.items = ["Loose", "Box", "Digital", "Manual", "Complete", "Damaged" ]
        packagingSegmentPicker.delegate = self
        packagingSegmentPicker.selectedString = game?.packaging ?? ""
        
        if let genres = game?.genre {
            let allItems = objects.flatMap({$0.items})
            var tempItems:[ListItem] = []
            for item in allItems {
                guard genres.contains(item.itemDescription) else { continue }
                tempItems.append(item)
            }
            genreDDL.selectedItems = tempItems
        }
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        registerForKeyboardNotifications()
        viewTitle.text = titleName
        viewTitle.setNeedsDisplay()
        
        guard let name = gameName else {
            numOfPlayersView.isHidden = true
            genreView.isHidden = true
            packagingSegmentPicker.isHidden = true
			ownedSegmentPicker.isHidden = true
            return
        }
        textField.text = name
        
        segment.removeAllSegments()
        
        switch type {
        case .new:
            segment.insertSegment(withTitle: "Add", at: 0, animated: false)
            segment.insertSegment(withTitle: "Discard", at: 0, animated: false)
            appendBtn.isHidden = false
            optionsStack.isHidden = true
            
            numOfPlayersView.isHidden = true
            numOfPlayersLbl.isHidden = true
            numOfPlayers.isHidden = true
            
            genreView.isHidden = true
            genreLbl.isHidden = true
            genreDDL.isHidden = true
            
            packagingSegmentPicker.isHidden = true
			ownedSegmentPicker.isHidden = true
            break
            
        case .replace:
            segment.insertSegment(withTitle: "Update", at: 0, animated: false)
            segment.insertSegment(withTitle: "Cancel", at: 0, animated: false)
            appendBtn.isHidden = true
            optionsStack.isHidden = false
            numOfPlayersView.isHidden = false
            numOfPlayersLbl.isHidden = false
            numOfPlayers.isHidden = false
            
            genreView.isHidden = false
            genreLbl.isHidden = false
            genreDDL.isHidden = false
            packagingSegmentPicker.isHidden = false
            
			ownedSegmentPicker.isHidden = false
            break
            
        case .search:
            segment.insertSegment(withTitle: "Search", at: 0, animated: false)
            segment.insertSegment(withTitle: "Cancel", at: 0, animated: false)
            appendBtn.isHidden = true
            optionsStack.isHidden = false
            textField.clearButtonMode = .whileEditing
            numOfPlayersView.isHidden = false
            numOfPlayersLbl.isHidden = false
            numOfPlayers.isHidden = false
            
            genreView.isHidden = false
            genreLbl.isHidden = false
            genreDDL.isHidden = false
            packagingSegmentPicker.isHidden = false
			ownedSegmentPicker.isHidden = false
            break
        }
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        tableView.setNeedsLayout()
        tableView.reloadData()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        textField.becomeFirstResponder()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        deregisterFromKeyboardNotifications()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        delegate?.didDismiss?()
    }
    
    @objc func doAction(_ sender: UISegmentedControl) {
        if sender.selectedSegmentIndex == 0 {
            discardBtnAction()
        } else {
            addBtnAction()
        }
    }
    
    @IBAction func numOfPlayersChanged(_ sender: UISegmentedControl) {
        guard let title = sender.titleForSegment(at: sender.selectedSegmentIndex) else { return }
        
        numOfPlayerCount = Int16(title) ?? -1
        
        if type != .search {
            delegate?.changeNumOfPlayers(game, numOfPlayerCount)
        }
    }
    
	@IBAction func ownedChanged(_ sender: UISegmentedControl) {
		delegate?.setOwned(game, owned: sender.selectedSegmentIndex == 0)
	}
	
	func discardBtnAction() {
        dismiss(animated: true, completion: nil)
    }
    
    func addBtnAction() {
        switch type {
        case .new:
            if gameList.count == 0 {
                guard let name = textField.text?.trim() else { hasError(); return }
                
                // Primary Defense
                guard validateName(name) else { hasError(); return }
                
                noError()
                delegate?.passBackName(name)
            }
            break
            
        case .replace:
            guard let name = textField.text?.trim() else { hasError(); return }
            
            // Primary Defense
            guard validateName(name) else  { hasError(); return }
            
            noError()
            gameList.append(name)
            break
            
        case .search:
            textField.endEditing(true)
            textField.resignFirstResponder()
            break
        }
        
        guard type != .search else { search(); return }
        
        dismiss(animated: true) {
            [weak self] in
            guard let type = self?.type else { print("No Type set"); return }
            
            self?.gameList.forEach({ (name) in
                if type == .new {
                    self?.delegate?.passBackName(name)
                } else {
                    guard let gName = self?.gameName else { print("Game name was nil"); return }
                    self?.delegate?.replaceName(gName, name, self?.allImagePaths)
                }
            })
        }
    }
    
    @IBAction func appendBtn(_ sender: UIButton) {
        guard let name = textField.text?.trim() else { hasError(); return }
        
        // Primary Defense
        guard validateName(name) else  { hasError(); return }
        
        noError()
        gameList.append(name)
        tableView.reloadData()
        textField.text = ""
    }
    
    func hasError() {
        textField.layer.borderWidth = 2
        textField.layer.borderColor = UIColor.red.cgColor
    }
    
    func noError() {
        textField.layer.borderWidth = 0.5
        textField.layer.borderColor = UIColor.blue.cgColor
    }
    
    func validateName(_ name: String) -> Bool {
        let consoleExists = ConsoleManager.doesConsoleExist(for: name)
        
        guard consoleExists == false else {
            Alert().showAlertMSG("Console: \(name), Already Exists", OK_Btn: "OK", View: self)
            return false
        }
        
        return true
    }
    
    func search() {
        guard let context = managedObjectContext else { return }
        
        let games = Game.BasicCore.all(context: context)
        
        rawGameList = games.filter({
            game in
            guard let name = game.name?.lowercased() else { return false }
            let containsName = name.contains(textField.text?.lowercased() ?? "")
            let genreStr = game.genre?.joined(separator: ",") ?? ""
            let hasGenres = genreStr.contains(genres)
            let nop = game.numOfPlayers > 0 && game.numOfPlayers <= numOfPlayerCount
            return containsName || hasGenres || nop
        })
        
        rawGameList.sort(by: {
            g1, g2 in
            guard
                let name1 = g1.console?.name,
                let name2 = g2.console?.name,
                let g1Name = g1.name,
                let g2Name = g2.name
            else { return false }
            return "\(name1) \(g1Name)" < "\(name2) \(g2Name)"
        })
        
        rawGameList.forEach({
            game in
            guard let imgData = game.console?.image as Data?, let consoleName = game.console?.name else { return }
            guard consoleImages[consoleName] == nil else { return }
            let height:CGFloat = 60
            let width = height * (4/3)
            let img = UIImage(data: imgData)?.resizeImage( .init(width: width, height: height) )
            consoleImages[consoleName] = img
        })
        
        tableView.reloadData()
    }
    
    func adaptivePresentationStyle(for controller: UIPresentationController, traitCollection: UITraitCollection) -> UIModalPresentationStyle {
        return UIModalPresentationStyle.none
    }
    
}

extension InputViewController: UITextFieldDelegate {
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        guard string != "" else { return true }
        guard let textField = textField as? MyTextField else { return true }
        guard let oldString = textField.text as NSString? else { return true }
        
        let newString = oldString.replacingCharacters(in: range, with: string).uppercased()
        let valid = textField.isValidText(newString)
        
        !valid ? hasError() : noError()
        
        return valid
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
		if textField == self.textField { search() }
        return true
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        
    }
    
}

class MyTextField: UITextField {
    var maxLength: Int = Int.max
    
    func isValidText(_ text: String) -> Bool {
        return text.count < maxLength
    }
}

extension InputViewController {
    func registerForKeyboardNotifications() {
        deregisterFromKeyboardNotifications()
        //Adding notifies on keyboard appearing
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWasShown), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillBeHidden), name: UIResponder.keyboardWillHideNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardIsHidden), name: UIResponder.keyboardDidHideNotification, object: nil)
    }
    
    func deregisterFromKeyboardNotifications() {
        //Removing notifies on keyboard appearing
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardWillHideNotification, object: nil)
        NotificationCenter.default.removeObserver(self, name: UIResponder.keyboardDidHideNotification, object: nil)
    }
    
    @objc func keyboardWasShown(notification: NSNotification) {
        //Need to calculate keyboard exact size due to Apple suggestions
        guard let uInfo = notification.userInfo else { return }
        let info : NSDictionary = uInfo as NSDictionary
        guard let keyboardValue = info[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue else { return }
        let keyboardSize = keyboardValue.cgRectValue.size
        let padding:CGFloat = 10
        
        if !(UIDevice.current.userInterfaceIdiom == .pad) {
            discardBottomConstraint.constant = keyboardSize.height + padding
        }
    }
    
    @objc func keyboardWillBeHidden(notification: Notification) {
        if !(UIDevice.current.userInterfaceIdiom == .pad) {
            discardBottomConstraint.constant =  15
        }
    }
    
    @objc func keyboardIsHidden(notification: Notification) {
        view.endEditing(true)
    }
}

extension InputViewController : UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let count = (type != .search ? gameList.count : rawGameList.count)
        tableView.isHidden = count == 0
        return count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return type != .search ? 44 : 60
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return type == .search ? 44 : 0
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if type == .search {
            let view = UIView.init(frame: CGRect(x: 0, y: 0, width: tableView.frame.size.width, height: 44))
            let label = UILabel.init(frame: CGRect(x: 0, y: 0, width: tableView.frame.size.width, height: 40))
            let dividerBar = UIView.init(frame: CGRect(x: 0, y: 42, width: tableView.frame.size.width, height: 2))
            
            // Title
            let count = rawGameList.count
            let consoleCount = NSSet.init(array: rawGameList.map({$0.console?.name as Any})).count
            label.text = "Found: \(count) Game\(count == 1 ? "" : "s") From: \(consoleCount) Console\(consoleCount == 1 ? "" : "s")"
            label.textAlignment = .center
            label.textColor = AppDelegate.shared.primaryColor
            label.font = UIFont.boldSystemFont(ofSize: 20)
            
            // Divider bar
            dividerBar.backgroundColor = AppDelegate.shared.primaryColor
            
            view.backgroundColor = UIColor(patternImage: #imageLiteral(resourceName: "carbonBackground"))
            view.addSubview(label)
            view.addSubview(dividerBar)
            
            return view
        }
        return nil
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        let row = indexPath.row
        
        if type != .search {
            guard row < gameList.count else { return cell }
            cell.textLabel?.text = gameList[row]
            cell.textLabel?.textColor = AppDelegate.shared.primaryColor
            cell.detailTextLabel?.text = ""
            cell.backgroundColor = .clear
        } else {
            guard row < rawGameList.count else { return cell }
            
            let game = rawGameList[row]
            
            cell.textLabel?.text = game.name
            if let consoleName = game.console?.name {
                cell.imageView?.contentMode = .scaleAspectFit
                cell.imageView?.image = consoleImages[consoleName]
                cell.detailTextLabel?.text = consoleName
            }
            cell.textLabel?.textColor = AppDelegate.shared.primaryColor
            cell.backgroundColor = .clear
            cell.selectionStyle = .none
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return  type != .search
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .normal, title: "Delete", handler: {
            [weak self] action, view, completion in
            guard let me = self else { completion(false); return }
            guard indexPath.row < me.gameList.count else { return }
            me.gameList.remove(at: indexPath.row)
            me.tableView.reloadData()
        })
        deleteAction.backgroundColor = .red
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
    
}

extension InputViewController: ListBoxDelegate, UIImagePickerControllerDelegate,
                               UINavigationControllerDelegate, CustomSegmentDelegate {
    
    func resultString(_ sender: CustomSegmentController, finalString: String) {
        delegate?.setPackaging(game, packaging: finalString)
    }
    
    func selectionMade(_ sender: ListBox, selectedValue: NSObject) {
        
        let item = sender.items.first(where: {$0.itemValue == selectedValue})
        
        print(item ?? "")
    }
    
    func selectionsMade(_ sender: ListBox, selectedValues: [NSObject]) {
        switch sender {
        case genreDDL:
            guard let items = selectedValues as? [ListItem] else { return }
            genres = items.map({$0.itemDescription})
            
            genreDDL.selectedItems = items
            
            if type != .search {
                delegate?.setGenres(game, genres: genres)
            }
            
        default: break
        }
    }
}
