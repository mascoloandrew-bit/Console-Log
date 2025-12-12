//
//  CloudManager.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 6/15/21.
//

import Foundation
import CloudKit

class CloudManager: NSObject {
    static let shared = CloudManager()
    
    let dataBase = CKContainer(identifier: "iCloud.com.test.MascoloConsoleLogApp").publicCloudDatabase
   
    func cloudKitCheckStatus() {
        CloudKitUtilities.checkStatus() {
            result in
            guard let topVC = AppDelegate.shared.getTopViewController() else { return }
            
            var statusStr = ""
            switch result {
            case .success(_):
                statusStr = "CloudKit is Available"
            case .failure(let error):
                statusStr = error.localizedDescription
            }
            
            Alert().showAlertMSG(statusStr, OK_Btn: "Ok", View: topVC)
        }
    }
    
    func saveAll() {
        let manager = ConsoleManager()
        let allConsoles = manager.getAllConsoles()
        allConsoles.forEach({ saveConsole($0, completion: {_, _ in}) })
    }
    
    func saveConsole(_ console: Console, completion: @escaping (CKRecord?, Error?) -> Void) {
        guard var consoleName = console.name?.replacingOccurrences(of: " ", with: "_") else { return }
        if consoleName.first?.isNumber ?? false {
            consoleName = "_" + consoleName
        }
        
        let query = CKQuery(recordType: consoleName, predicate: NSPredicate(value: true))
        
        dataBase.perform(query, inZoneWith: nil, completionHandler: {
            [weak self] consoles, error in
            guard let self = self else { print("Self was nil"); return }
            
            if error != nil {
                let newConsoleRecord = CKRecord(recordType: consoleName)
                newConsoleRecord.setValue(console.type ?? "", forKey: "type")
                newConsoleRecord.setValue(console.timeStamp?.as_MMddyyyy_hhmmssa_String() ?? "", forKey: "timestamp")
                newConsoleRecord.setValue(console.controllerPorts, forKey: "controllerPorts")
                
                if let additionalModels = console.additionalModels, additionalModels.count > 0 {
                    newConsoleRecord.setValue( additionalModels, forKey: "additionalModels")
                }
				
				if let accessories = console.accessories, accessories.count > 0 {
					newConsoleRecord.setValue( accessories, forKey: "accessories")
				}
                
                if let image = console.image {
                    do {
                        let imageArchive = try NSKeyedArchiver.archivedData(withRootObject: image, requiringSecureCoding: false)
                        newConsoleRecord.setValue(imageArchive, forKey: "image")
                    } catch {
                        print(error)
                    }
                }
                self.addGames(for: console, newConsoleRecord)
                
                self.dataBase.save(newConsoleRecord, completionHandler: completion)
            } else if let error = error {
                print(error)
            }
            
            if let foundConsole = consoles?.first {
                foundConsole.setValue(console.type ?? "", forKey: "type")
                foundConsole.setValue(console.timeStamp?.as_MMddyyyy_hhmmssa_String() ?? "", forKey: "timestamp")
                foundConsole.setValue(console.controllerPorts, forKey: "controllerPorts")
                if let additionalModels = console.additionalModels, additionalModels.count > 0 {
                    foundConsole.setValue( additionalModels, forKey: "additionalModels")
                }
				
				if let accessories = console.accessories, accessories.count > 0 {
					foundConsole.setValue( accessories, forKey: "accessories")
				}
                
                if let image = console.image {
                    do {
                        let imageArchive = try NSKeyedArchiver.archivedData(withRootObject: image, requiringSecureCoding: false)
                        foundConsole.setValue(imageArchive, forKey: "image")
                    } catch {
                        print(error)
                    }
                }
                
                self.addGames(for: console, foundConsole)
                
                self.dataBase.save(foundConsole, completionHandler: completion)
            }
        })
    }
    
    func addGames(for console: Console, _ consoleRecord: CKRecord) {
        let games = console.gamesArray
        
        for game in games {
            guard var name = game.name?.replacingOccurrences(of: " ", with: "_") else { continue }
            
            if name.first?.isNumber ?? false {
                name = "_" + name
            }
            
            let query = CKQuery(recordType: name, predicate: NSPredicate(format: "TRUEPREDICATE", argumentArray: nil))
            dataBase.perform(query, inZoneWith: nil, completionHandler: {
                [weak self] games, error in
                guard let self = self else { return }
                
                if error != nil {
                    let gameRecord = CKRecord(recordType: name)
                    gameRecord.setValue(game.numOfPlayers, forKey: "numOfPlayers")
                    gameRecord.setValue(game.developer ?? "", forKey: "developer")
                    gameRecord.setValue(game.genre ?? "", forKey: "genre")
                    gameRecord.setValue(game.packaging ?? "", forKey: "packaging")
                    gameRecord.setValue(game.timeStamp?.as_MMddyyyy_hhmmssa_String() ?? "", forKey: "timeStamp")
                    gameRecord.setParent(consoleRecord)
                    
                    self.dataBase.save(gameRecord, completionHandler: {
                        r, err in
                        
                        if r != nil, err == nil {
                            print("Data Saved")
                        }
                    })
                }
                
                if let foundGame = games?.first {
                    foundGame.setValue(game.numOfPlayers, forKey: "numOfPlayers")
                    foundGame.setValue(game.developer ?? "", forKey: "developer")
                    foundGame.setValue(game.genre ?? "", forKey: "genre")
                    foundGame.setValue(game.packaging ?? "", forKey: "packaging")
                    foundGame.setValue(game.timeStamp?.as_MMddyyyy_hhmmssa_String() ?? "", forKey: "timeStamp")
                    self.dataBase.save(foundGame, completionHandler: {
                        r, err in
                        
                        if r != nil, err == nil {
                            print("Data Saved")
                        }
                    })
                }
            })
        }
    }
    
    func updateConsole(_ console: Console) {
        guard let name = console.name else { return }
        let query = CKQuery(recordType: name, predicate: NSPredicate(format: "TRUEPREDICATE", argumentArray: nil))
        dataBase.perform(query, inZoneWith: nil, completionHandler: {
            consoles, error in
            
            guard let foundConsole = consoles?.first else { return }
            foundConsole.setValue(console.type ?? "", forKey: "type")
            foundConsole.setValue(console.timeStamp?.as_MMddyyyy_hhmmssa_String() ?? "", forKey: "timestamp")
            foundConsole.setValue(console.controllerPorts, forKey: "controllerPorts")
            foundConsole.setValue(console.additionalModels ?? [], forKey: "additionalModels")
			foundConsole.setValue(console.accessories ?? [], forKey: "accessories")
            
            if let image = console.image {
                do {
                    let imageArchive = try NSKeyedArchiver.archivedData(withRootObject: image, requiringSecureCoding: false)
                    foundConsole.setValue(imageArchive, forKey: "image")
                } catch {
                    print(error)
                }
            }
            
            self.addGames(for: console, foundConsole)
            
            self.dataBase.save(foundConsole, completionHandler: {
                r, err in
                
                if r != nil, err == nil {
                    print("Data Saved")
                }
            })
            
        })
    }
    
    func doesConsoleExist(_ console: Console, completion: @escaping ((Bool, Error?) -> Void)) {
        guard let name = console.name?.replacingOccurrences(of: " ", with: "_") else { return }
		
        let query = CKQuery(recordType: name, predicate: NSPredicate(format: "TRUEPREDICATE", argumentArray: nil))
        dataBase.perform(query, inZoneWith: nil, completionHandler: {
            consoles, error in
            guard let count = consoles?.count else {
                completion(false, error)
                return
            }
            completion(count == 1, error)
        })
    }
}
