#!/usr/bin/env python

import sys
import os.path
import plistlib

def create_settings_bundle(app_info_path, settings_bundle_path):
    if not os.path.isfile(app_info_path):
        print("AppInfo not found at %s. Exiting." % (app_info_path))
        sys.exit(1)
            
    appInfo = plistlib.readPlist(app_info_path)

    orientations = ["Landscape", "Portrait", "All"]
    environments = ["DEMO", "STAGE", "QA", "PROD"]
    
    root = {}
    root["StringsTable"] = "Root" # Default pointer to strings file
    root["PreferenceSpecifiers"] = [
                                    {"Type" : "PSGroupSpecifier", "Title" : "Environment"},
                                    {"Type" : "PSMultiValueSpecifier", "Title" : "Environment", "DefaultValue" : appInfo["Environment"], "Key" : "appEnvironment", "Values" : environments, "Titles" : environments},
                                    {"Type" : "PSGroupSpecifier", "Title" : "App Info"},
                                    {"Type" : "PSTitleValueSpecifier", "Title" : "Build Date", "DefaultValue" : appInfo["BuildDate"], "Key" : "BuildDate"},
                                    {"Type" : "PSTitleValueSpecifier", "Title" : "Current Revision", "DefaultValue" : appInfo["CurrentRevision"], "Key" : "CurrentRevision"},
                                    {"Type" : "PSTitleValueSpecifier", "Title" : "Xcode Version", "DefaultValue" : appInfo["XcodeProductBuildVersion"], "Key" : "XcodeProductBuildVersion"},
                                    {"Type" : "PSGroupSpecifier", "Title" : "App Orientation"},
                                    {"Type" : "PSMultiValueSpecifier", "Title" : "Orientation", "DefaultValue" : "Portrait", "Key" : "appOrientationLock", "Values" : orientations, "Titles" : orientations},
                                    ]
                                    
    plistlib.writePlist(root, settings_bundle_path)

if __name__ == "__main__":
    if len(sys.argv) == 3:
        create_settings_bundle(sys.argv[1], sys.argv[2])
    else:
        print("USAGE: settings.py <path_to_app_info> <path_to_settings_bundle>")
        sys.exit(2)

