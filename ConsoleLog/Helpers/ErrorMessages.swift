//
//  ErrorMessages.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 8/31/19.
//  Copyright © 2019 PennDOT. All rights reserved.
//

import Foundation

struct Errors {
    static let noSetContext = NSError(domain: "No Context Set", code: 10000, userInfo: nil)
    static let emptyName = NSError(domain: "Name Must Not Be Empty", code: 10001, userInfo: nil)
    static let consoleAlreadyExists = NSError(domain: "Console Already Exists", code: 10002, userInfo: nil)
    static let modelAlreadyExists = NSError(domain: "Model Already Exists", code: 10003, userInfo: nil)
    static let modelDoesNotExist = NSError(domain: "Model Does Not Exist", code: 10004, userInfo: nil)
	static let accessoryAlreadyExists = NSError(domain: "Accessory Already Exists", code: 10003, userInfo: nil)
	static let accessoryDoesNotExist = NSError(domain: "Accessory Does Not Exist", code: 10004, userInfo: nil)
}
