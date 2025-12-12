//
//  PDFileImportManager.swift
//  M609
//
//  Created by Srikanth Ella on 7/18/16.
//  Copyright © 2016 PennDOT. All rights reserved.
//

import Foundation

class PDFileImportManager: NSObject {
    
    //MARK: - FIM Directory Path
    static func getLibraryDir() -> String {
        if let paths = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first {
            return paths
        }
        return ""
    }
    
    static func fimFolderPath() -> String {
        let attachmentDirPath = getLibraryDir()  // "/ImportedDocuments"
        if FileManager.default.fileExists(atPath: attachmentDirPath) == false {
            do {
                try FileManager.default.createDirectory(atPath: attachmentDirPath, withIntermediateDirectories: true, attributes: nil)
            } catch {
                self.showAlert(title: "Error Creating ImportedDocuments Folder", error: error as NSError)
            }
        }
        return attachmentDirPath
    }
    
    static func fimThumbnailFolderPath() -> String {
        let path = fimFolderPath() + "/Thumbnails"
        if FileManager.default.fileExists(atPath: path) == false {
            do {
                try FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true, attributes: nil)
            } catch {
                self.showAlert(title: "Error Creating Thumbnail Folder", error: error as NSError)
            }
        }
        return path
    }
    
    static func uniquePathForFIMFile(fileName:String) -> String {
        let filePath = fimFolderPath() + "/" + fileName
        let fileManager = FileManager.default
        
        //check if file already exists
        if fileManager.fileExists(atPath: filePath) {
            //update File name
            let updatedFileName = updateFileName(fileName: fileName)
            let newFilePath = fimFolderPath() + "/" + updatedFileName
            return newFilePath
        }
        return filePath
    }
    
    static func updateFileName(fileName: String) -> String {
        let fileName = fileName as NSString
        let fileExtension = fileName.pathExtension
        let fileNameWithNoExtension = fileName.deletingPathExtension
        let newFileNameWithNoExtension = "\(fileNameWithNoExtension)_copy"
        let newFileName = (newFileNameWithNoExtension as NSString).appendingPathExtension(fileExtension)
        return newFileName ?? ""
    }
    
    static func purgeInboxDirectory(fileName:String) {
        let paths = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)
        let documentDir = paths[0] as NSString
        let inboxDir = documentDir.appendingPathComponent("Inbox") as NSString
        let filePath = inboxDir.appendingPathComponent(fileName)
        do {
            try FileManager.default.removeItem(atPath: filePath)
        } catch {
            self.showAlert(title: "Error Purging Temporary Files", error: error as NSError)
        }
    }
    
    //MARK: - FIM Size calculation
    
    static func getTotalMemoryUsage() -> String {
        //var numberOfFiles = 0
        var folderSize:UInt64 = 0
        let fimDirPath = PDFileImportManager.fimFolderPath()
        let fileManager = FileManager.default
        do {
            let contents = try fileManager.subpathsOfDirectory(atPath: fimDirPath as String)
            //numberOfFiles = contents.count
            for file in contents {
                if file == "Thumbnails" { continue }
                let itemPath = fimDirPath + "/" + file
                let fileAttributes = try fileManager.attributesOfItem(atPath: itemPath) as NSDictionary
                folderSize = folderSize + fileAttributes.fileSize()
            }
        } catch {
            self.showAlert(title: "Error Reading ImportedDocuments Directory", error: error as NSError)
        }
        let folderSizeStr = ByteCountFormatter.string(fromByteCount: Int64(folderSize), countStyle: .file)
        return folderSizeStr
    }
    
    static func deviceFreeSpaceLeft() -> String {
        var freeSpace:UInt64 = 0
        do {
            let systemAttributes = try FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory() as String) as NSDictionary
            let space = systemAttributes[FileAttributeKey.systemFreeSize] as? NSNumber
            if let space = space {
                freeSpace = space.uint64Value
            }
        } catch {
            self.showAlert(title: "Error Calculating Free Space", error: error as NSError)
        }
        let freeSpacStr = ByteCountFormatter.string(fromByteCount: Int64(freeSpace), countStyle: .file)
        return freeSpacStr
    }
    
    static func getFileSize(fileName:String) -> Int64 {
        var fileSize:UInt64 = 0
        let fimDirPath = PDFileImportManager.fimFolderPath()
        let fileManager = FileManager.default
        let filePath = fimDirPath + "/" + fileName
        do {
            let fileAttributes = try fileManager.attributesOfItem(atPath: filePath) as NSDictionary
            fileSize = fileAttributes.fileSize()
        } catch {
            self.showAlert(title: "Error Calculating File Size", error: error as NSError)
        }
        return Int64(fileSize)
    }
    
    static func showAlert(title:String, error:NSError) {
        if let topVC = AppDelegate.shared.getTopViewController() {
            Alert().showAlertMSG(title, message: error.localizedDescription, useStandardTextSize: false, View: topVC)
        }
    }
    
}

