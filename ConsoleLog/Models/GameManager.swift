//
//  GameManager.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 8/31/19.
//  Copyright © 2019 PennDOT. All rights reserved.
//

import Foundation
import CoreData

class GameManager: GenericManager {
    
    static var shared: GameManager {
        if AppDelegate.gShared == nil {
            AppDelegate.gShared = GameManager()
        }
        return AppDelegate.gShared ?? GameManager()
    }
    
    func addNewGame(withName name: String, to console: Console, completion: (_ error: String?) -> Void)  {
        do {
            let game = try Game.createGame(withName: name)
            console.addToGames(game)
            completion(nil)
        } catch let error {
            completion(error.localizedDescription)
        }
    }
    
    func addNewGame(from dict: [String:Any], to console: Console, completion: (_ error: String?) -> Void) {
        do {
            let game = try Game.createGame(from: dict)
            
            if !console.doesGameExist(game) {
                console.addToGames(game)
            } else {
                deleteGame(game) { error in
                    if error == nil {
                        completion("Game: \(game.name ?? "") Already exists for Console: \(console.name ?? "")")
                    } else {
                        completion("Unable delete Game: \(game.name ?? "")")
                    }
                }
            }
        } catch let error {
            completion(error.localizedDescription)
        }
    }
    
    func addNewGame(_ game: Game, to console: Console, completion: (_ error: String?) -> Void) {
        console.addToGames(game)
        saveData(completion)
    }
    
    func updateGame(_ game: Game, to console: Console, completion: (_ error: String?) -> Void) {
        guard console.doesGameExist(game) else {
            completion("Error: Game does not exist")
            return
        }
        var consoleGames = console.gamesArray
        
        guard let index = consoleGames.firstIndex(where: {$0.name == game.name}) else {
            completion("Game not found for console: ")
            return
        }
        
        consoleGames[index] = game
        console.games = NSSet(array: consoleGames)
        
        saveData(completion)
    }
    
    func deleteGame(_ game: Game, from console: Console, completion: (_ error: String?) -> Void) {
        var games = console.gamesArray
        if let index = games.firstIndex(where: {$0.name == game.getName() }) {
            games.remove(at: index)
            console.games = NSSet(array: games)
        }
        
        deleteGame(game, completion: completion)
    }
    
    func deleteGame(_ game: Game, completion: (_ error: String?) -> Void) {
        guard let context = AppDelegate.shared.managedObjectContext else {
            completion("No Context Set")
            return
        }
        
        context.delete(game)
        saveData(completion)
    }
    
    func getAllGames(for console: Console) -> [Game] {
        return console.gamesArray
    }
    
    func getAllGameNames(from console: Console) -> [String] {
        return getAllGames(for: console)
            .map({$0.name ?? ""})
            .filter({$0 != ""})
    }
    
    class func doesGameExist(_ game: Game) -> Bool {
        guard let gameName = game.name?.trim() else { return false }
        guard let console = game.console else { return false }
        return doesGameExist(withName: gameName, for: console)
    }
    
    class func doesGameExist(_ game: Game, for console: Console) -> Bool {
        return console.doesGameExist(game)
    }
    
    class func doesGameExist(withName gameName: String, for console: Console) -> Bool {
        guard let consoleName = console.name else { return false }
        guard let ctx = AppDelegate.shared.managedObjectContext else {
            print("managedObjectContext was nil")
            return false
        }
        
        let pred = NSPredicate(format: "%K == %@", Game.Attributes.name, gameName)
        let found = Game.BasicCore.matching(predicate: pred, context: ctx)
        return found.filter({$0.console?.name == consoleName}).count > 0
    }
    
}
