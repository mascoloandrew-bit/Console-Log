//
//  Console+CoreDataProperties.swift
//  
//
//  Created by Andrew Mascolo on 11/30/23.
//
//

import Foundation
import CoreData


extension Console {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Console> {
        return NSFetchRequest<Console>(entityName: "Console")
    }

    @NSManaged public var accessories: NSArray?
    @NSManaged public var additionalModels: NSArray?
    @NSManaged public var controllerPorts: Int16
    @NSManaged public var image: Data?
    @NSManaged public var name: String?
    @NSManaged public var timeStamp: Date?
    @NSManaged public var type: String?
    @NSManaged public var games: NSSet?
    @NSManaged public var family: Family?

}

// MARK: Generated accessors for games
extension Console {

    @objc(addGamesObject:)
    @NSManaged public func addToGames(_ value: Game)

    @objc(removeGamesObject:)
    @NSManaged public func removeFromGames(_ value: Game)

    @objc(addGames:)
    @NSManaged public func addToGames(_ values: NSSet)

    @objc(removeGames:)
    @NSManaged public func removeFromGames(_ values: NSSet)

}
