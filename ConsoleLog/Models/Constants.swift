//
//  Constants.swift
//  ConsoleLog
//
//  Created by Andrew Mascolo on 6/9/19.
//  Copyright © 2019 PennDOT. All rights reserved.
//

import Foundation

struct ConsoleConstants {
    static let name             = "name"
    static let ports            = "ports"
    static let type             = "type"
    static let image            = "image"
    static let additionalModels = "additionalModels"
	static let accessories		= "accessories"
    static let games            = "games"
    static let timeStamp        = "timeStamp"
}

struct GameConstants {
    static let name         = "name"
    static let genre        = "genre"
    static let developer    = "developer"
    static let numOfPlayers = "numOfPlayers"
    static let imagePaths   = "imagePaths"
    static let consoleName  = "consoleName"
    static let packaging    = "packaging"
    static let timeStamp    = "timeStamp"
	static let owned		= "owned"
}

protocol GenericStruct {
    var name    : String    { get }
    var types   : [String]  { get }
}

struct GameGenre {
    
    struct Action: GenericStruct {
        var name = "Action"
        
        static let platformer = "Platformer"
        
        static let shooter = "Shooter"
        
        static let fighting = "Fighting"
        
        static let beat_em_up = "Beat-em Up"
        
        static let stealth = "Stealth"
        
        static let survival = "Survival"
        
        static let rhythm = "Rhythm"
        
        var types:[String] {
            return [
                Action.platformer,
                Action.shooter,
                Action.fighting,
                Action.beat_em_up,
                Action.stealth,
                Action.survival,
                Action.rhythm
            ]
        }
    }
    
    struct Action_Adventure: GenericStruct {
        var name = "Action Adventure"
        
        static let survival_horror = "Survival horror"
        
        static let metroidvania = "Metroidvania"
        
        var types:[String] {
            return [
                Action_Adventure.survival_horror,
                Action_Adventure.metroidvania,
            ]
        }
    }
    
    struct Adventure: GenericStruct {
        var name = "Adventure"
        
        static let text_adventures = "Text Adventures"
        
        static let graphic_adventures = "Graphic Adventures"
        
        static let visual_Novels = "Visual Novels"
        
        static let interactive_movie = "Interactive Movie"
        
        static let realtime_3d = "Realtime 3D"
        
        var types:[String] {
            return [
                Adventure.text_adventures,
                Adventure.graphic_adventures,
                Adventure.visual_Novels,
                Adventure.interactive_movie,
                Adventure.realtime_3d
            ]
        }
    }
    
    struct Role_Playing: GenericStruct{
        var name = "Role Playing"
        
        static let action_RPG = "Action RPG"
        
        static let mmorpg = "MMORPG"
        
        static let rougelikes = "Rouguelikes"
        
        static let tactical_RPG = "Tactical RPG"
        
        static let jRPG = "JRPG"
        
        static let sandbox_RPG = "Sandbox RPG"
        
        static let first_person_party_based_RPG = "First-person Party-based RPG"
        
        var types:[String] {
            return [
                Role_Playing.action_RPG,
                Role_Playing.mmorpg,
                Role_Playing.rougelikes,
                Role_Playing.tactical_RPG,
                Role_Playing.jRPG,
                Role_Playing.sandbox_RPG,
                Role_Playing.first_person_party_based_RPG
            ]
        }
    }
    
    struct Simulation: GenericStruct {
        var name = "Simulation"
        
        static let construction_And_Management_Simulation = "Construction & Management Simulation"
        
        static let life_Simulation = "Life Simulation"
        
        static let vehicle_Simulation = "Vehicle Simulation"
        
        var types:[String] {
            return [
                Simulation.construction_And_Management_Simulation,
                Simulation.life_Simulation,
                Simulation.vehicle_Simulation
            ]
        }
    }
    
    struct Strategy: GenericStruct {
        var name = "Strategy"
        
        static let _4X = "4X"
        
        static let artillery = "Artillery"
        
        static let realtime_strategy = "Realtime Strategy"
        
        static let realtime_tactics = "Realtime Tactics"
        
        static let multiplayer_Online_Battle_Arena = "Multiplayer Online Battle Arena"
        
        static let tower_Defense = "Tower Defense"
        
        static let turn_based_Strategy = "Turn Based Strategy"
        
        static let turn_based_tactics = "Turn Based Tactics"
        
        static let wargame = "Wargame"
        
        static let grand_Strategy_Wargame = "Grand Strategy Wargame"
        
        var types:[String] {
            return [
                Strategy._4X,
                Strategy.artillery,
                Strategy.realtime_strategy,
                Strategy.multiplayer_Online_Battle_Arena,
                Strategy.tower_Defense,
                Strategy.turn_based_Strategy,
                Strategy.turn_based_tactics,
                Strategy.wargame,
                Strategy.grand_Strategy_Wargame
            ]
        }
    }
    
    struct Sports: GenericStruct {
        var name = "Sports"
        
        static let racing = "Racing"
        
        static let team_Sports = "Team Sports"
        
        static let competitive = "Competitive"
        
        static let sports_based_Fighting = "Sports-based Fighting"
        
        var types:[String] {
            return [
                Sports.racing,
                Sports.team_Sports,
                Sports.competitive,
                Sports.sports_based_Fighting
            ]
        }
    }
    
    struct Puzzle: GenericStruct {
        var name = "Puzzle"
        
        static let logic = "Logic"
        
        static let trivia = "Trivia"
        
        var types:[String] {
            return [
                Puzzle.logic,
                Puzzle.trivia
            ]
        }
    }
    
    struct Idle: GenericStruct {
        var name = "Idle"
        
        static let idle_gaming = "Idle Gaming"
        
        static let casual = "Casual"
        
        static let party = "Party"
        
        static let programming = "Programming"
        
        static let board_game_card = "Board Game/Card"
        
        static let massive_Multiplayer_Online = "Massive multiplayer online"
        
        static let advergame = "Advergame"
        
        static let art = "Art"
        
        static let educational = "Educational"
        
        static let exergame = "Exergame"
        
        var types:[String] {
            return [
                Idle.idle_gaming,
                Idle.casual,
                Idle.party,
                Idle.programming,
                Idle.board_game_card,
                Idle.massive_Multiplayer_Online,
                Idle.advergame,
                Idle.art,
                Idle.educational,
                Idle.exergame
            ]
        }
    }
    
    static var allGenreNames:[GenericStruct] {
        return [
            GameGenre.Action(),
            GameGenre.Action_Adventure(),
            GameGenre.Adventure(),
            GameGenre.Role_Playing(),
            GameGenre.Puzzle(),
            GameGenre.Strategy(),
            GameGenre.Sports(),
            GameGenre.Idle()
        ]
    }
    
    static var listObjects: [ListObject] {
        return GameGenre.allGenreNames.map({
            genre -> ListObject in
            let types = genre.types
            let items = types.map({ ListItem(itemValue: $0, itemDescription: $0, itemSubtitle: nil) })
            return ListObject(sectionName: genre.name, items: items)
        })
    }
}

struct ListItems {
    static var packagingListItems: [ListItem] {
        return ["Loose", "Boxed", "Digital", "Damaged"]
            .enumerated()
            .map({ ListItem(itemValue: NSNumber(value: $0.offset), itemDescription: $0.element, itemSubtitle: nil) })
    }
}

struct SpokenCommand {
    var commandPhrase: String
    var action: Selector?
    var block: (()->Void)?
    
    init(commandPhrase: String, action: Selector?) {
        self.commandPhrase = commandPhrase
        self.action = action
    }
    
    init(commandPhrase: String, block: (()->Void)?) {
        self.commandPhrase = commandPhrase
        self.block = block
    }
}

struct CommandToSpeak: Equatable  {
    static let openConsole = "OPEN CONSOLE"
    static let goHome = "GO HOME"
    static let goBackToDashboard = "GO BACK TO DASHBOARD"
    static let goBackToConsoles = "GO BACK TO CONSOLES"
    static let goBackToConsoleList = "GO BACK TO CONSOLE LIST"
    static let goBack = "GO BACK"
    static let repeatThat = "REPEAT THAT"
    static let next = "NEXT"
    static let addNewConsole = "ADD NEW CONSOLE"
    static let updateConsole = "UPDATE CONSOLE"
    static let addNewGame = "ADD NEW GAME"
    static let updateGame = "UPDATE GAME"
    static let findGame = "FIND GAME"
    static let closeThat = "CLOSE THAT"
    static let help = "HELP"
}

class SpokenCommands: NSObject {
    
    fileprivate static var tempShared: SpokenCommands?
    static var shared: SpokenCommands {
        if tempShared == nil {
            tempShared = SpokenCommands()
        }
        
        return tempShared ?? SpokenCommands()
    }
    
    var commands: [SpokenCommand] = []
    
    func addNewCommand(phrase: String, action: Selector?) {
        commands.append( SpokenCommand(commandPhrase: phrase, action: action) )
    }
    
    func addNewCommand(phrase: String, block: (()->Void)?) {
        commands.append( SpokenCommand(commandPhrase: phrase, block: block) )
    }
    
    func evaluteCommand(_ commandPhrase: String, completion: (String?) -> Void) {
        
        for command in commands {
            guard commandPhrase.contains(command.commandPhrase) else { continue }
            
            if let action = command.action {
                perform(action)
            } else {
                command.block?()
            }
            completion(command.commandPhrase)
        }
        
        completion(nil)
    }
}

