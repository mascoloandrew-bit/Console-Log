//
//  CloudKitUtilities.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 1/17/22.
//

import Foundation
import CloudKit

class CloudKitUtilities {
    
    enum CloudKitErrors: String, LocalizedError {
        case accountNotFound
        case accountNotDetetmined
        case accountNotRestricted
        case accountUnknown
        case permissionNotGranted
    }
    
    static func checkStatus(completion: @escaping (Result<Bool, Error>) -> Void) {
        CKContainer.default().accountStatus() {
            status, error in
            switch status {
            case .couldNotDetermine:
                return completion(.failure(CloudKitErrors.accountNotDetetmined))
            case .available:
                return completion(.success(true))
            case .restricted:
                return completion(.failure(CloudKitErrors.accountNotRestricted))
            case .noAccount:
                return completion(.failure(CloudKitErrors.accountNotFound))
            default:
                return completion(.failure(CloudKitErrors.accountUnknown))
            }
        }
    }
    
    static func requestApplicationPermission(completion: @escaping (Result<Bool, Error>) -> Void) {
        CKContainer.default().requestApplicationPermission([.userDiscoverability]) {
            status, error in
            if status == .granted {
                completion(.success(true))
            } else {
                completion(.failure(CloudKitErrors.permissionNotGranted))
            }
        }
    }
    
}
