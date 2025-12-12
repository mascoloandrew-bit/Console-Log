//
//  3dTouchViewController.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 10/16/17.
//  Copyright © 2017 PennDOT. All rights reserved.
//

import UIKit
import CoreData


enum platformTypes: String {
	case console = "Console"
	case handheld = "HandHeld"
	case unknown = "Unknown"
	
	static let allTypes: [String] = [
		platformTypes.console.rawValue,
		platformTypes.handheld.rawValue,
		platformTypes.unknown.rawValue
	].sorted()
}

class ForceTouchViewController: UIViewController, NSFetchedResultsControllerDelegate {
	@IBOutlet weak var label: UILabel! {
		didSet {
			label?.textColor = AppDelegate.shared.primaryColor
		}
	}
	@IBOutlet weak var img: UIImageView! {
		didSet {
			img?.layer.borderWidth = 0.5
		}
	}
	@IBOutlet weak var textField: UITextField! {
		didSet {
			textField.font = UIFont.boldSystemFont(ofSize: 22)
			textField?.textColor = AppDelegate.shared.primaryColor
			textField?.backgroundColor = .clear
			textField?.addTarget(self, action: #selector(textFieldDidChange(_:)), for: [.editingChanged, .valueChanged])
		}
	}
	@IBOutlet weak var changeImageBtn: UIButton! {
		didSet {
			changeImageBtn?.setTitleColor(AppDelegate.shared.primaryColor, for: .normal)
			changeImageBtn?.layer.cornerRadius = 5
			changeImageBtn?.layer.borderWidth = 0.5
			changeImageBtn?.layer.borderColor = AppDelegate.shared.primaryColor.cgColor
		}
	}
	@IBOutlet weak var platformTypeSegment: UISegmentedControl! {
		didSet {
			platformTypeSegment?.selectedSegmentTintColor = AppDelegate.shared.primaryColor
			platformTypeSegment?.layer.borderWidth = 0.5
			platformTypeSegment?.layer.borderColor = UIColor.white.cgColor
			platformTypeSegment?.layer.cornerRadius = 5
			platformTypeSegment?.setFontSize(20, color: AppDelegate.shared.primaryColor)
			platformTypeSegment?.backgroundColor = UIColor(white: 0.125, alpha: 1)
			platformTypeSegment?.tintColor = AppDelegate.shared.primaryColor
		}
	}
	@IBOutlet weak var controllers: UISegmentedControl! {
		didSet {
			controllers?.selectedSegmentTintColor = AppDelegate.shared.primaryColor
			controllers?.layer.borderWidth = 0.5
			controllers?.layer.borderColor = UIColor.white.cgColor
			controllers?.layer.cornerRadius = 5
			controllers?.setFontSize(20, color: AppDelegate.shared.primaryColor)
			controllers?.backgroundColor = UIColor(white: 0.125, alpha: 1)
			controllers?.tintColor = AppDelegate.shared.primaryColor
		}
	}
	@IBOutlet weak var familyDDL: ListBoxView! {
		didSet {
			familyDDL?.textColor = .white
			familyDDL?.delegate = self
			familyDDL?.borderStyle = .roundedRect
			familyDDL?.tintColor = .white
			familyDDL?.backgroundColor = UIColor(white: 0.125, alpha: 1)
		}
	}
	
	var console: Console?
	var hideFieldsForPreview: Bool = false
	var viewModel: ForceTouchViewModel? {
		didSet {
			guard let vm = viewModel else { return }
			
			label.text = vm.gameCount.description
			
			newName = vm.consoleName
			
			platformType = vm.consoleType ?? ""
			
			numOfControllers = vm.consoleControllerPorts
			
			textField.text = newName
			
			img.image = vm.consoleImage
			
			if let consoleFamilyName = vm.console?.family?.name,
			   !consoleFamilyName.isEmpty,
			   let foundFamily = vm.getAvailableFamilies().first(where: {$0.itemValue as! String == consoleFamilyName}) {
				familyDDL.selectedItems = [foundFamily]
			}
		}
	}
	
	private var newName = ""
	private var platformType = "" {
		didSet {
			guard platformType != "" else { return }
			platformTypeSegment.selectedSegmentIndex = (platformType == platformTypes.console.rawValue ? 0 : 1)
		}
	}
	private var numOfControllers: Int16 = 0 {
		didSet {
			guard numOfControllers != 0 else { return }
			let noc = Double(numOfControllers)
			let index = Int(log(noc) / log(2))
			controllers.selectedSegmentIndex = index
			controllers.setNeedsDisplay()
		}
	}
	private var picker: UIImagePickerController?
	
	static func instance(_ console: Console) -> ForceTouchViewController {
		let vc = Storyboards.Main_Storyboard.forceTouchVC_ViewController()
		vc.console = console
		return vc
	}
	
	deinit {
		print("\(String(describing: self)) is free")
	}
	
	override func viewDidLoad() {
		super.viewDidLoad()
		
		viewModel = ForceTouchViewModel(console)
		
		picker = UIImagePickerController()
		
		textField.delegate = self
		picker?.delegate = self
		
		navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Update", style: .done, target: self, action: #selector(updateAction))
		navigationItem.rightBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "icloud.and.arrow.up.fill"), style: .done, target: self, action: #selector(saveToCloud))
		navigationItem.leftBarButtonItem?.tintColor = AppDelegate.shared.primaryColor
		
		self.view.backgroundColor = UIColor(patternImage: #imageLiteral(resourceName: "carbonBackground"))
	}
	
	override func viewWillAppear(_ animated: Bool) {
		super.viewWillAppear(animated)
		
		textField?.isHidden = hideFieldsForPreview
		familyDDL.items = viewModel?.getAvailableFamilies() ?? []
	}
	
	@IBAction func changeImageBtn(_ sender: UIButton) {
		guard let picker = picker else { return }
		picker.allowsEditing = false
		picker.sourceType = .photoLibrary
		picker.mediaTypes = UIImagePickerController.availableMediaTypes(for: .photoLibrary)!
		present(picker, animated: true, completion: nil)
	}
	
	@IBAction func platformType(_ sender: UISegmentedControl) {
		platformType = (sender.selectedSegmentIndex == 0 ? platformTypes.console : platformTypes.handheld).rawValue
	}
	
	@IBAction func controllers(_ sender: UISegmentedControl) {
		let index = sender.selectedSegmentIndex
		guard let c = sender.titleForSegment(at: index) else { return }
		numOfControllers = Int16(c) ?? 0
	}
	
	
	@objc func updateAction() {
		guard let vm = viewModel else { return }
		
		vm.consoleName = newName
		vm.consoleType = platformType
		vm.consoleControllerPorts = numOfControllers
		
		dismiss(animated: true, completion: nil)
	}
	
	@objc func saveToCloud() {
		guard let console = console else { return }
		let cloudManager = CloudManager.shared
		
		cloudManager.doesConsoleExist(console, completion: {
			exist, error in
			let name = console.name ?? ""
			print("Does Console: \(name) exist?", exist, error ?? "")
			
			if exist == false {
				print("Saving Console: \(name)")
				cloudManager.saveConsole(console) {
					records, error in
					
					guard let error = error else {
						print("Saved Console!");
						return
					}
					
					print("Failed to save console: \(name)", error)
				}
			}
		})
	}
}

extension ForceTouchViewController: UITextFieldDelegate {
	
	@objc func textFieldDidChange(_ textField: UITextField) {
		guard let text = textField.text?.trim() else { return }
		
		switch textField {
			case self.textField:
				newName = text
				
			default: break
		}
	}
	
	func textFieldShouldReturn(_ textField: UITextField) -> Bool {
		guard let text = textField.text?.trim() else { return true }
		
		switch textField {
			case self.textField:
				newName = text
				
			default: break
		}
		
		textField.resignFirstResponder()
		return true
	}
	
	func textFieldDidEndEditing(_ textField: UITextField) {
		guard let text = textField.text?.trim() else { return }
		
		switch textField {
			case self.textField:
				newName = text
				
			default: break
		}
	}
}

extension ForceTouchViewController: UIImagePickerControllerDelegate,UINavigationControllerDelegate {
	func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
		
		guard let chosenImage = info[UIImagePickerController.InfoKey.originalImage] as? UIImage else { return }
		guard let console = console, let context = console.managedObjectContext else { return }
		
		guard let imgData = chosenImage.pngData() else { return }
		console.image = imgData
		
		do {
			try context.save()
			img.contentMode = .scaleAspectFit
			img.image = chosenImage
			img.setNeedsDisplay()
		} catch {
			let nserror = error as NSError
			print("Unresolved error \(nserror), \(nserror.userInfo)")
		}
		
		dismiss(animated:true, completion: nil)
	}
	
	func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
		dismiss(animated: true, completion: nil)
	}
}

extension ForceTouchViewController: ListBoxDelegate {
	func selectionMade(_ sender: ListBox, selectedValue: NSObject) {
		guard let value = selectedValue as? String else { return }
		
		if value == "<NEW>" {
			let vc = NewFamilyViewController.instance(createNew: true)
			vc.didDismiss = {
				[weak self] family in
				guard
					let self = self,
					let family = family
				else { return }
				
				self.familyDDL.items = self.viewModel?.getAvailableFamilies() ?? []
				if let selectedFamily = self.familyDDL.items.first(where: {$0.itemValue as? String == family.name}) {
					self.familyDDL.selectedItems = [selectedFamily]
				}
				self.addNewFamily(family)
			}
			let nav = UINavigationController(rootViewController: vc)
			nav.modalPresentationStyle = .formSheet
			nav.preferredContentSize = .init(width: 300, height: 500)
			self.present(nav, animated: true)
			return
		}
		
		addNewFamily(by: value)
	}
	
	func addNewFamily(by name: String) {
		guard let console = console else { return }
		guard let context = AppDelegate.shared.managedObjectContext else { return }
		let pred = NSPredicate(format: "%K == %@", Family.Attributes.name, name)
		guard let foundFamily = Family.BasicCore.matching(predicate: pred, context: context).first else { return }
		guard !foundFamily.consolesArray.contains(where: {$0.name == console.name}) else { return }
		
		foundFamily.addToConsoles(console)
		self.console?.family = foundFamily
		
		do {
			try context.save()
		} catch {
			print(error)
		}
	}
	
	func addNewFamily(_ family: Family) {
		guard let console = console else { return }
		guard let context = AppDelegate.shared.managedObjectContext else { return }
		guard !family.consolesArray.contains(where: {$0.name == console.name}) else { return }
		
		family.addToConsoles(console)
		self.console?.family = family
		
		do {
			try context.save()
		} catch {
			print(error)
		}
	}
}
