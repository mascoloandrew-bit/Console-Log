//
//  DetailViewModel.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 1/15/22.
//

import Foundation

class DetailViewModel {
    let consoleManager = ConsoleManager.shared
    let gameManager = GameManager.shared
    
    var console: Console? = nil
    var games: [Game] = []
    var tog = false
    
    var filteredTableData: [Game]? = nil
    var reloadBlock: (() -> Void)?
    var gameType: Int = 0 {
        didSet {
            reloadBlock?()
        }
    }
    
    var isSearching: Bool = false
    var searchedText: String? = nil {
        didSet {
            guard let text = searchedText else {
                isSearching = false
                filteredTableData = nil
                reloadBlock?()
                return
            }
            
            filteredTableData = games.filter({
                game in
                guard let name = game.name?.lowercased() else { return false }
                return name.contains(text.lowercased())
            })
            isSearching = true
            reloadBlock?()
        }
    }
    
    init(console: Console?) {
        self.console = console
    }
    
    func getGamesList() {
        guard searchedText == nil else {
			if gameType == 0 {
				filteredGames = filteredTableData?.filter({ $0.packaging != "Digital" }) ?? []
			} else {
				filteredGames = filteredTableData?.filter({ $0.packaging == "Digital" }) ?? []
			}
			return
        }
		
		if gameType == 0 {
			filteredGames = games.filter({ $0.packaging != "Digital" })
		} else {
			filteredGames = games.filter({ $0.packaging == "Digital" })
		}
		
		guard let items = NSSet(array: filteredGames.compactMap({ $0.name?.first?.description })).allObjects as? [String] else { return }
		
		sectionTitles = items.sorted(by: {$0 < $1 })
    }
    
    var sectionTitles: [String] = []
	var filteredGames: [Game] = []
    var hasDigitalGames: Bool {
        return games.contains(where: {$0.packaging == "Digital"})
    }
    
    func refreshGames() {
        guard let console = console else { return }
        
        self.console = consoleManager.refreshConsole(withName: console.getName())
        
        guard let con = self.console else { return }
        
        games = con.games?.allObjects as? [Game] ?? []
	
        sortedGames()
    }
    
    func sortedGames() {
        games = games.sorted(by: {$0.name! < $1.name!})
    }
    
    func addNewObject(_ name: String, completion: ()->Void) {
        // Secondary Defense
        guard let console = console else { return }
        gameManager.addNewGame(withName: name, to: console, completion: { _ in
            refreshGames()
            reloadBlock?()
            //updateTitle()
            completion()
        })
    }
    
    func removeData(for indexPath: IndexPath) {
        let row = indexPath.row
        let section = indexPath.section
        
        guard section < sectionTitles.count else { return }
        
        let sTitle = sectionTitles[section]
        let allGames = filteredGames.filter({$0.name?.first?.description == sTitle})
        
        guard row < allGames.count else { return }
        
        let game = allGames[row]
        guard
            let console = console,
            let gName = game.name,
            let cName = console.name
            else { return }
        
        guard let topVC = AppDelegate.shared.getTopViewController() else { return }
        
        Alert().showAlertMSG("Are you sure you want to delete \(gName), from your \(cName) list of Game?", OK_Btn:"Yes", OK_Style: .destructive, OK_Handler: {
            [weak self] _ -> Void in
            
            guard let me = self else { return }
            
            me.gameManager.deleteGame(game, from: console, completion: { _ in
                me.refreshGames()
                me.reloadBlock?()
                //me.updateTitle()
            })
            
            }, Cancel_Btn: "No", View: topVC)
    }
}
