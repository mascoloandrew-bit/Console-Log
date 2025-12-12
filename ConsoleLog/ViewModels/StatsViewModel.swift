//
//  StatsViewModel.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 3/22/20.
//

import Foundation
import CoreData

class StatsViewModel {
    var allConsoles: [Console] {
        let context = AppDelegate.shared.persistentContainer.viewContext
        return Console.BasicCore.all(context: context)
    }
	
	var sortedConsoles: [Console] {
		return allConsoles.sorted(by: {($0.name ?? "") < ($1.name ?? "") })
	}
    
    var allGames: [Game] {
        let context = AppDelegate.shared.persistentContainer.viewContext
        return Game.BasicCore.all(context: context)
    }
    
    var numberOfUniqueDevices: Int {
        let context = AppDelegate.shared.persistentContainer.viewContext
        return Console.BasicCore.all(context: context).count
    }
    
    var totalNumberOfDevices: Int {
        let context = AppDelegate.shared.persistentContainer.viewContext
        let consoles = Console.BasicCore.all(context: context)
        let total = consoles.map({
            console -> Int in
            if let additionalModels = console.additionalModels, additionalModels.count > 1 {
                return additionalModels.count
            } else {
                return 1
            }
        })
        
        return total.reduce(0, +)
    }
    
    var totalNumberOfGames: Int {
        let context = AppDelegate.shared.persistentContainer.viewContext
		return Game.BasicCore.all(context: context).filter({$0.owned == true}).count
    }
    
    lazy var allObjects: [NSManagedObject] = {
        var objects: [NSManagedObject] = []
        
        objects = allConsoles + allGames
        objects = objects.sorted(by: {
            obj1, obj2 in
            
            guard
                let t1 = (obj1 as? Console)?.timeStamp ?? (obj1 as? Game)?.timeStamp,
                let t2 = (obj2 as? Console)?.timeStamp ?? (obj2 as? Game)?.timeStamp
                else { return false }
            
            return t1 >= t2
        })
        
        return objects
    }()
    
    lazy var objectsByDate: [Date:[NSManagedObject]] = {
        var temp: [Date:[NSManagedObject]] = [:]
        
        let df = DateFormatter()
        df.dateFormat = "MM/dd/yyyy : h a"
        
        allObjects.forEach({
            obj in
            let ts = (obj as? Console)?.timeStamp ?? (obj as? Game)?.timeStamp
            guard let key = ts else { return }
            
            guard let newKey = df.date(from: key.as_MMddyyyy_hha_String()) else { return }
            
            if temp[newKey] == nil {
                temp[newKey] = [obj]
            } else if temp.keys.contains(where: {$0.compare(newKey) == .orderedSame } ) {
                temp[newKey]?.append(obj)
            }
        })
        
        return temp
    }()
    
    func sortedObjectDates() -> [Date] {
        return objectsByDate.map({ $0.key }).sorted(by: { d1, d2 in d1.compare(d2) == .orderedDescending })
    }
    
    var numberOfConsoles: Int {
        return allConsoles.count
    }
    
    var numberOfDates: Int {
        return objectsByDate.count
    }
    
    func numberOfObjects(for date: Date) -> Int {
        return (objectsByDate[date] ?? []).count
    }
    
    func getObjects(for date: Date) -> [NSManagedObject] {
        return objectsByDate[date] ?? []
    }
	
	func getVersions(_ console: Console) -> [String] {
		return console.getAdditionalModels()
	}
}
