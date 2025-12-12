//
//  DetailViewController.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 10/2/17.
//  Copyright © 2017 PennDOT. All rights reserved.
//

import UIKit
import CoreData
import AVFoundation
import Speech

class DetailViewController: UIViewController, NSFetchedResultsControllerDelegate {
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var noItemsLbl: UILabel!
	@IBOutlet weak var itemImage: UIImageView! {
		didSet {
			itemImage?.layer.cornerRadius = 5
			itemImage?.clipsToBounds = true
		}
	}
    @IBOutlet weak var imageHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var typeSegment: UISegmentedControl!
    @IBOutlet weak var searchBar: UITextField!
    
    var viewModel: DetailViewModel?
    var console: Console? = nil
    
	static func instance(_ console: Console) -> DetailViewController {
		let vc = Storyboards.Main_Storyboard.detailView_ViewController()
		vc.console = console
		vc.title = console.name
		vc.viewModel = DetailViewModel(console: console)
		return vc
	}
	
    func configureView() {
        view.backgroundColor = UIColor(patternImage: #imageLiteral(resourceName: "carbonBackground"))
        setupTableView()
        noItemsLbl.textColor = AppDelegate.shared.primaryColor
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        tableView.register(DetailViewCell.self, forCellReuseIdentifier: "cell")
        tableView.backgroundColor = .clear
        tableView.sectionHeaderTopPadding = 0
        tableView.sectionFooterHeight = 0
        
        let addBtn = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(insertNewObject(_:)))
        
        self.navigationItem.rightBarButtonItems = [addBtn]
        configureView()
        
        searchBar.delegate = self
        searchBar.addTarget(self, action: #selector(textFieldDidChange(_:)), for: [.valueChanged, .editingChanged])
        typeSegment.isHidden = true
		
		viewModel?.reloadBlock = {
			[weak self] in
			guard let self = self else { return }

			self.viewModel?.refreshGames()
			self.viewModel?.getGamesList()
			self.typeSegment.isHidden = !(self.viewModel?.hasDigitalGames ?? false)
			self.tableView.reloadData()
			self.updateTitle()
		}
		
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
		viewModel?.reloadBlock?()
		
        if viewModel?.console == nil {
            noItemsLbl.text = "No Console Selected"
        } else {
            noItemsLbl.text = "No Game Added"
        }
        
        if let image = viewModel?.console?.image as Data? {
            itemImage.image = UIImage.init(data: image)
        }
        
        noItemsLbl?.isHidden = (viewModel?.games.count ?? 0) > 0
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        tableView.setNeedsLayout()
    }
    
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        guard let windowScene = AppDelegate.shared.window?.windowScene else { return }
        let height:CGFloat = windowScene.interfaceOrientation.isPortrait ? 116 : 0
        imageHeightConstraint?.constant = height
    }
    
    func setupTableView() {
        tableView.isHidden = true
        tableView.backgroundColor = .clear
        tableView.tableFooterView = UIView.init(frame: .zero)
        tableView.separatorColor = AppDelegate.shared.primaryColor
        tableView.sectionIndexColor = AppDelegate.shared.primaryColor
        tableView.bounces = false
    }
    
    @IBAction func segmentDidChange(_ sender: UISegmentedControl) {
        viewModel?.gameType = sender.selectedSegmentIndex
		viewModel?.getGamesList()
    }
    
    @objc func insertNewObject(_ sender: Any) {
        guard viewModel?.console != nil else {
            Alert().showAlertMSG("Please Select A Console", OK_Btn:"OK", View: self)
            return
        }
        
        let vc = InputViewController.instance("Enter Game Name")
        vc.delegate = self
        vc.modalPresentationStyle = .formSheet
        if UIDevice.current.userInterfaceIdiom == .pad {
            vc.preferredContentSize = CGSize(width: 300, height: 400)
        } else {
            vc.preferredContentSize = CGSize(width: 300, height: 500)
        }
        
        present(vc, animated: true, completion: nil)
    }
    
    func updateTitle() {
        let count = viewModel?.games.count ?? 0
        if let name = viewModel?.console?.name {
            title = count.description + ": " + name + " Game" + ((count > 1) || (count == 0) ? "s" : "")
        } else {
            title = viewModel?.console?.name ?? ""
        }
    }
}

extension DetailViewController: passBackDelegate {
    func passBackName( _ name: String) {
        viewModel?.addNewObject(name) { [weak self] in
            guard let me = self else { return }
            
            Alert().showAlertMSG("Want to add another game?", OK_Btn:"Yes", OK_Handler: {
                (action:UIAlertAction?) -> Void in
                me.insertNewObject(me)
            }, Cancel_Btn: "No", View: me)
            
            me.viewModel?.gameManager.saveData() { _ in
                me.viewModel?.reloadBlock?()
            }
        }
    }
    
    func changeNumOfPlayers(_ game: Game?, _ players: Int16) {
        guard let game = game else { return }
        let nGame = viewModel?.games.first(where: { $0.name == game.getName() })
        
        nGame?.setNumberOfPlayers(players)
        
        viewModel?.gameManager.saveData() { [weak self] _ in
            self?.viewModel?.reloadBlock?()
        }
    }
    
    func setGenres(_ game: Game?, genres:[String]) {
        guard let game = game else { return }
        let nGame = viewModel?.games.first(where: { $0.name == game.getName() })
        
        nGame?.genre = genres
        
        viewModel?.gameManager.saveData() { [weak self] _ in
            self?.viewModel?.reloadBlock?()
        }
    }
    
    func setPackaging(_ game: Game?, packaging:String?) {
        guard let game = game else { return }
        let nGame = viewModel?.games.first(where: { $0.name == game.getName() })
        
        nGame?.packaging = packaging
        
        viewModel?.gameManager.saveData() { [weak self] _ in
            self?.viewModel?.reloadBlock?()
        }
    }
    
    func replaceName( _ oldName: String, _ newName: String, _ images: [String]?) {
        let game = viewModel?.games.first(where: { $0.name == oldName })
        
        guard game != nil else { print("No game found for name: \(oldName)"); return }
        
        game?.name = newName
        game?.imagePaths = images
        
        viewModel?.gameManager.saveData() { [weak self] _ in
            self?.viewModel?.reloadBlock?()
        }
    }

	func setOwned(_ game: Game?, owned: Bool) {
		guard let game = game else { return }
		let nGame = viewModel?.games.first(where: { $0.name == game.getName() })
		nGame?.owned = owned
		
		viewModel?.gameManager.saveData() { [weak self] _ in
			self?.viewModel?.reloadBlock?()
		}
	}
}

extension DetailViewController: removeCellDelegate {
    
    func removeTableCell(_ cell: UITableViewCell) {
        
        guard let indexPath = tableView.indexPath(for: cell) else {
            print("Unable to get IndexPath for cell: \(cell)")
            return
        }
        
        viewModel?.removeData(for: indexPath)
    }
}

extension DetailViewController: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        guard let vm = viewModel else { return 0 }
        let isSearching = vm.isSearching
        if isSearching { return 1 }
        
		let count = vm.sectionTitles.count
		guard count > 0 else { return 0 }
        return count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        guard let vm = viewModel else { return 0 }
        
        var count = 0
        let ftd = vm.filteredGames
        
        if vm.isSearching {
            count = ftd.count
        } else {
            guard section < vm.sectionTitles.count else { return 0}
            
            let gamesForSection = ftd.filter({ $0.name?.first?.description == vm.sectionTitles[section] })
            
            count = gamesForSection.count
            
            tableView.isHidden = false
        }
        
        return count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! DetailViewCell
        let row = indexPath.row
        let section = indexPath.section
        cell.backgroundColor = .clear
        cell.contentView.backgroundColor = .clear
        cell.selectionStyle = .none
        guard let vm = viewModel else { return cell }
        
        let game:Game!
        let ftd = vm.filteredGames
        
        if vm.isSearching {
            game = ftd[row]
        } else {
            guard section < vm.sectionTitles.count else { return cell }
            
            let gamesForSection = ftd.filter({ $0.name?.first?.description == vm.sectionTitles[section] })
            
            guard row < gamesForSection.count else { return cell }
            
            game = gamesForSection[row]
        }
    
        cell.game = game
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        guard let vm = viewModel else { return }
        
        let game:Game!
        let row = indexPath.row
        let section = indexPath.section
        let ftd = vm.filteredGames
        
        if vm.isSearching {
            game = ftd[row]
        } else {
            guard section < vm.sectionTitles.count else { return }
            
            let gamesForSection = ftd.filter({$0.name?.first?.description == vm.sectionTitles[section]})
            
            guard row < gamesForSection.count else { return }
            
            game = gamesForSection[row]
        }
        
        guard let gameName = game.name else { return }
        
        let vc = InputViewController.instance("Enter Game Name")
        vc.delegate = self
        vc.gameName = gameName
        vc.game = game
        if let imgs = game.imagePaths { vc.allImagePaths = imgs }
        vc.type = .replace
        vc.modalPresentationStyle = .formSheet
        
        if UIDevice.current.userInterfaceIdiom == .pad {
            vc.preferredContentSize = CGSize(width: 300, height: 300)
        } else {
            vc.preferredContentSize = CGSize(width: 300, height: 500)
        }
        
        present(vc, animated: true, completion: nil)
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        guard let vm = viewModel else { return false }
        return !vm.isSearching
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .normal, title: "Delete") {
            (action, view, block) in
            guard let cell = tableView.cellForRow(at: indexPath) else { return }
            self.removeTableCell(cell)
        }
        
        deleteAction.backgroundColor = .red
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 44
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 44
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 0
    }
}

extension DetailViewController {
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 44
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        guard let vm = viewModel else { return nil }
        guard section < vm.sectionTitles.count else { return nil }
        
        let count = tableView.numberOfRows(inSection: section).description
        
        let view = UIView()
		view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.backgroundColor = UIColor.init(white: 0.35, alpha: 1)
        
        let pLabel = UILabel()
        pLabel.text = vm.isSearching == false ? vm.sectionTitles[section] : "Found: \(count)"
        pLabel.textColor = AppDelegate.shared.primaryColor
        pLabel.textAlignment = .center
        pLabel.font = UIFont.boldSystemFont(ofSize: 20)
		pLabel.translatesAutoresizingMaskIntoConstraints = false
		
		let sLabel = UILabel()
		sLabel.text = "#: " + count
		sLabel.textColor = AppDelegate.shared.primaryColor
		sLabel.textAlignment = .left
		sLabel.font = UIFont.boldSystemFont(ofSize: 15)
		sLabel.isHidden = vm.isSearching
		sLabel.translatesAutoresizingMaskIntoConstraints = false
		
        view.addSubviews([pLabel, sLabel])
		
		pLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
		pLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor).isActive = true
		
		sLabel.leftAnchor.constraint(equalTo: view.leftAnchor, constant: 8).isActive = true
		sLabel.widthAnchor.constraint(equalToConstant: 44).isActive = true
		sLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor).isActive = true
        
        return view
    }
    
    internal func sectionIndexTitles(for tableView: UITableView) -> [String]? {
        guard let vm = viewModel else { return nil }

        if vm.isSearching { return nil }

        guard vm.sectionTitles.count > 3 else { return nil }

        return vm.sectionTitles
    }
}

extension DetailViewController: UITextFieldDelegate {
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.endEditing(true)
        return true
    }
    
    @objc func textFieldDidChange(_ textField: UITextField) {
        viewModel?.searchedText = textField.text
        
        if viewModel?.searchedText?.isEmpty ?? false {
            viewModel?.searchedText = nil
        }
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        
    }
}
