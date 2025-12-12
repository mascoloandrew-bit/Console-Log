//
//  Console+CoreDataClass.swift
//  
//
//  Created by Andrew Mascolo on 3/29/21.
//
//

import Foundation
import CoreData
import UIKit

@objc(Console)
public class Console: NSManagedObject, NSFetchedResultsControllerDelegate {
    
    class func createConsole(withName name: String) throws -> Console {
        let trimmedName = name.trim()
        
        guard trimmedName != "" else { throw Errors.emptyName }
        
        guard let context = AppDelegate.shared.managedObjectContext else { throw Errors.noSetContext }
        
        guard doesConsoleExist(withName: trimmedName) == false else { throw Errors.consoleAlreadyExists }
        
        let console = Console.BasicCore.create(context: context)
        
        console.name = trimmedName
        console.timeStamp = Date()
        console.type = platformTypes.unknown.rawValue
        
        return console
    }
    
    class func createConsole(from dict: [String:Any]) throws -> Console {
        guard let context = AppDelegate.shared.managedObjectContext else { throw Errors.noSetContext }
        
        guard let name = (dict[ConsoleConstants.name] as? String ?? dict["ConsoleName"] as? String) else { throw Errors.emptyName }
        
        let consoleExists = doesConsoleExist(withName: name)
        
        var console: Console
        
        if consoleExists == true {
            let pred = NSPredicate(format: "%K == %@", Console.Attributes.name, name)
            if let matchingConsole = Console.BasicCore.matching(predicate: pred, context: context).first {
                console = matchingConsole
            } else {
                console = Console.BasicCore.create(context: context)
            }
        } else {
            console = Console.BasicCore.create(context: context)
        }
        
        console.name = name
        
        if let rawImg = (dict[ConsoleConstants.image] as? String ?? dict["ConsoleImage"] as? String) {
            console.image = NSData(base64Encoded: rawImg, options: .ignoreUnknownCharacters) as Data?
        }
        console.type = dict[ConsoleConstants.type] as? String ?? dict["ConsoleType"] as? String ?? platformTypes.unknown.rawValue
        console.controllerPorts = dict[ConsoleConstants.ports] as? Int16 ?? dict["ConsolePorts"] as? Int16 ?? 0
        console.additionalModels = NSMutableArray(array: dict[ConsoleConstants.additionalModels] as? [String] ?? [])
        
        if let savedTimeStamp = dict[ConsoleConstants.timeStamp] as? String {
            let df = DateFormatter()
            df.dateFormat = "MM/dd/yyyy hh:mm:ss a"
            console.timeStamp = df.date(from: savedTimeStamp)
        } else {
            console.timeStamp = Date()
        }
        
        if let gameDictArray = dict[ConsoleConstants.games] as? [[String:Any]] ?? dict["ConsoleGames"] as? [[String:Any]] {
            for gameDict in gameDictArray {
                do {
                    let newGame = try Game.createGame(from: gameDict)
                    
                    if let oldGame = console.gamesArray.first(where: {$0.name == newGame.name}) {
                        console.removeFromGames(oldGame)
                        console.addToGames(newGame)
                        //console.replaceGames(at: index, with: game)
                    } else {
                        console.addToGames(newGame)
                    }
                } catch let error {
                    print(error.localizedDescription)
                }
            }
        }
        
        return console
    }
    
    func getName() -> String {
        return self.name ?? "No Console Name"
    }
    
    func setName(_ name: String) -> Bool {
        self.name = name
        return true
    }
    
    func getImage() -> UIImage {
        guard let imgData = self.image as Data? else { return #imageLiteral(resourceName: "UnknownImg") }
        return UIImage(data: imgData) ?? #imageLiteral(resourceName: "UnknownImg")
    }
    
    func setImage(_ image: UIImage) -> Bool {
        guard let img = image.jpegData(compressionQuality: 1) else { return false }
        self.image = img
        return true
    }
    
    func getAdditionalModels() -> [String] {
        return self.additionalModels as? [String] ?? []
    }
    
    func doesGameExist(_ game: Game) -> Bool {
        guard let name = game.name else { return false }
        return doesGameExist(withName: name)
    }
    
    func doesGameExist(withName name: String) -> Bool {
        return self.gamesArray.contains(where: {$0.name == name})
    }
    
    static func doesConsoleExist(_ console: Console) -> Bool {
        guard let name = console.name?.trim() else { return false }
        return doesConsoleExist(withName: name)
    }
    
    static func doesConsoleExist(withName name: String) -> Bool {
        guard let ctx = AppDelegate.shared.managedObjectContext else {
            print("managedObjectContext was nil")
            return false
        }
        
        let pred = NSPredicate(format: "%K == %@", Console.Attributes.name, name)
        return Console.BasicCore.matching(predicate: pred, context: ctx).count > 0
    }
}

