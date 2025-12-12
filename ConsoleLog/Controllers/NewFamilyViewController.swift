//
//  NewFamilyViewController.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 12/1/23.
//

import UIKit

class NewFamilyViewController: UIViewController {
	@IBOutlet weak var imageView: UIImageView! {
		didSet {
			imageView?.layer.borderWidth = 1
			imageView?.layer.borderColor = UIColor.white.cgColor
			imageView?.layer.cornerRadius = 5
		}
	}
	@IBOutlet weak var changeButton: UIButton! {
		didSet {
			changeButton?.layer.borderWidth = 1
			changeButton?.layer.borderColor = UIColor.white.cgColor
			changeButton?.layer.cornerRadius = 5
		}
	}
	@IBOutlet weak var nameTF: AMTextField! {
		didSet {
			nameTF?.borderStyle = .none
			nameTF?.layer.borderWidth = 1
			nameTF?.layer.borderColor = UIColor.white.cgColor
			nameTF?.layer.cornerRadius = 5
			nameTF?.placeholder = "Enter Family Name"
			nameTF?.delegate = self
		}
	}
	
	var createNew = false
	var family: Family?
	var didDismiss: ((Family?) -> Void) = { _ in }
	
	private var picker: UIImagePickerController?
	
	static func instance(createNew: Bool = false, family: Family? = nil) -> NewFamilyViewController {
		let vc = Storyboards.Main_Storyboard.newFamilyVC_ViewController()
		vc.createNew = createNew
		vc.family = family
	
		return vc
	}
	
	override func viewDidLoad() {
		super.viewDidLoad()
		navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(justDismissView))
		navigationItem.rightBarButtonItem = UIBarButtonItem(title: self.family == nil ? "Save" : "Update", style: .done, target: self, action: #selector(dismissAndSave))
		
		picker = UIImagePickerController()
		picker?.delegate = self
		
		if self.createNew, let context = AppDelegate.shared.managedObjectContext {
			self.family = Family.BasicCore.create(context: context)
		}
	}
	
	@objc func justDismissView() {
		nameTF?.endEditing(true)
		picker = nil
		dismiss(animated: true) {
			[weak self] in
			self?.didDismiss(self?.family)
		}
	}
	
	@objc func dismissAndSave() {
		defer { justDismissView() }
		nameTF?.endEditing(true)
		
		guard let context = AppDelegate.shared.managedObjectContext else { return }
		
		do {
			try context.save()
		} catch {
			print(error)
		}
	}
	
	@IBAction func buttonWasPressed(_ sender: UIButton) {
		guard let picker = picker else { return }
		picker.allowsEditing = false
		picker.sourceType = .photoLibrary
		picker.mediaTypes = UIImagePickerController.availableMediaTypes(for: .photoLibrary)!
		present(picker, animated: true, completion: nil)
	}
	
}

extension NewFamilyViewController: UITextFieldDelegate {
	func textFieldDidEndEditing(_ textField: UITextField) {
		self.family?.name = textField.text ?? ""
	}
}

extension NewFamilyViewController: UIImagePickerControllerDelegate,UINavigationControllerDelegate {
	func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
		guard let chosenImage = info[UIImagePickerController.InfoKey.originalImage] as? UIImage else { return }
		guard let context = family?.managedObjectContext else { return }
		guard let imgData = chosenImage.pngData() else { return }
		
		family?.icon = imgData
		
		do {
			try context.save()
			imageView?.contentMode = .scaleAspectFit
			imageView?.image = chosenImage
			imageView?.setNeedsDisplay()
		} catch {
			let nserror = error as NSError
			print("Unresolved error \(nserror), \(nserror.userInfo)")
		}
		
		picker.dismiss(animated:true, completion: nil)
	}
	
	func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
		picker.dismiss(animated: true, completion: nil)
	}
}
