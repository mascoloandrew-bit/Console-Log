//
//  StatsViewController.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 3/22/20.
//

import Foundation
import UIKit

class StatsViewController : UIViewController {
	
	@IBOutlet weak var uniqueDeviceLbl: UILabel!
	@IBOutlet weak var totalDeviceLbl: UILabel!
	@IBOutlet weak var totalGamesLbl: UILabel!
	@IBOutlet weak var viewSegment: UISegmentedControl!
	@IBOutlet weak var tableView: UITableView!
	
	enum ViewTypes: Int {
		case counts = 0
		case history
		case versions
	}
	
	var viewType: ViewTypes = .counts
	
	var viewModel: StatsViewModel? {
		didSet {
			uniqueDeviceLbl.text = viewModel?.numberOfUniqueDevices.description
			totalDeviceLbl.text = viewModel?.totalNumberOfDevices.description
			totalGamesLbl.text = viewModel?.totalNumberOfGames.description
		}
	}
	
	override func viewDidLoad() {
		super.viewDidLoad()
		
		setup()
	}
	
	func setup() {
		viewModel = StatsViewModel()
		tableView.backgroundColor = .clear
		tableView?.bounces = false
		tableView?.allowsSelection = false
		tableView?.sectionHeaderHeight = 0
		tableView?.sectionFooterHeight = 0
		tableView?.register(UITableViewCell.self, forCellReuseIdentifier: "countCell")
		tableView?.register(UITableViewCell.self, forCellReuseIdentifier: "historyCell")
		tableView?.register(UITableViewCell.self, forCellReuseIdentifier: "basicCell")
		
		view.backgroundColor = UIColor(patternImage: #imageLiteral(resourceName: "carbonBackground"))
		
		navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(dismissView))
	}
	
	@objc func dismissView() {
		dismiss(animated: true, completion: nil)
	}
	
	@IBAction func segmentDidChange(_ sender: UISegmentedControl) {
		viewType = ViewTypes(rawValue: sender.selectedSegmentIndex) ?? .counts
		tableView.reloadData()
	}
}

extension StatsViewController: UITableViewDataSource, UITableViewDelegate {
	func numberOfSections(in tableView: UITableView) -> Int {
		switch viewType {
		case .counts: return 1
		case .history: return viewModel?.numberOfDates ?? 0
		case .versions: return viewModel?.allConsoles.count ?? 0
		}
	}
	
	func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		guard let vm = viewModel else { return 0 }
		switch viewType {
		case .counts:
			return vm.allConsoles.count
			
		case .history:
			let objects = vm.sortedObjectDates()
			guard section < objects.count else { return 0 }
			let objDate = objects[section]
			return vm.numberOfObjects(for: objDate)
			
		case .versions:
			let consoles = vm.sortedConsoles
			let console = consoles[section]
			return vm.getVersions(console).count
		}
		
	}
	
	func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
		guard let vm = viewModel else { return nil }
		
		switch viewType {
		case .counts:
			return nil
			
		case .history:
			let view = UIView()
			view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
			let label = UILabel()
			
			let objects = vm.sortedObjectDates()
			guard section < objects.count else { return nil }
			let objDate = objects[section]
			
			label.text = objDate.as_MMddyyyy_hha_String()
			label.textAlignment = .center
			label.textColor = .white
			label.font = UIFont.boldSystemFont(ofSize: 26)
			label.backgroundColor = UIColor(patternImage: #imageLiteral(resourceName: "carbonBackground"))
			
			let divider = UIView()
			divider.backgroundColor = .white
			view.addSubviews([label, divider])
			
			label.anchor(topAnchor: view.topAnchor, rightAnchor: view.rightAnchor, bottomAnchor: nil, leftAnchor: view.leftAnchor)
			divider.anchor(topAnchor: label.bottomAnchor, rightAnchor: view.rightAnchor, bottomAnchor: view.bottomAnchor, leftAnchor: view.leftAnchor, sizeConstants: .init(width: 0, height: 2))
			
			return view
			
		case .versions:
			let view = UIView()
			view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
			
			let consoles = vm.sortedConsoles
			let console = consoles[section]
			let label = UILabel()
			label.text = console.name
			label.textAlignment = .center
			
			let divider = UIView()
			divider.backgroundColor = .white
			view.addSubviews([label, divider])
			
			label.anchor(topAnchor: view.topAnchor, rightAnchor: view.rightAnchor, bottomAnchor: nil, leftAnchor: view.leftAnchor)
			divider.anchor(topAnchor: label.bottomAnchor, rightAnchor: view.rightAnchor, bottomAnchor: view.bottomAnchor, leftAnchor: view.leftAnchor, sizeConstants: .init(width: 0, height: 2))
			
			return view
		}
	}
	
	func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		let section = indexPath.section
		let row = indexPath.row
		
		switch viewType {
		case .counts:
			let cell = UITableViewCell(style: .value1, reuseIdentifier: "countCell")
			var allConsoles = viewModel?.allConsoles ?? []
			allConsoles.sort(by: {$0.gamesArray.count > $1.gamesArray.count })
			
			guard row < allConsoles.count else { return cell }
			
			let console = allConsoles[row]
			
			cell.textLabel?.textColor = .white
			cell.textLabel?.numberOfLines = 1
			
			cell.detailTextLabel?.textColor = .yellow
			
			cell.backgroundColor = .clear
			cell.contentView.backgroundColor = .clear
			cell.imageView?.contentMode = .scaleAspectFit
			
			guard let name = console.name else { return cell }
			
			cell.textLabel?.text = name
			cell.detailTextLabel?.text = console.gamesArray.filter({$0.owned == true}).count.description
			if let imgData = console.image as Data? { cell.imageView?.image = UIImage(data: imgData)?.resizeImage(.init(width: 64, height: 64)) }
			return cell
			
		case .history:
			let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "historyCell")
			
			guard let objects = viewModel?.sortedObjectDates() else { return cell }
			guard section < objects.count else { return cell }
			let objDate = objects[section]
			
			guard let objsForDate = viewModel?.getObjects(for: objDate) else { return cell }
			
			guard row < objsForDate.count else { return cell }
			
			let object = objsForDate[row]
			
			cell.textLabel?.textColor = .white
			cell.textLabel?.numberOfLines = 2
			
			cell.detailTextLabel?.textColor = .white
			
			cell.backgroundColor = .clear
			cell.contentView.backgroundColor = .clear
			cell.imageView?.contentMode = .scaleAspectFit
			
			if let console = object as? Console, let name = console.name {
				cell.textLabel?.text = name
				cell.detailTextLabel?.text = "Console"
				if let imgData = console.image as Data? { cell.imageView?.image = UIImage(data: imgData)?.resizeImage(.init(width: 32, height: 32)) }
				return cell
			} else if let game = object as? Game, let name = game.name {
				cell.textLabel?.text = name
				cell.detailTextLabel?.text = "Game"
				if let imgData = game.console?.image as Data? { cell.imageView?.image = UIImage(data: imgData)?.resizeImage(.init(width: 64, height: 64)) }
				return cell
			}
			
			cell.textLabel?.text = "Unknown"
			cell.detailTextLabel?.text = ""
			
			return cell
			
		case .versions:
			let emptyCell = UITableViewCell(frame: .zero)
			let allConsoles = viewModel?.sortedConsoles ?? []
			guard section < allConsoles.count else { return emptyCell }
			let console = allConsoles[section]
			
			let versions = viewModel?.getVersions(console) ?? []
			let cell = UITableViewCell(style: .default, reuseIdentifier: "basicCell")
			guard row < versions.count else { return emptyCell }
			cell.textLabel?.text = versions[row]
			return cell
		}
		
	}
	
	func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
		return 60
	}
	
	func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
		return 44
	}
	
	func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
		switch viewType {
		case .counts: return 0
		case .history: return 30
		case .versions: return 30
		}
	}
	
	func tableView(_ tableView: UITableView, estimatedHeightForHeaderInSection section: Int) -> CGFloat {
		switch viewType {
		case .counts: return 0
		case .history: return 30
		case .versions: return 30
		}
	}
}
