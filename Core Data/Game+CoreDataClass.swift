//
//  Game+CoreDataClass.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 8/12/18.
//  Copyright © 2018 PennDOT. All rights reserved.
//
//

import Foundation
import CoreData

@objc(Game)
public class Game: NSManagedObject {
    
    func getName() -> String {
        return self.name ?? "No Game Name"
    }
    
    func setName(_ name: String) -> Bool {
        self.name = name.trim()
        return true
    }
    
    func getNumberOfPlayers() -> Int16 {
        return self.numOfPlayers
    }
    
    func setNumberOfPlayers(_ players: Int16) {
        self.numOfPlayers = players
    }
    
    class func createGame(withName name: String) throws -> Game {
        guard let context = AppDelegate.shared.managedObjectContext else { throw Errors.noSetContext }
        
        let game = Game.BasicCore.create(context: context)
        
        game.name = name
        game.timeStamp = Date()
        
        return game
    }
    
    class func createGame(from dict: [String:Any]) throws -> Game {
        guard let context = AppDelegate.shared.managedObjectContext else { throw Errors.noSetContext }
        
        guard let consoleName = dict[GameConstants.consoleName] as? String else { throw Errors.emptyName }
        guard let gameName = dict[GameConstants.name] as? String else { throw Errors.emptyName }
        var game: Game
        
        let pred = NSPredicate(format: "console.name == %@ AND %K == %@", consoleName, Game.Attributes.name, gameName)
        
        if let matchingGame = Game.BasicCore.matching(predicate: pred, context: context).first {
            game = matchingGame
        } else {
            game = Game.BasicCore.create(context: context)
        }
        
        game.name = gameName
        game.genre = dict[GameConstants.genre] as? [String]
        game.developer = dict[GameConstants.developer] as? String
        game.numOfPlayers = dict[GameConstants.numOfPlayers] as? Int16 ?? 0
        game.imagePaths = dict[GameConstants.imagePaths] as? [String]
        game.packaging = dict[GameConstants.packaging] as? String ?? "Loose"
		game.owned = dict[GameConstants.owned] as? Bool ?? true
		
        if let savedTimeStamp = dict[GameConstants.timeStamp] as? String {
            let df = DateFormatter()
            df.dateFormat = "MM/dd/yyyy hh:mm:ss a"
            game.timeStamp = df.date(from: savedTimeStamp)
        } else {
            game.timeStamp = Date()
        }
        
        return game
    }
    
    func toDictionary() -> [String:Any] {
        return [
            GameConstants.genre: self.genre ?? [],
            GameConstants.name: self.name ?? "",
            GameConstants.developer: self.developer ?? "",
            GameConstants.numOfPlayers: self.numOfPlayers,
            GameConstants.consoleName: self.console?.name ?? "",
            GameConstants.packaging: self.packaging ?? "",
            GameConstants.timeStamp: (self.timeStamp ?? Date())?.as_MMddyyyy_hhmmssa_String() ?? "--/--/-- --:-- --",
			GameConstants.owned: self.owned
        ]
    }

}
