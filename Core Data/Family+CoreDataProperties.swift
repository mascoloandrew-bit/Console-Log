//
//  Family+CoreDataProperties.swift
//  
//
//  Created by Andrew Mascolo on 11/30/23.
//
//

import Foundation
import CoreData


extension Family {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Family> {
        return NSFetchRequest<Family>(entityName: "Family")
    }

    @NSManaged public var name: String
    @NSManaged public var icon: Data?
    @NSManaged public var consoles: NSSet?

}

// MARK: Generated accessors for consoles
extension Family {

    @objc(addConsolesObject:)
    @NSManaged public func addToConsoles(_ value: Console)

    @objc(removeConsolesObject:)
    @NSManaged public func removeFromConsoles(_ value: Console)

    @objc(addConsoles:)
    @NSManaged public func addToConsoles(_ values: NSSet)

    @objc(removeConsoles:)
    @NSManaged public func removeFromConsoles(_ values: NSSet)

}
