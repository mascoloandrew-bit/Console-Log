//
//  AdditionalModelsViewController.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 6/20/22.
//

import Foundation
import UIKit

class AdditionalModelsViewController: UIViewController {
	var hStack: UIStackView?
	var textField: AMTextField?{
		didSet {
			textField?.tintColor = .white
			textField?.attributedPlaceholder = NSAttributedString(string: "Enter Model Name...", attributes: [.foregroundColor : UIColor.lightGray])
			textField?.layer.borderWidth = 0.5
			textField?.layer.borderColor = UIColor.white.cgColor
			textField?.layer.cornerRadius = 5
			textField?.rectInsets = .init(top: 0, left: 5, bottom: 0, right: 5)
			textField?.addTarget(self, action: #selector(textFieldDidChange(_:)), for: [.editingChanged, .valueChanged])
		}
	}
	var addButton: UIButton?
	var vStack: UIStackView?
	var tableView: UITableView? {
		didSet {
			tableView?.backgroundColor = .clear
			tableView?.bounces = false
			tableView?.delegate = self
			tableView?.dataSource = self
			tableView?.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
		}
	}
	var console: Console?
	var modelToAdd: String = ""
	
	var additionalModels: [String] {
		return (console?.additionalModels as? [String] ?? []).sorted(by: { $0 < $1 })
	}
	
	let gm = GenericManager()
	
	static func instance(_ console: Console?) -> AdditionalModelsViewController {
		let vc = AdditionalModelsViewController()
		vc.title = "Additional Models"
		vc.console = console
		return vc
	}
	
	override func viewDidLoad() {
		super.viewDidLoad()
		setup()
		addConstraints()
	}
	
	func setup() {
		self.view.backgroundColor = UIColor(patternImage: #imageLiteral(resourceName: "carbonBackground"))
		
		textField = AMTextField()
		
		tableView = UITableView(frame: .zero, style: .plain)
		
		addButton = UIButton(type: .custom, primaryAction: UIAction(title: "", image: #imageLiteral(resourceName: "plusButton.png").withTintColor(.white), handler: {
			[weak self] _ in
			guard let self = self else { return }
			guard !self.modelToAdd.isEmpty else { return }
			guard !self.additionalModels.contains(self.modelToAdd) else { return }
			
			try? self.console?.addAnAdditionalModel(self.modelToAdd) {
				[weak self] in
				self?.tableView?.reloadData()
			}
			
			self.gm.saveData() {
				_ in
				self.modelToAdd = ""
				self.textField?.text = ""
				self.textField?.resignFirstResponder()
			}
		}))
		addButton?.tintColor = .white
		
		hStack = UIStackView(arrangedSubviews: [textField!, addButton!])
		hStack?.axis = .horizontal
		hStack?.spacing = 8
		
		vStack = UIStackView(arrangedSubviews: [hStack!, tableView!])
		vStack?.axis = .vertical
		vStack?.spacing = 8
		
		view.addSubviews([vStack])
	}
	
	func addConstraints() {
		addButton?.widthAnchor.constraint(equalToConstant: 44).isActive = true
		textField?.heightAnchor.constraint(equalToConstant: 44).isActive = true
		hStack?.heightAnchor.constraint(equalToConstant: 44).isActive = true
		vStack?.anchor(toSuper: view.safeAreaLayoutGuide, anchorConstants: .init(top: 8, left: 8, bottom: 8, right: 8))
	}
}

extension AdditionalModelsViewController: UITableViewDelegate, UITableViewDataSource {
	func numberOfSections(in tableView: UITableView) -> Int {
		return 1
	}
	
	func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		return additionalModels.count
	}
	
	func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		let row = indexPath.row
		
		let cell = UITableViewCell(style: .default, reuseIdentifier: "cell")
		cell.backgroundColor = UIColor(white: 0.4, alpha: 0.4)
		cell.layer.borderWidth = 0.5
		cell.layer.cornerRadius = 5
		cell.selectionStyle = .none
		
		guard row < additionalModels.count else { return cell }
		cell.textLabel?.text = additionalModels[row]
		cell.textLabel?.textColor = .white
		return cell
	}
	
	func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
		return true
	}
	
	func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
		let row = indexPath.row
		let deleteAction = UIContextualAction(style: .destructive, title: "Delete", handler: {
			[weak self] _, _, completion in
			guard let self = self else { completion(false); return }
			guard row < self.additionalModels.count else { completion(false); return }
			let model = self.additionalModels[row]
			try? self.console?.removeModel(model) {
				self.tableView?.reloadData()
				self.gm.saveData() { _ in }
			}
			completion(true)
		})
		
		return UISwipeActionsConfiguration(actions: [deleteAction])
	}
}

extension AdditionalModelsViewController: UITextFieldDelegate {
	@objc func textFieldDidChange(_ textField: UITextField) {
		guard let text = textField.text else { return }
		modelToAdd = text
	}
	
	func textFieldDidEndEditing(_ textField: UITextField) {
		guard let text = textField.text else { return }
		modelToAdd = text
	}
	
	func textFieldShouldReturn(_ textField: UITextField) -> Bool {
		return true
	}
}
