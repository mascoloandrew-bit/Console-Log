//
//  Export_ImportViewController.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 10/23/17.
//  Copyright © 2017 PennDOT. All rights reserved.
//

import Foundation
import UIKit

struct document {
    var path: URL!
    var creationDate: Date!
    var modifiedDate: Date?
    var size: UInt64
    
    init(_ path: URL, _ creationDate: Date, _ modifiedDate: Date?, _ size: UInt64) {
        self.path = path
        self.creationDate = creationDate
        self.modifiedDate = modifiedDate
        self.size = size
    }
}

class ExportImportViewController: UIViewController, UIPopoverPresentationControllerDelegate {
    @IBOutlet weak var typeSegment: UISegmentedControl!
    @IBOutlet weak var textView: UITextView!
    @IBOutlet weak var copySaveBtn: UIButton!
    @IBOutlet weak var cancelBtn: UIButton!
    @IBOutlet weak var tableView: UITableView!
    
    @IBOutlet weak var hideKBBtn: UIButton!
    @IBOutlet weak var hideKBBottomConstraint: NSLayoutConstraint!
    
    let consoleManager = ConsoleManager.shared
    let gameManager = GameManager.shared
    
    var console: Console?
    var selectedIndex: IndexPath?
    
    var segmentTitles: [String] = [/*"Export",*/"Import", "Documents"]
    
    var cdd: CoreDataDump? {
        didSet {
            cdd?.rootViewController = self
            cdd?.coreDataToList()
            cdd?.coreDataToConsoleList()
            cdd?.codeDataToConsoleAndGamesSimpleList()
        }
    }
    
    lazy var urlPath:URL? = {
        let fileManager = FileManager.default
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
    }()
    
    var documentURLs:[document]? {
        var documents: [document] = []
        let fileManager = FileManager.default
        guard let urlPath = urlPath else { return nil}
        
        do {
            let docs:[URL] = try fileManager.contentsOfDirectory(at: urlPath, includingPropertiesForKeys: [], options: [])
            docs.forEach({
                doc in
                do {
                    let attrs = try fileManager.attributesOfItem(atPath: doc.path)
                    let creationDate = attrs[FileAttributeKey.creationDate] as! Date
                    let modifiedDate = attrs[FileAttributeKey.modificationDate] as? Date
                    let size = attrs[FileAttributeKey.size] as! UInt64
                    documents.append(document.init(doc, creationDate, modifiedDate, size))
                } catch {
                    print("Unable to add document")
                }
                
            })
            return documents
        } catch {
            print("Could not clear temp folder: \(error)")
        }
        
        return nil
    }
    
    var textToShow: String = "" {
        didSet {
            guard let tv = textView else { return }
            tv.text = textToShow
            tv.setNeedsDisplay()
        }
    }
    
    static func instance(_ text: String) -> ExportImportViewController {
        let vc = Storyboards.Main_Storyboard.exportImportVC_ViewController()
        vc.textToShow = text
        return vc
    }
    
    deinit {
        print("\(String(describing: self)) is free")
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        typeSegment.removeAllSegments()
        
        for title in segmentTitles.reversed() {
            typeSegment.insertSegment(withTitle: title, at: 0, animated: false)
        }
        
        view.backgroundColor = UIColor(patternImage: #imageLiteral(resourceName: "carbonBackground"))
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .refresh, target: self, action: #selector(refreshList))
        textView.delegate = self
        
        cancelBtn.setupButton(0.5, .red)
        cancelBtn.backgroundColor = .red
        cancelBtn.setTitleColor(.white, for: UIControl.State())
        
        copySaveBtn.setupButton(0.5, .blue)
        copySaveBtn.backgroundColor = .blue
        copySaveBtn.setTitleColor(.white, for: UIControl.State())
        
        hideKBBtn.setupButton()
        hideKBBtn.backgroundColor = AppDelegate.shared.primaryColor
        hideKBBtn.setTitleColor(.black, for: UIControl.State())
        hideKBBtn.isHidden = true
        
        textView.textColor = AppDelegate.shared.primaryColor
        textView.backgroundColor = .clear
        textView.layer.borderWidth = 0.5
        textView.layer.borderColor = AppDelegate.shared.primaryColor.cgColor
        textView.layer.cornerRadius = 3
        textView.isEditable = false
        
        typeSegment.selectedSegmentTintColor = .darkGray //AppDelegate.shared.primaryColor
        
        tableView.backgroundColor = .clear
        tableView.tableFooterView = UIView.init(frame: .zero)
        tableView.separatorColor = AppDelegate.shared.primaryColor
        
        registerForKeyboardNotifications()
        cdd = CoreDataDump()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        buildDictionary()
        typeSegment.selectedSegmentIndex = 0
        selectSegment(forTitle: segmentTitles.first ?? "")
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        deregisterFromKeyboardNotifications()
    }
    
    @IBAction func typeSegment(_ sender: UISegmentedControl) {
        // Update buttons
        let index = sender.selectedSegmentIndex
        guard let title = sender.titleForSegment(at: index ) else { return }
        selectSegment(forTitle: title)
    }
    
    @IBAction func copySaveBtn(_ sender: UIButton) {
        let title = typeSegment.titleForSegment(at: typeSegment.selectedSegmentIndex)
        switch title { // Export
        case "Export":
            UIPasteboard.general.string = textToShow
            copiedAlert()
            dismiss(animated: true, completion: nil)
            break
            
        case "Import": // Import
            // Extract and save to coreData
            guard textToShow != "" else { print("Text was Blank"); return }
            guard let consoleData = convertToDictionary(text: textToShow) else { print("Something went wrong"); return }
            updateCoreData(consoleData) {
                if let vc = AppDelegate.shared.getTopViewController()?.parent as? MasterViewController {
                    vc.collectionView.reloadData()
                }
            }
            dismiss(animated: true, completion: nil)
            break
            
        case "Documents": // load
            guard let ip = selectedIndex else { print("No IndexPath Set"); return }
            guard let docs = documentURLs else { return }
            guard ip.row < docs.count else { return }
            let document = docs[ip.row]
            
            Alert().showAlertMSG("NOTICE", message: "Are you sure you want to load file: \(document.path.lastPathComponent)?", OK_Btn:"Yes",OK_Style: .destructive, OK_Handler: {
                [unowned self] UIAlertAction -> Void in
                do {
                    let jsonData = try NSData.init(contentsOfFile: document.path.path, options: .mappedIfSafe)
                    do {
                        if let jsonResult = try JSONSerialization.jsonObject(with: jsonData as Data, options: JSONSerialization.ReadingOptions.allowFragments) as? [[String:Any]] {
                            self.updateCoreData(jsonResult) {
                                if let vc = AppDelegate.shared.getTopViewController()?.parent as? MasterViewController {
                                    vc.collectionView.reloadData()
                                }
                            }
                            self.dismiss(animated: true, completion: nil)
                        } else {
                            print("Unable to read JSON file")
                        }
                    } catch let error as NSError {
                        print("Error: \(error.localizedDescription)")
                    }
                } catch let error as NSError {
                    print("Error: \(error.localizedDescription)")
                }
            }, Cancel_Btn: "No",View: self)
            
            break
            
        default: break
        }
        
    }
    
    @IBAction func cancelBtn(_ sender: UIButton) {
        dismiss(animated: true, completion: nil)
    }
    
    @IBAction func hideKBBtn(_ sender: UIButton) {
        textView.endEditing(true)
    }
    
    func selectSegment(forTitle title: String) {
        switch title {
        case "Export":
            tableView.isHidden = true
            textView.isHidden = false
            textView.isEditable = false
            buildDictionary()
            copySaveBtn.setTitle("Copy To Clipboard", for: UIControl.State())
            break
            
        case "Import":
            tableView.isHidden = true
            textView.isHidden = false
            textView.isEditable = true
            textToShow = ""
            copySaveBtn.setTitle("Convert", for: UIControl.State())
            break
            
        case "Documents":
            textView.isHidden = true
            tableView.isHidden = false
            copySaveBtn.setTitle("Load", for: UIControl.State())
            tableView.reloadData()
            break
            
        default: break
        }
        copySaveBtn.setNeedsDisplay()
    }
    
    @objc func refreshList() {
        tableView.reloadData()
    }
}

extension UIButton {
    func setupButton(_ thickness:CGFloat = 0.5, _ color: UIColor = AppDelegate.shared.primaryColor, _ cornerRadius: CGFloat = 3 ) {
        self.layer.borderWidth = thickness
        self.layer.borderColor = color.cgColor
        self.layer.cornerRadius = self.frame.height / 2.0
        self.setTitleColor(color, for: UIControl.State())
    }
}

extension ExportImportViewController {
    func convertToDictionary(text: String) -> [[String: Any]]? {
        guard let data = text.data(using: .utf8) else { return nil }
        
        do {
            return try JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]]
        } catch {
            print(error.localizedDescription)
        }
        return nil
    }
    
    func buildDictionary() {
        textToShow = "Building Data, Please Wait..."
        
        DispatchQueue.global(qos: .background).async {
            [weak self] in
            guard let me = self else { return }
            guard let text = me.cdd?.coreDataToJSON() else { return }
            
            DispatchQueue.main.async {
                me.textToShow = text
            }
        }
    }
    
    func updateCoreData(_ consoles: [[String: Any]], completion: @escaping (() -> Void)) {
        let alert = UIAlertController(title: "Updating Information", message: "", preferredStyle: .alert)
        let topVC = AppDelegate.shared.getTopViewController()
        
        topVC?.present(alert, animated: true) { [weak self] in
            guard let self = self else { return }
            let myGroup = DispatchGroup()
            
            for (i, consoleDict) in consoles.enumerated() {
                myGroup.enter()
                guard let name = consoleDict[Console.Attributes.name] as? String else { continue }
                alert.setValue("Updating Console\n\n\(name)\n\n\(i + 1) - \(consoles.count)", forKey: "message")
                self.consoleManager.addConsole(from: consoleDict, completion: { error in
                    print(error ?? "No Error")
                    myGroup.leave()
                })
            }
            
            myGroup.notify(queue: .main) {
                alert.dismiss(animated: true) { completion() }
            }
        }
    }
}

extension ExportImportViewController: UITextViewDelegate {
    func textViewDidEndEditing(_ textView: UITextView) {
        guard let text = textView.text else { return }
        textToShow = text
    }
}

extension ExportImportViewController {
    func registerForKeyboardNotifications() {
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
        
        hideKBBtn.isHidden = false
        hideKBBottomConstraint.constant = keyboardSize.height + padding
    }
    
    @objc func keyboardWillBeHidden(notification: Notification) {
        hideKBBtn.isHidden = true
        hideKBBottomConstraint.constant =  20
    }
    
    @objc func keyboardIsHidden(notification: Notification) {
        view.endEditing(true)
    }
}

extension ExportImportViewController {
    func copiedAlert() {
        let alrController = UIAlertController(title: "Text Copied", message: "", preferredStyle: UIAlertController.Style.actionSheet)
        let somethingAction = UIAlertAction(title: "OK", style: .default, handler: {
            [unowned self] UIAlertAction -> Void in
            self.dismiss(animated: true, completion: nil)
        })
        
        alrController.addAction(somethingAction)
        present(alrController, animated: true, completion: nil)
    }
}

extension ExportImportViewController {
    
    func addNewConsole(_ name: String,_ type: String, _ imgData: Data? = nil, ports: Int16 = 1) -> Console? {
        do {
            let newConsole = try Console.createConsole(withName: name)
            
            newConsole.image = imgData
            newConsole.type = type
            newConsole.controllerPorts = ports
            
            consoleManager.saveData({ error in
                if error != nil { print(error ?? ""); return }
            })
            
            return newConsole
            
        } catch let error {
            print(error)
            return nil
        }
    }
    
    func updateConsole(_ name: String, _ type: String, _ imgData: Data? = nil, _ ports: Int16) {
        guard let console = consoleManager.getConsole(by: name, completion: { error in
            print(error ?? "")
        }) else { return }
        
        console.image = imgData
        console.type = type
        console.controllerPorts = ports
        
        consoleManager.saveData({ error in
            print(error ?? "")
        })
    }
    
}

extension ExportImportViewController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return documentURLs?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        
        guard let docs = documentURLs else { return cell }
        guard indexPath.row < docs.count else { return cell }
        let doc = docs[indexPath.row]
        let size = String(format: "%3.2f", Double(doc.size) / pow(2,20.0))
        let str = "Name: \(doc.path.lastPathComponent)\nCreation Date: \(doc.creationDate.as_MMddyyyy_hhmmssa_String())\nSize: \(size)MB"
        
        cell.textLabel?.text = str
        cell.textLabel?.numberOfLines = 0
        cell.textLabel?.textColor = AppDelegate.shared.primaryColor
        cell.backgroundColor = .clear
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedIndex = indexPath
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        
        let deleteAction = UIContextualAction(style: .normal, title: "Delete", handler: {
            [weak self] _, _, completionHandler in
            guard let me = self else { completionHandler(false); return }
            
            guard let docs = me.documentURLs else { completionHandler(false); return }
            
            guard indexPath.row < docs.count else { completionHandler(false); return }
            
            let document = docs[indexPath.row]
            
            Alert().showAlertMSG("Are you sure you want to delete this?", OK_Btn: "Yes", OK_Style: .destructive, OK_Handler:{
                (_) -> Void in
                
                guard let documentPath = me.urlPath?.path else { return }
                do {
                    let fileName = document.path.lastPathComponent
                    let fileManager = FileManager.default
                    let filePathName = "\(documentPath)/\(fileName)"
                    try fileManager.removeItem(atPath: filePathName)
                    me.tableView.reloadData()
                } catch {
                    print("Could not remove \(document.path.lastPathComponent) from Documents: \(error)")
                }
                
                completionHandler(true)
            },Cancel_Btn: "No", View: me)
        })
        
        let shareAction = UIContextualAction(style: .normal, title: "Share", handler: {
            [weak self] _, _, completionHandler in
            
            guard let me = self else { completionHandler(false); return }
            guard let docs = me.documentURLs else { completionHandler(false); return }
            guard indexPath.row < docs.count else { completionHandler(false); return }
            
            let document = docs[indexPath.row]
            
            let documentInteractor = UIDocumentInteractionController()
            documentInteractor.url = document.path
            documentInteractor.delegate = self
            documentInteractor.presentPreview(animated: true)
        })
        
        deleteAction.backgroundColor = .red
        shareAction.backgroundColor = .blue
        
        return UISwipeActionsConfiguration(actions: [deleteAction, shareAction])
    }
    
}

extension ExportImportViewController: UIDocumentInteractionControllerDelegate {
    func documentInteractionControllerViewControllerForPreview(_ controller: UIDocumentInteractionController) -> UIViewController {
        return self
    }
    
    func documentInteractionControllerViewForPreview(_ controller: UIDocumentInteractionController) -> UIView? {
        return self.view
    }
    
    func documentInteractionControllerRectForPreview(_ controller: UIDocumentInteractionController) -> CGRect {
        return self.view.frame
    }
    
    func documentInteractionControllerDidEndPreview(_ controller: UIDocumentInteractionController) {
        typeSegment.selectedSegmentIndex = 1
        selectSegment(forTitle: "Documents")
        tableView.reloadData()
    }
    
}

