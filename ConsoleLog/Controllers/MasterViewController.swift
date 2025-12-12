//
//  MasterViewController.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 10/2/17.
//  Copyright © 2017 PennDOT. All rights reserved.
//

import UIKit
import CoreData
import WatchConnectivity

@objc protocol removeCellDelegate: AnyObject {
    @objc optional func removeCollectionCell(_ cell: UICollectionViewCell)
    @objc optional func removeTableCell(_ cell: UITableViewCell)
}

enum ViewMode: Int {
    case split = 1
    case all
	case family
}

class MasterViewController: UICollectionViewController, NSFetchedResultsControllerDelegate, UISplitViewControllerDelegate {
    
    var viewModel: MasterViewModel?
    
    fileprivate var watchSession: WCSession?
    var detailViewController: DetailViewController? = nil
    var managedObjectContext: NSManagedObjectContext? = nil {
        didSet {
            collectionView?.reloadData()
        }
    }
    var tog = false
    var selectedCell:[Console: Bool] = [:]
    var currentConsoleIndex = -1
    var timer: Timer?
    var viewMode:ViewMode = .all {
        didSet {
            collectionView?.reloadData()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        viewModel = MasterViewModel()
        
        // Do any additional setup after loading the view, typically from a nib.
        navigationItem.leftBarButtonItem = UIBarButtonItem(image: #imageLiteral(resourceName: "cog"), style: .done, target: self, action: #selector(viewSettings(_:)))
        
        let addButton = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(insertNewObject(_:)))
        
        let searchButton = UIBarButtonItem(barButtonSystemItem: .search, target: self, action: #selector(searchGame(_:)))
        
        navigationItem.rightBarButtonItems = [addButton, searchButton]
        
        if let split = splitViewController {
            let controllers = split.viewControllers
            detailViewController = (controllers[controllers.count-1] as! UINavigationController).topViewController as? DetailViewController
        }
        
        viewMode = viewModel?.mode ?? ViewMode.all
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel?.refreshConsoles()
        collectionView?.backgroundColor = UIColor(patternImage: #imageLiteral(resourceName: "carbonBackground"))
        
        watchSession = WCSession.default
        watchSession?.delegate = self
        watchSession?.activate()
        
        syncData()
        
        collectionView?.reloadData()
    }
    
    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        collectionView?.reloadData()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.title = "Consoles"
    }
    
    func forceRefresh() {
        viewModel?.refreshConsoles()
        collectionView.reloadData()
    }
}

extension MasterViewController {
    
    @objc func searchGame(_ sender: Any) {
        let vc = InputViewController.instance("Search Game Name")
        vc.delegate = self
        vc.type = .search
        vc.gameName = ""
        vc.modalPresentationStyle = .fullScreen
        
        present(vc, animated: true, completion: nil)
    }
    
	@objc func familyMode() {
		viewMode = .family
		viewModel?.mode = .family
	}
	
    @objc func splitMode() {
        viewMode = .split
        viewModel?.mode = .split
    }
    
    @objc func allMode() {
        viewMode = .all
        viewModel?.mode = .all
    }
    
    @objc func viewOtherSettings() {
        let vc = SettingViewController.instance()
        navigationController?.pushViewController(vc, animated: true)
    }
    
    @objc func insertNewObject(_ sender: Any) {
        let vc = InputViewController.instance("Enter Console Name")
        vc.delegate = self
        vc.modalPresentationStyle = .formSheet
        vc.preferredContentSize = CGSize(width: 300, height: 400)
        
        present(vc, animated: true, completion: nil)
    }
    
    func removeObjects() {
        tog = !tog
        
        collectionView?.visibleCells.forEach({
            cell in
            guard let cell = cell as? custCollectionViewCell else { return }
            
            tog ? cell.startWobble() : cell.stopWobble()
        })
    }

    @objc func syncData() {
        guard buildWatchData() == true else {
            print("Unable to Sync Data to Watch")
            return
        }
    }
    
    func buildWatchData() -> Bool {
        guard let data = viewModel?.getAllConsoleNames() else { return false }
        sendDictionary([SharedData.consoleList: data])
        return true
    }
    
    private func sendDictionary(_ dict: [String: Any]) {
        guard let ws = watchSession else { return }
        guard ws.isWatchAppInstalled else { return }
        
        let state = ws.activationState
        if state == WCSessionActivationState.activated {
            do {
                try ws.updateApplicationContext(dict)
            } catch {
                print("Error sending dictionary \(dict) to Apple Watch!")
            }
        } else {
            ws.activate()
            title = "State: \(state.rawValue == 0 ? "Not Actived" : "Inactive" )"
            delay(2, {
                [weak self] in
                self?.title = "Consoles"
            })
        }
    }
    
    @objc func viewSettings(_ sender: UIBarButtonItem) {
        let dataHandlers = ListObject(sectionName: "Data", items: [
            ListItem(itemDescription: "Sync To Watch", action: #selector(syncData)),
            ListItem(itemDescription: "Settings", action: #selector(viewOtherSettings))
        ])
        
        let viewHandlers = ListObject(sectionName: "View", items: [
            ListItem(itemDescription: "Split", action: #selector(splitMode)),
			ListItem(itemDescription: "Family", action: #selector(familyMode)),
            ListItem(itemDescription: "All", action: #selector(allMode))
        ])
        
        let items = [dataHandlers, viewHandlers]
        let total = items.map({$0.items.count}).reduce(0, +) + items.count
        let vc = ListBox.instance(items, delegate: self)
        vc.modalPresentationStyle = .popover
        vc.preferredContentSize = CGSize(width: 180, height: total * 44)
        
        if let ppc = vc.popoverPresentationController {
            ppc.delegate = self
            ppc.barButtonItem = sender
            ppc.permittedArrowDirections = .up
        }
        
        present(vc, animated: true, completion: nil)
    }
    
    // MARK: - Segues
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == "showDetail" else {  return  }
        
        self.setupDetailScreen(segue)
    }
    
    func setupDetailScreen(_ segue: UIStoryboardSegue? = nil) {
        guard let indexPath = collectionView?.indexPathsForSelectedItems?.first else { return }
        guard let item = viewModel?.item(for: indexPath) else { return }
        guard let controller = segue?.destination as? DetailViewController else { return }
        controller.console = item
        controller.navigationItem.leftBarButtonItem = splitViewController?.displayModeButtonItem
        controller.navigationItem.leftItemsSupplementBackButton = true
    }
}

extension MasterViewController {
    // MARK: - Collection View
    override func numberOfSections(in collectionView: UICollectionView) -> Int {
        return viewModel?.numberOfSections() ?? 1
    }
    
    override func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return viewModel?.numberOfItems(for: section) ?? 0
    }
    
    override func collectionView(_ collectionView: UICollectionView, shouldSelectItemAt indexPath: IndexPath) -> Bool {
        return !tog
    }
    
    override func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        
        if kind == UICollectionView.elementKindSectionHeader,
            let hView = collectionView.dequeueReusableSupplementaryView(ofKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "headerCell", for: indexPath) as? custCollectionHeaderViewCell {
            
            if viewMode == .all {
                hView.label.text = "ALL: \(viewModel?.consoles.count ?? 0)"
            } else {
				let title = viewModel?.title(for: indexPath.section) ?? ""
				let splitMode = viewModel?.mode == .split
				hView.label.text = "\(title)\(splitMode ? "s" : ""): \(viewModel?.numberOfItems(for: indexPath.section) ?? 0)"
            }
		
            return hView
        } else {
            
            let fView = collectionView.dequeueReusableSupplementaryView(ofKind: UICollectionView.elementKindSectionFooter, withReuseIdentifier: "footerCell", for: indexPath) as! custCollectionFooterViewCell
            
            let totalGames = viewModel?.getTotalGameCount() ?? 0
            let count = viewModel?.getTotalConsoleCount() ?? 0
            
            var consoleString = ""
            if count == 0 { consoleString = "No Console" }
            else { consoleString = "All: \(count.description)" }
            
            guard (viewMode == .all) || (indexPath.section == (collectionView.numberOfSections - 1))
                else { fView.label.text = ""; return fView }
            
            fView.label.text = "\(consoleString) - Total Games: \(totalGames)"
            
            return fView
        }
        
    }
    
    override func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Cell", for: indexPath) as! custCollectionViewCell
        
        guard let item = viewModel?.item(for: indexPath) else { return cell }
        
        cell.deleteBtn.isHidden = true
        cell.tag = indexPath.item
        cell.delegate = self
        cell.contentView.backgroundColor = .black
        
        let interaction = UIContextMenuInteraction(delegate: self)
        cell.addInteraction(interaction)
        
        configureCell(cell, withConsole: item)
        
        guard let isSelected = selectedCell[item], isSelected == true else { return cell }
        cell.layer.borderWidth = 4
        
        return cell
    }
    
    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let cell = collectionView.cellForItem(at: indexPath) as? custCollectionViewCell else { return }
        guard let item = viewModel?.item(for: indexPath) else { return }
        
        selectedCell.forEach {
            console, _ in
            selectedCell[item] = false
            cell.layer.borderWidth = 2
            cell.setNeedsDisplay()
        }
        
        if selectedCell[item] == nil { selectedCell[item] = true }
        cell.layer.borderWidth = 4
        cell.setNeedsDisplay()
		
		let vc = OptionsViewController.instance(item)
		navigationController?.pushViewController(vc, animated: true)
    }
    
    override func collectionView(_ collectionView: UICollectionView, didDeselectItemAt indexPath: IndexPath) {
        guard let cell = collectionView.cellForItem(at: indexPath) as? custCollectionViewCell else { return }
        guard let item = viewModel?.item(for: indexPath) else { return }
        selectedCell[item] = false
        
        cell.layer.borderWidth = 2
        cell.setNeedsDisplay()
    }
    
    func configureCell(_ cell: custCollectionViewCell, withConsole console: Console) {
        cell.cellLabel.text = console.name
        if let img = console.image as Data? {
            cell.cellImage.image = UIImage.init(data: img)
        } else {
            cell.cellImage.image = #imageLiteral(resourceName: "UnknownImg")
        }
        cell.layer.borderWidth = 2
        cell.layer.borderColor = AppDelegate.shared.primaryColor.cgColor
        cell.layer.cornerRadius = 10
    }
    
}

extension MasterViewController {
    func updateCell(at location: CGPoint) {
        guard let collectionView = collectionView else { return }
        guard let indexPath = collectionView.indexPathForItem(at: location) else { return }
        guard let item = viewModel?.item(for: indexPath) else { return }
        
        let vc = Storyboards.Main_Storyboard.forceTouchVC_ViewController()
        vc.console = item
        vc.hideFieldsForPreview = false
    
        let nav = UINavigationController(rootViewController: vc)
        nav.modalPresentationStyle = .fullScreen
        
        present(nav, animated: true, completion: nil)
    }
    
    func deleteCell(at location: CGPoint) {
        guard let collectionView = collectionView else { return }
        guard let indexPath = collectionView.indexPathForItem(at: location) else { return }
        guard let cell = collectionView.cellForItem(at: indexPath) else { return }
        removeCollectionCell( cell )
    }
}

extension MasterViewController: passBackDelegate {
    func setPackaging(_ game: Game?, packaging: String?) {
        
    }
    
    func passBackName( _ name: String) {
        viewModel?.addNewObject(name, completion: {
            [weak self] in
            self?.viewModel?.refreshConsoles()
            self?.collectionView?.reloadData()
        })
        
        Alert().showAlertMSG("Want to add another console?", OK_Btn:"Yes", OK_Handler: {
            [unowned self] (action:UIAlertAction?) -> Void in
            self.insertNewObject(self)
            }, Cancel_Btn: "No", View: self)
    }
    
    func replaceName( _ oldName: String, _ newName: String, _ images: [String]?) {
        
    }
    
    func changeNumOfPlayers(_ game: Game?, _ players: Int16) {
        
    }
    
    func setGenres(_ game: Game?, genres:[String]) { }
	func setOwned(_ game: Game?, owned: Bool) { }
	
    func didDismiss() {
        viewModel?.refreshConsoles()
        collectionView.reloadData()
    }
}

extension MasterViewController: removeCellDelegate {
    func removeCollectionCell(_ cell: UICollectionViewCell) {
        guard let indexPath = collectionView?.indexPath(for: cell)
            else { print("Unable to get IndexPath for cell: \(cell)"); return }
        
        guard let context = AppDelegate.shared.managedObjectContext else { return }
        
        guard let item = viewModel?.item(for: indexPath) else { return }
        
        Alert().showAlertMSG("Are you sure you want to delete \(item.name ?? "Error"), from your list of Console?", OK_Btn:"Yes", OK_Style: .destructive, OK_Handler: {
            [unowned self] (action:UIAlertAction?) -> Void in
            context.delete(item)
            
            do {
                try context.save()
            } catch {
                let nserror = error as NSError
                print("Unresolved error \(nserror), \(nserror.userInfo)")
            }
            
            self.viewModel?.refreshConsoles()
            self.collectionView?.reloadData()
            
            }, Cancel_Btn: "No", View: self)
    }
}

extension MasterViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = min(120, (collectionView.frame.size.width / 3) - 16)
        return CGSize(width: width, height: width * (4/3))
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 5.0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 4.0
    }
}

extension MasterViewController: WCSessionDelegate {
    
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        print("Session activation did complete")
    }
    
    public func sessionDidBecomeInactive(_ session: WCSession) {
        print("session did become inactive")
    }
    
    public func sessionDidDeactivate(_ session: WCSession) {
        print("session did deactivate")
    }
    
    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String : Any]) {
        print("Received", applicationContext)
        guard let consoles = viewModel?.consoles else { return }
        
        DispatchQueue.main.async { [unowned self] in
            
            if let receivedData = applicationContext[SharedData.dataRequest] as? String {
                guard let console = consoles.first(where: {$0.name == receivedData}) else { return }
                
                let gameList: [String] = console.gamesArray.compactMap({ $0.name }).filter({ !$0.isEmpty })
                
                let data = [SharedData.dataSent: ["consoleName": receivedData, SharedData.gameList: gameList]]
                
                self.sendDictionary(data)
                
            } else if let receivedData = applicationContext[SharedData.sendNext] as? Bool {
                if receivedData == true {
                    self.timer?.invalidate()
                    self.currentConsoleIndex = -1
                    self.timer = Timer.scheduledTimer(timeInterval: 2, target: self, selector: #selector(self.sendNextConsoleData), userInfo: nil, repeats: true)
                }
            }
        }
    }
}

extension MasterViewController {
    @objc func sendNextConsoleData() {
        guard let consoles = viewModel?.consoles else { return }
        
        currentConsoleIndex += 1
        guard currentConsoleIndex < consoles.count else {
            timer?.invalidate()
            currentConsoleIndex = -1
            sendDictionary(["done" : true])
            self.title = "Consoles"
            return
        }
        self.title = "Syncing \(currentConsoleIndex) of \(consoles.count)"
        print("currentConsoleIndex", currentConsoleIndex)
        
        let console = consoles[currentConsoleIndex]
        
        let gameList: [String] = console.gamesArray.compactMap({ $0.name }).filter({ !$0.isEmpty })
        
        let data = [SharedData.receivedNext: ["consoleName": console.name ?? "", SharedData.gameList: gameList]]
        sendDictionary(data)
    }
    
}

extension MasterViewController: ListBoxDelegate, UIPopoverPresentationControllerDelegate {
    func selectionMade(_ sender: ListBox, selectedValue: NSObject) {
        let allItems = sender.listObjects?.flatMap({$0.items}) ?? []
        guard let item = allItems.first(where: {$0.itemValue == selectedValue}) else { return }
        perform(item.action)
    }
    
    func adaptivePresentationStyle(for controller: UIPresentationController, traitCollection: UITraitCollection) -> UIModalPresentationStyle {
        return UIModalPresentationStyle.none
    }
}

extension MasterViewController: UIContextMenuInteractionDelegate{
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configurationForMenuAtLocation location: CGPoint) -> UIContextMenuConfiguration? {
        let correctLocation = interaction.location(in: collectionView)
        
        let configuration = UIContextMenuConfiguration(identifier: nil, previewProvider: nil) {
            [weak self] actions -> UIMenu? in
            guard let me = self else { return nil }
            
            let update = UIAction(title: "Update", image: UIImage(systemName: "tray.and.arrow.down.fill"), identifier: nil) { action in
                print(location)
                me.updateCell(at: correctLocation)
            }
            
            let delete = UIAction(title: "Delete", image: UIImage(systemName: "trash.fill"), identifier: nil) { action in
                // whatever
                me.deleteCell(at: correctLocation)
            }
            
            return UIMenu(title: "Menu", image: nil, identifier: nil, children:[update, delete])
        }
        
        return configuration
    }
}
