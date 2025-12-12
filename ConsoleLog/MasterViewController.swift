//
//  CBDailyRecordViewController.swift
//  DEP_Sandbox
//
//  Created by Andrew Mascolo on 5/24/2016
//  Copyright © 2016 PennDOT. All rights reserved.
//

import UIKit

class MasterViewController: SidebarContainerViewController {
    
    static func instance(_ VCI_Array: [UIViewController], _ errorNames:[NSDictionary] = []) -> MasterViewController {
        
        let vc = MasterViewController()
        vc.title = "DEP Inspection"
        vc.viewControllers = VCI_Array
        let errors = errorNames.map({$0.value(forKey:"Category") as! String})
        if errors.count > 0 {
            vc.errorNames = errors
        }
        return vc
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
    }
}

