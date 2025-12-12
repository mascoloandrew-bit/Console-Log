//
//  CoreDataDump.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 10/23/17.
//  Copyright © 2017 PennDOT. All rights reserved.
//

import Foundation
import CoreData
import UIKit

class CoreDataDump: NSObject, NSFetchedResultsControllerDelegate {
    
    weak var rootViewController: UIViewController?
    let consoleManager = ConsoleManager.shared
    
    var allConsoles:[Console] {
        return consoleManager.getAllConsoles()
    }
    
    func coreDataToConsoleList() {
        
        let file = "ConsoleList.txt" //this is the file. we will write to and read from it
        
        let list = allConsoles
            .map({$0.name ?? ""})
            .filter({$0 != ""})
            .sorted()
            .joined(separator: "\n")
        
        guard let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            else { return }
        
        let fileURL = dir.appendingPathComponent(file)
        
        //writing
        do {
            try list.write(to: fileURL, atomically: false, encoding: .utf8)
        } catch { print(error.localizedDescription) }
        
    }
    
    func codeDataToConsoleAndGamesSimpleList() {
        let file = "ConsoleAndGamesSimpleList.txt" //this is the file. we will write to and read from it
        
        let consoles = allConsoles
        let list = consoles.map({
            console -> String in
            let name = (console.name ?? "Error").uppercased()
            var gameList = ""
            let gameArray = console.gamesArray
            let games = gameArray.sorted(by: {A, B in A.name! < B.name!})
            gameList = games.map({ "• " + ($0.name ?? "Error") }).joined(separator: "\n")
            let seperator = "-------------------------------"
            return "\(name)\n\(seperator)\n\(gameList)\n"
        }).joined(separator: "\n")
        
        guard let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            else { return }
        
        let fileURL = dir.appendingPathComponent(file)
        
        //writing
        do {
            try list.write(to: fileURL, atomically: false, encoding: .utf8)
        } catch { print(error.localizedDescription) }
    }
    
    func coreDataToList() {
        var allConsoleData: [String: Any] = [:]
        let consoles = allConsoles
        
        for console in consoles {
            guard let name = console.name else { continue }
            var gameData:[String:Any] = [:]
            
            console.gamesArray.forEach({
                game in
                guard let name = game.name else { return }
                gameData[name] = [
                    GameConstants.developer: game.developer ?? "",
                    GameConstants.genre: game.genre ?? [],
                    GameConstants.numOfPlayers: game.numOfPlayers.description,
                    GameConstants.packaging: game.packaging ?? "Loose",
					GameConstants.timeStamp: (game.timeStamp ?? Date())?.as_MMddyyyy_hhmmssa_String() ?? "--/--/-- --:-- --"
                ]
            })
            
            let data:[String:Any] = [
                ConsoleConstants.ports : console.controllerPorts.description,
                ConsoleConstants.type : console.type ?? "",
                ConsoleConstants.games: gameData,
                ConsoleConstants.timeStamp: (console.timeStamp ?? Date())?.as_MMddyyyy_hhmmssa_String() ?? "--/--/-- --:-- --"
            ]
            
            allConsoleData[name] = data
        }
        
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: allConsoleData, options: .prettyPrinted)
            let file = "ConsoleGameList" //this is the file. we will write to and read from it
            guard let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
                else { return }
            let tDir = dir
            let jDir = dir
            
            let txtPath = tDir.appendingPathComponent(file + ".txt")
            let jsonPath = jDir.appendingPathComponent(file + ".json")
            //writing to file
            do {
                try jsonData.write(to: txtPath, options: .atomicWrite)
            } catch let error as NSError {
                print("Failed to save JSON Data to Text file, Error: \(error)")
            }
            
            do {
                try jsonData.write(to: jsonPath, options: .atomicWrite)
            } catch let error as NSError {
                print("Failed to save JSON Data to JSON file, Error: \(error)")
            }
            
        } catch let error as NSError {
            print("Failed to create JSON data", error)
        }
        
    }
    
    func coreDataToJSON() -> String? {
        var resultStr:String? = nil
        var allConsoleData: [[String:Any]] = []
        var totalGames = 0
        
        let consoles = allConsoles
        
        consoles.forEach({
            console in
            guard let consoleName = console.name else { print("Console has no name"); return }
            
            var consoleDict:[String:Any] = [:]
            consoleDict[ConsoleConstants.name] = consoleName
            consoleDict[ConsoleConstants.type] = console.type ?? ""
            consoleDict[ConsoleConstants.ports] = console.controllerPorts
            consoleDict[ConsoleConstants.additionalModels] = console.additionalModels ?? []
			consoleDict[ConsoleConstants.accessories] = console.accessories ?? []
            consoleDict[ConsoleConstants.timeStamp] = (console.timeStamp ?? Date())?.as_MMddyyyy_hhmmssa_String() ?? "--/--/-- --:-- --"
            
            // Save the Console games
            let games = console.gamesArray
            
            if games.count > 0 {
                let gameArray = Array(games.map({ $0.toDictionary() }))
                consoleDict[ConsoleConstants.games] = gameArray
                totalGames += gameArray.count
            }
            
            // Save the Console image
            if let img = console.image?.base64EncodedString() {
                consoleDict[ConsoleConstants.image] = img as Any
            }
            
            // Save the Console
            allConsoleData.append(consoleDict)
        })
        
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: allConsoleData, options: .prettyPrinted)
            let file = "BackupConsoles" //this is the file. we will write to and read from it
            guard let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return nil }
            let tDir = dir
            let jDir = dir
            
            let txtPath = tDir.appendingPathComponent(file + ".txt")
            let jsonPath = jDir.appendingPathComponent(file + ".json")
            //writing to file
            do {
                try jsonData.write(to: txtPath, options: .atomicWrite)
                guard let str = String(data: jsonData, encoding: String.Encoding.utf8) else { return nil}
                resultStr = str
            } catch let error as NSError {
                print("Failed to save JSON Data to Text file, Error: \(error)")
            }
            
            do {
                try jsonData.write(to: jsonPath, options: .atomicWrite)
            } catch let error as NSError {
                print("Failed to save JSON Data to JSON file, Error: \(error)")
            }
            
        } catch let error as NSError {
            print("Failed to create JSON data", error)
        }
        return resultStr
    }
    
    func customAlert(string: String, view: UIViewController) {
        let alrController = UIAlertController(title: "SAVE THIS OUTSIDE OF THE APP\n\n", message: "\n\n\n\n\n\n", preferredStyle: UIAlertController.Style.actionSheet)
        
        let margin:CGFloat = 8.0
        let rect = CGRect(x:margin, y:40, width:340, height:190.0)
        let textView = UITextView(frame: rect)
        textView.backgroundColor = .white
        textView.text = string
        textView.delegate = self
        textView.clipsToBounds = true
        textView.isEditable = false
        alrController.view.addSubview(textView)
        
        let somethingAction = UIAlertAction(title: "Copy Text", style: .default, handler: {
            UIAlertAction -> Void in
            UIPasteboard.general.string = string
            view.dismiss(animated: true, completion: nil)
        })
        
        alrController.addAction(somethingAction)
        view.present(alrController, animated: true, completion: nil)
    }
    
}

extension CoreDataDump: UITextViewDelegate {
}
