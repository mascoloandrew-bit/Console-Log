//
//  ForceTouchViewModel.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 9/29/19.
//

import Foundation
import UIKit

class ForceTouchViewModel {
    
    var console: Console?
    
    init(_ console: Console?) {
        self.console = console
    }
    
    // Get/Set Number Of Games for Console
    var gameCount: Int {
        return console?.gamesArray.count ?? 0
    }
    
    // Get/Set console Image
    var consoleImage: UIImage? {
        get {
            guard let imgData = console?.image as Data? else { return #imageLiteral(resourceName: "UnknownImg") }
            return UIImage(data: imgData)
        }
        
        set {
            console?.image = newValue?.jpegData(compressionQuality: 1)
            saveData()
        }
    }
    
    // Get/Set Console Name
    var consoleName: String {
        get {
            return console?.name ?? ""
        }
        
        set {
            console?.name = newValue
            saveData()
        }
    }
    
    // Get/Set Type (Console or Handheld)
    var consoleType: String? {
        get {
            return console?.type
        }
        
        set {
            console?.type = newValue
            saveData()
        }
    }
    
    // Get/Set number of controller ports
    var consoleControllerPorts: Int16 {
        get {
            return console?.controllerPorts ?? -1
        }
        
        set {
            console?.controllerPorts = newValue
            saveData()
        }
    }
    
	func getAvailableFamilies() -> [ListItem] {
		let newItem = ListItem(itemValue: "<NEW>", itemDescription: "Add New Family")
		guard let context = AppDelegate.shared.managedObjectContext else { return [newItem] }
		let availableFamilies = Family.BasicCore.all(context: context)
		return availableFamilies.compactMap({ $0.name }).sorted().asList() + [newItem]
	}
	
    // add Additional Model Name
    func addAdditionalModel(_ name: String, completion: @escaping () -> Void ) throws {
        try console?.addAnAdditionalModel(name, completion: completion)
    }
    
    // get Additional Models
    func getAdditionalModels() -> [String] {
        return console?.additionalModels as? [String] ?? []
    }
    
    // remove Additional Model
    func removeAdditionalModel(_ name: String, completion: @escaping () -> Void ) throws {
        try console?.removeModel(name, completion: completion)
    }
    
	func addNewFamily() {
		
	}
	
    // save everything
    func saveData() {
        guard let context = console?.managedObjectContext else { return }
        
        do {
            try context.save()
        } catch {
            print(error)
        }
    }
}
