//
//         FILE: day07.swift
//  DESCRIPTION: Advent of Code 2026 Day 7: Lava Flows
//        NOTES: ---
//       AUTHOR: Mark T. Johnson, markj@matzsoft.com
//    COPYRIGHT: © 2026 MATZ Software & Consulting. All rights reserved.
//      VERSION: 1.0
//      CREATED: 12/06/26 21:00:02
//

import Foundation
import Library
import MATZMiscSwiftLibrary

extension Point2D {
    func between( other: Point2D ) -> Point2D {
        Point2D( x: ( self.x + other.x ) / 2, y: ( self.y + other.y ) / 2 )
    }
}

enum LocationType { case at, from, between }

struct Location {
    let name: String
    let type: LocationType
    let point: Point2D
    let name1: String
    let name2: String
    
    internal init(name: String, type: LocationType, point: Point2D, name1: String, name2: String) {
        self.name = name
        self.type = type
        self.point = point
        self.name1 = name1
        self.name2 = name2
    }
    
    init( line: String ) {
        let words = line.split { " ,".contains( $0 ) }.map { String( $0 ) }
        name = words[0]
        switch words[2] {
        case "at":
            type = .at
            point = Point2D( x: Int( words[3] )!, y: Int( words[4] )! )
            name1 = ""
            name2 = ""
        case "between":
            type = .between
            point = Point2D.origin
            name1 = words[3]
            name2 = words[5]
        default:
            type = .from
            point = Point2D( x: Int( words[2] )!, y: Int( words[3] )! )
            name1 = words[5]
            name2 = ""
        }
    }
}


struct Instructions {
    var instructions: [ String : Location ]
    
    init( lines: [String] ) {
        instructions = lines.reduce( into: [ String : Location ]() ) { instructions, line in
            let location = Location( line: line )
            switch location.type {
            case .at:
                instructions[location.name] = location
            case .from:
                if let from = instructions[location.name1], from.type == .at {
                    instructions[location.name] = Location(
                        name: location.name, type: .at, point: from.point + location.point, name1: "", name2: ""
                    )
                } else {
                    instructions[location.name] = location
                }
            case .between:
                if let between1 = instructions[location.name1], between1.type == .at {
                    if let between2 = instructions[location.name2], between2.type == .at {
                        instructions[location.name] = Location(
                            name: location.name, type: .at,
                            point: between1.point.between( other: between2.point ), name1: "", name2: ""
                        )
                    } else {
                        instructions[location.name] = location
                    }
                } else {
                    instructions[location.name] = location
                }
            }
        }
    }
    
    mutating func resolve( name: String ) -> Point2D {
        guard let instruction = instructions[name] else { fatalError( "Uh oh" ) }
        switch instruction.type {
        case .at:
            return instruction.point
        case .from:
            let value = resolve( name: instruction.name1 ) + instruction.point
            instructions[name] = Location( name: name, type: .at, point: value, name1: "", name2: "" )
            return value
        case .between:
            let point1 = resolve( name: instruction.name1 )
            let point2 = resolve( name: instruction.name2 )
            let value = point1.between( other: point2 )
            instructions[name] = Location( name: name, type: .at, point: value, name1: "", name2: "" )
            return value
        }
    }
}


func parse( input: AOCinput ) -> Any? {
    return nil
}

// x != 15904,14269
func part1( input: AOCinput ) -> String {
    var instructions = Instructions( lines: input.lines )
    let location = instructions.resolve( name: "SHOVEL" )
    return "\(location.x),\(location.y)"
}


func part2( input: AOCinput ) -> String {
//    let names = input.lines.map { String( $0.split( separator: " ").first! ) }
//    let counts = Dictionary( names.map { ( $0, 1 ) }, uniquingKeysWith: + )
//    print( names.count )
//    print( counts.count )
//    for ( key, value ) in counts where value > 1 {
//        print( "\(key) = \(value)" )
//    }
//    var instructions = Instructions( lines: input.lines )
//    let location = instructions.resolve( name: "X" )
//    return "\(location.x),\(location.y)"
    return ""
}


try print( projectInfo() )
try runTests( part1: part1 )
try runTests( part2: part2 )
try solve( part1: part1 )
try solve( part2: part2 )
