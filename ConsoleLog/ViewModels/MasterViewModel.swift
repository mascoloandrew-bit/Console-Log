//
//  MasterViewModel.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 1/5/19.
//  Copyright © 2019 PennDOT. All rights reserved.
//

import Foundation

class MasterViewModel: NSObject {
    fileprivate let manager = ConsoleManager.shared
    
    let userDefaults = UserDefaults.standard
    var consoles: [Console] = []
    var viewMode: ViewMode?
    var mode: ViewMode {
        get {
            let value = userDefaults.value(forKey: "viewMode") as? Int ?? 1
            return viewMode ?? ViewMode(rawValue: value) ?? ViewMode.all
        }
        
        set {
            viewMode = newValue
            userDefaults.set(newValue.rawValue, forKey: "viewMode")
        }
    }
	
	var families: [String] {
		var list = NSSet(array: consoles.compactMap {
			console in
			let familyName = console.family?.name ?? "Orphans"
			if familyName.isEmpty { return "Orphans" }
			return familyName
		}).allObjects as? [String] ?? []
		
		list = list.sorted()
		
		if let orphanIndex = list.firstIndex(of: "Orphans") {
			list.swapAt(list.count - 1, orphanIndex)
		}
		return list
	}
    
    let types = platformTypes.allTypes
    
    override init() {
        super.init()
    }
    
    func numberOfSections() -> Int {
        let types = consoles
            .map({$0.type ?? ""})
            .filter({$0 != ""})
        
		switch mode {
			case .all: return 1
			case .split: return Set(types).count
			case .family: return families.count
		}
    }
    
    func title(for section:Int) -> String {
		switch mode {
			case .all: return ""
			case .split: return types[section]
			case .family: return families[section]
		}
    }
    
	func item(for section: Int) -> [Console] {
		let type = title(for: section)
		switch mode {
			case .all: return consoles
			case .split: return consoles.filter({$0.type?.lowercased() == type.lowercased()})
			case .family: return consoles.filter({
				console in
				let familyName = console.family?.name ?? "Orphans"
				if familyName.isEmpty { return "Orphans" == type.lowercased() }
				return familyName.lowercased() == type.lowercased()
			})
		}
	}
	
    func numberOfItems(for section: Int) -> Int {
		return item(for: section).count
    }
    
    func item(for index: IndexPath) -> Console? {
        let row = index.row
        let section = index.section
		return item(for: section)[row]
    }
    
    func refreshConsoles() {
        consoles = manager.getAllConsoles()
    }
    
    func addNewObject(_ name: String, completion: () -> Void ) {
        manager.addNewConsole(withName: name, completion: {
            (reason) in
            
            guard reason == nil else {
                print(reason ?? "ERROR")
                return
            }
            completion()
        })
    }
    
    func getAllConsoleNames() -> [String] {
        return manager.allConsoleNames()
    }
    
    func getTotalGameCount() -> Int {
        return manager.totalGameCount()
    }
    
    func getTotalConsoleCount() -> Int {
        return manager.totalConsoleCount()
    }
    
}
