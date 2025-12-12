//
//  ConsoleManager.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 8/31/19.
//  Copyright © 2019 PennDOT. All rights reserved.
//

import Foundation
import CoreData

class ConsoleManager: GenericManager {
    
    private var consoles: [Console] = []
    let ctx = AppDelegate.shared.managedObjectContext
    
    static var shared: ConsoleManager {
        if AppDelegate.cShared == nil {
            AppDelegate.cShared = ConsoleManager()
        }
        return AppDelegate.cShared ?? ConsoleManager()
    }
    
    override init() {
        super.init()
        self.refreshAllConsoles()
    }
    
    func getAllConsoles() -> [Console] {
        guard let ctx = self.ctx else {
            print("managedObjectContext was nil")
            return []
        }
        
        return Console.BasicCore.all(context: ctx).sorted(by: {($0.name ?? "") < ($1.name ?? "")})
    }
    
    func refreshAllConsoles() {
        consoles = getAllConsoles()
    }
    
    func refreshConsole(withName name: String) -> Console? {
        guard let ctx = AppDelegate.shared.managedObjectContext else {
            print("managedObjectContext was nil")
            return nil
        }
        
        let pred = NSPredicate(format: "%K == %@", Console.Attributes.name, name)
        
        return Console.BasicCore.matching(predicate: pred, context: ctx).first
    }
    
    func allConsoleNames() -> [String] {
        return consoles.map({$0.name ?? ""})
    }
    
    func totalConsoleCount() -> Int {
        refreshAllConsoles()
        return consoles.count
    }
    
    func totalGameCount() -> Int {
        return consoles.map({$0.games?.count}).compactMap({$0}).reduce(0, +)
    }
    
    func getConsole(by name: String, completion: (_ error: String?) -> Void) -> Console? {
        guard let console = consoles.first(where: {$0.name == name}) else {
            completion("Unable to get console")
            return nil
        }
        
        return console
    }
    
    static func doesConsoleExist(_ console: Console) -> Bool {
        guard let name = console.name else { return false }
        return ConsoleManager.doesConsoleExist(for: name)
    }
    
    static func doesConsoleExist(for name: String) -> Bool {
        guard let context = AppDelegate.shared.managedObjectContext else { return false }
        let pred = NSPredicate(format: "%K == %@", Console.Attributes.name, name)
        return Console.BasicCore.matching(predicate: pred, context: context).count > 0
    }
    
    func addConsole(from dict: [String:Any], completion: (_ error: String?) -> Void) {
        do {
            let newConsole = try Console.createConsole(from: dict)
            if let index = consoles.firstIndex(where: {$0.name == newConsole.name}) {
                consoles[index] = newConsole
            } else {
                consoles.append(newConsole)
            }
            completion(nil)
        } catch let error {
            completion(error.localizedDescription)
        }
    }
    
    func addNewConsole(withName name: String, completion: (_ error: String?) -> Void) {
        guard name.trim() != "" else {
            completion("Name was empty")
            return
        }
        
        guard !consoles.contains(where: {$0.name == name}) else {
            completion("Console: \(name), Already Exists")
            return
        }
        
        guard let context = AppDelegate.shared.managedObjectContext else {
            completion("No Context Set")
            return
        }
        
        let newConsole = Console.BasicCore.create(context: context)
        
        // If appropriate, configure the new managed object.
        newConsole.name = name
        newConsole.timeStamp = Date()
        newConsole.type = platformTypes.unknown.rawValue
        
        saveData() { (reason) in
            completion( reason )
        }
    }
    
    func updateConsoleName(_ console: Console, withName name: String, completion: ( _ reason: String?) -> Void) {
        
        guard let index = consoles.firstIndex(where: {$0 == console}) else {
            completion("No Console Found")
            return
        }
        
        console.name = name
        consoles[index] = console
        
        saveData() { (reason) in
            completion(reason)
        }
    }
    
    func updateConsole(_ console: Console, completion: (_ reason: String?) -> Void) {
        guard let index = consoles.firstIndex(where: {$0.name == console.name}) else {
            completion("Console Not Found")
            return
        }
        
        consoles[index] = console
        
        saveData() { reason in
            completion( reason )
        }
    
    }
    
    func updateConsole(at index: IndexPath, withName name: String, completion: (_ reason: String?) -> Void) {
        
        let item = index.item
        
        guard item < consoles.count else {
            completion("Index: \(item) exceeds console array")
            return
        }
        
        let console = consoles[item]
        console.name = name
        consoles[item] = console
        
        saveData() { (reason) in
            completion( reason )
        }
    }
    
    func deleteConsole(_ console: Console, completion: (_ reason: String?) -> Void) {
        guard let context = AppDelegate.shared.managedObjectContext else {
            completion("No Context Set")
            return
        }
        
        context.delete(console)
        completion(nil)
    }
    
    func deleteConsole(at index: IndexPath, completion: (_ reason: String?) -> Void) {
        let item = index.item
        
        guard item < consoles.count else {
            completion("Index: \(item) exceeds console array")
            return
        }
        
        let console = consoles[item]
        
        consoles.remove(at: item)
        
        deleteConsole(console, completion: {
            reason in
            
            if let reason = reason {
                completion(reason)
            } else {
                saveData() { (reason) in
                    completion(reason)
                }
            }
        })
    }
    
}


