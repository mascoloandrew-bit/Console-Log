//
//  AMDateHelper.swift
//  AMThemeableViews
//
//  Created by Andrew Mascolo on 7/24/18.
//  Copyright © 2018 Andrew Mascolo. All rights reserved.
//

import Foundation
import UIKit

struct AMDateFormatter {
    static func createLocalFormatter(_ dateFormat: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = dateFormat
        return formatter
    }
    
    static let MMddyyyy_Formatter : DateFormatter = AMDateFormatter.createLocalFormatter("MM/dd/yyyy")
    static let hhmma_Formatter : DateFormatter = AMDateFormatter.createLocalFormatter("hh:mm a")
    static let MMddyyyy_hhmma_Formatter : DateFormatter = AMDateFormatter.createLocalFormatter("MM/dd/yyyy hh:mm a")
    static let MMddyyyy_hhmmss_Formatter : DateFormatter = AMDateFormatter.createLocalFormatter("MM/dd/yyyy HH:mm:ss")
    static let serverFormatter : DateFormatter = AMDateFormatter.createLocalFormatter("yyyy-MM-dd HH:mm:ss.SSS")
    static let MMdd_hhmm_Formatter : DateFormatter = AMDateFormatter.createLocalFormatter("MM/dd HH:mm")
    static let MMdd_hhmma_Formatter : DateFormatter = AMDateFormatter.createLocalFormatter("MM/dd hh:mm a")
}

//extension Date: Comparable {}

public func < (lhs: Date, rhs: Date) -> Bool { return lhs.compare(rhs) == .orderedAscending }
public func <= (lhs: Date, rhs: Date) -> Bool { return lhs.compare(rhs) != .orderedDescending }
public func >= (lhs: Date, rhs: Date) -> Bool { return lhs.compare(rhs) != .orderedAscending }
public func > (lhs: Date, rhs: Date) -> Bool { return lhs.compare(rhs) == .orderedDescending }

extension Date {
    func as_MMddyyyy_String() -> String {
        return AMDateFormatter.MMddyyyy_Formatter.string(from: self)
    }
    
    func as_hhmma_String() -> String {
        return AMDateFormatter.hhmma_Formatter.string(from: self)
    }
    
    func as_MMddyyyy_hhmma_String() -> String {
        return AMDateFormatter.MMddyyyy_hhmma_Formatter.string(from: self)
    }
    
    func as_MMddyyyy_hhmmss_String() -> String {
        return AMDateFormatter.MMddyyyy_hhmmss_Formatter.string(from: self)
    }
    
    func as_MMdd_hhmm_String() -> String {
        return AMDateFormatter.MMdd_hhmm_Formatter.string(from: self)
    }
    
    func as_MMdd_hhmma_String() -> String {
        return AMDateFormatter.MMdd_hhmma_Formatter.string(from: self)
    }
    
    func as_Server_String() -> String {
        return AMDateFormatter.serverFormatter.string(from: self)
    }
}

extension String {
    var dateFromServerString: Date? {
        return AMDateFormatter.serverFormatter.date(from: self)
    }
}

extension DateFormatter {
    func datePickerMode() -> UIDatePicker.Mode {
        if let df = self.dateFormat {
            let date = df.range(of: "Y") != nil || df.range(of: "M") != nil || df.range(of: "d") != nil
            let time = df.range(of: "H") != nil || df.range(of: "h") != nil || df.range(of: "m") != nil || df.range(of: "s") != nil || df.range(of: "a") != nil
            if date && !time {
                return UIDatePicker.Mode.date
            } else if !date && time {
                return UIDatePicker.Mode.time
            } else {
                return UIDatePicker.Mode.dateAndTime
            }
        } else {
            return UIDatePicker.Mode.dateAndTime
        }
    }
}
