//
//  GenericManager.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 9/1/19.
//  Copyright © 2019 PennDOT. All rights reserved.
//

import Foundation
import CoreData

class GenericManager: NSObject {
    
    func saveData(_ completion: (_ reason: String?) -> Void) {
        guard let context = AppDelegate.shared.managedObjectContext else {
            completion("No Context Set")
            return
        }
        
        // Save the context.
        do {
            try context.save()
            completion(nil)
        } catch {
            let nserror = error as NSError
            completion("Unresolved error \(nserror), \(nserror.userInfo)")
        }
    }
    
}
