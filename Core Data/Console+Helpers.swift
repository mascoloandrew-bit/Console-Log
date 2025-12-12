//
//  Console+Helpers.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 6/20/22.
//

import Foundation
import CoreData

extension Console {
	func addAdditionalModels(_ models: [String], completion: @escaping () -> Void ) {
		self.additionalModels = NSMutableArray(array: models)
		completion()
	}
	
	func addAnAdditionalModel(_ model: String, completion: @escaping () -> Void ) throws {
		defer { completion() }
		if self.additionalModels == nil {
			self.additionalModels = [model]
		} else {
			guard !(self.additionalModels?.contains(model) ?? true) else {
				throw Errors.modelAlreadyExists
			}
			
			let newArray = NSMutableArray(array: self.additionalModels ?? [])
			newArray.add(model)
			self.additionalModels = newArray
		}
	}
	
	func removeModel(_ model: String, completion: @escaping () -> Void ) throws {
		defer { completion() }
		
		guard let indexToRemove = self.additionalModels?.index(of: model) else {
			throw Errors.modelDoesNotExist
		}
		
		guard let models = self.additionalModels as? NSMutableArray else { return }
		models.removeObject(at: indexToRemove)
		self.additionalModels = models
	}
	
	func addAccessories(_ accessories: [String], completion: @escaping () -> Void ) {
		self.accessories = NSMutableArray(array: accessories)
		completion()
	}
	
	func addAnAccessory(_ accessory: String, completion: @escaping () -> Void ) throws {
		defer { completion() }
		if self.accessories == nil {
			self.accessories = [accessory]
		} else {
			guard !(self.accessories?.contains(accessory) ?? true) else {
				throw Errors.accessoryAlreadyExists
			}
			
			let newArray = NSMutableArray(array: self.accessories ?? [])
			newArray.add(accessory)
			self.accessories = newArray
		}
	}
	
	func removeAccessory(_ accessory: String, completion: @escaping () -> Void ) throws {
		defer { completion() }
		
		guard let indexToRemove = self.accessories?.index(of: accessory) else {
			throw Errors.accessoryDoesNotExist
		}
		
		guard let accessories = self.accessories as? NSMutableArray else { return }
		accessories.removeObject(at: indexToRemove)
		self.accessories = accessories
	}
}
