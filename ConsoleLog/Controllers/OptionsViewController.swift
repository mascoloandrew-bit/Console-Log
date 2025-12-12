//
//  OptionsViewController.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 6/19/22.
//

import Foundation
import UIKit

class OptionsViewController: UITableViewController {
	var console: Console?
	
	static func instance(_ console: Console) -> OptionsViewController {
		let vc = OptionsViewController()
		vc.title = "Options"
		vc.console = console
		return vc
	}
	
	var options: [String] = ["Games", "Additional Models", "Accessories"]
	
	override func viewDidLoad() {
		super.viewDidLoad()
		self.view.backgroundColor = UIColor(patternImage: #imageLiteral(resourceName: "carbonBackground"))
		tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
		tableView.separatorInset = .init(top: 8, left: 5, bottom: 8, right: 5)
	}
	
	override func viewWillAppear(_ animated: Bool) {
		super.viewWillAppear(animated)
		tableView.reloadRows(at: [], with: .top)
	}
	
	override func numberOfSections(in tableView: UITableView) -> Int {
		return 1
	}
	
	override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		return options.count
	}
	
	override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		let row = indexPath.row
		
		let cell = UITableViewCell(style: .default, reuseIdentifier: "cell")
		cell.backgroundColor = UIColor(white: 0.6, alpha: 0.4)
		cell.layer.borderWidth = 1
		cell.layer.cornerRadius = 10
		cell.selectionStyle = .none
		
		guard row < options.count else { return cell}
		cell.textLabel?.text = options[row]
		cell.textLabel?.font = UIFont.systemFont(ofSize: 30)
		cell.textLabel?.textAlignment = .center
		cell.textLabel?.textColor = .white
		return cell
	}
	
	override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
		let row = indexPath.row
		guard let console = console else { return }
		var vc: UIViewController?
		
		switch row {
		case 0: // Games
			vc = DetailViewController.instance(console)
			
		case 1: // Additional Models
			vc = AdditionalModelsViewController.instance(console)
			
		case 2: // Accessories
			vc = AccessoriesViewController.instance(console)
			
		default: break
		}
		
		guard let vc = vc else { return }
		navigationController?.pushViewController(vc, animated: true)
	}
	
	override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
		return 120
	}
	
	override func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
		cell.transform = CGAffineTransform(translationX: 0, y: self.view.frame.height)
		UIView.animate(withDuration: 0.5) {
			cell.transform = .identity
		}
	}
}
