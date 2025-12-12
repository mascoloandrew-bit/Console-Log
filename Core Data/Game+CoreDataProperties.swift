//
//  Game+CoreDataProperties.swift
//  
//
//  Created by Andrew Mascolo on 12/16/22.
//
//

import Foundation
import CoreData


extension Game {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Game> {
        return NSFetchRequest<Game>(entityName: "Game")
    }

    @NSManaged public var developer: String?
    @NSManaged public var genre: [String]?
    @NSManaged public var imagePaths: [String]?
    @NSManaged public var name: String?
    @NSManaged public var numOfPlayers: Int16
    @NSManaged public var packaging: String?
    @NSManaged public var timeStamp: Date?
    @NSManaged public var owned: Bool
    @NSManaged public var console: Console?

}
