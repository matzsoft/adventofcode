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

enum RelationType { case from, between, beyond }

struct Relation {
    let type: RelationType
    let vector: Point2D?
    let name1: String?
    let name2: String?
    
    internal init( type: RelationType, vector: Point2D? = nil, name1: String? = nil, name2: String? = nil ) {
        self.type = type
        self.vector = vector
        self.name1 = name1
        self.name2 = name2
    }
    
    init( words: [String] ) {
        if words[2] == "between" {
            type = .between
            vector = nil
            name1 = words[3]
            name2 = words[5]
        } else {
            type = .from
            vector = Point2D( x: Int( words[2] )!, y: Int( words[3] )! )
            name1 = words[5]
            name2 = nil
        }
    }
    
    func flipped( other: String ) -> Relation {
        guard type == .from else { return self }
        return Relation( type: .from, vector: Point2D.origin - vector!, name1: other )
    }
    
    func beyond1( other: String ) -> Relation {
        guard type == .between else { return self }
        return Relation( type: .beyond, name1: name2, name2: other )
    }
    
    func beyond2( other: String ) -> Relation {
        guard type == .between else { return self }
        return Relation( type: .beyond, name1: name1, name2: other )
    }
}

struct Location {
    let name: String
    let point: Point2D?
    let relations: [Relation]
    
    init( line: String ) {
        let words = line.split { " ,".contains( $0 ) }.map { String( $0 ) }
        name = words[0]
        if words[2] == "at" {
            point = Point2D( x: Int( words[3] )!, y: Int( words[4] )! )
            relations = []
        } else {
            point = nil
            relations = [ Relation( words: words ) ]
        }
    }
    
    init( name: String, point: Point2D ) {
        self.name = name
        self.point = point
        self.relations = []
    }
    
    init( name: String, relations: [Relation] ) {
        self.name = name
        point = nil
        self.relations = relations
    }
    
    func found( point: Point2D ) -> Location {
        Location( name: name, point: point )
    }
    
    func append( new: Relation ) -> Location {
        guard point == nil else { return self }
        return Location( name: name, relations: relations + [new] )
    }
    
    func prepend( new: Relation ) -> Location {
        guard point == nil else { return self }
        return Location( name: name, relations: [new] + relations )
    }
}


struct Instructions {
    var instructions: [ String : Location ]
    
    init( lines: [String] ) {
        instructions = lines.reduce( into: [ String : Location ]() ) { instructions, line in
            let location = Location( line: line )
            if location.point != nil {
                instructions[location.name] = location
            } else {
                let relation = location.relations.first!
                switch relation.type {
                case .from:
                    let other = relation.name1!
                    if let value = instructions[other]?.point {
                        instructions[location.name] = location.found( point: value + relation.vector! )
                    } else {
                        if let previous = instructions[location.name] {
                            instructions[location.name] = previous.append( new: location.relations.first! )
                        } else {
                            instructions[location.name] = location
                        }
                        let flipped = relation.flipped( other: location.name )
                        if let previous = instructions[other] {
                            instructions[other] = previous.prepend( new: flipped )
                        } else {
                            instructions[other] = Location( name: other, relations: [flipped] )
                        }
                    }
                case .between:
                    let name1 = relation.name1!
                    let name2 = relation.name2!
                    if let value1 = instructions[name1]?.point, let value2 = instructions[name2]?.point {
                        instructions[location.name] = location.found( point: value1.between( other: value2 ) )
                    } else {
                        if let previous = instructions[location.name] {
                            instructions[location.name] = previous.append( new: location.relations.first! )
                        } else {
                            instructions[location.name] = location
                        }
                        let beyond1 = relation.beyond1( other: location.name )
                        let beyond2 = relation.beyond2( other: location.name )
                        if let previous = instructions[name1] {
                            instructions[name1] = previous.prepend( new: beyond1 )
                        } else {
                            instructions[name1] = Location( name: name1, relations: [beyond1] )
                        }
                        if let previous = instructions[name2] {
                            instructions[name2] = previous.prepend( new: beyond2 )
                        } else {
                            instructions[name2] = Location( name: name2, relations: [beyond2] )
                        }
                    }
                case .beyond:
                    break
                }
            }
        }
    }
    
    func findBetween( location: Location, other: String ) -> String? {
        for relation in location.relations {
            if relation.type == .between {
                if relation.name1 == other { return relation.name2! }
                if relation.name2 == other { return relation.name1! }
            }
        }
        return nil
    }
    
    func findBeyond( location: Location, other: String ) -> String? {
        for relation in location.relations {
            if relation.type == .beyond {
                if relation.name1 == other { return relation.name2! }
                if relation.name2 == other { return relation.name1! }
            }
        }
        return nil
    }
    
    mutating func simplify() -> Void {
        while true {
            var changed = false
            for instruction in instructions.values where instruction.point == nil {
                LOOP: for relation in instruction.relations {
                    switch relation.type {
                    case .from:
                        if let value = instructions[relation.name1!]?.point {
                            instructions[instruction.name] = instruction.found( point: value + relation.vector! )
                            changed = true
                            break LOOP
                        }
                        if let other = findBetween( location: instruction, other: relation.name1! ) {
                            guard let location = instructions[other] else { fatalError( "Ouch" ) }
                            if let point = location.point {
                                instructions[instruction.name] = instruction.found(point: point + relation.vector! )
                                changed = true
                                break LOOP
                            }
                        }
                        if let other = findBeyond( location: instruction, other: relation.name1! ) {
                            guard let location = instructions[other] else { fatalError( "Ouch" ) }
                            if let point = location.point {
                                instructions[instruction.name] = instruction.found(point: point + relation.vector! )
                                changed = true
                                break LOOP
                            }
                        }
                    case .between:
                        if let value1 = instructions[relation.name1!]?.point, let value2 = instructions[relation.name2!]?.point {
                            let value = value1.between( other: value2 )
                            instructions[instruction.name] = instruction.found( point: value )
                            changed = true
                            break LOOP
                        }
                    case .beyond:
                        if let value1 = instructions[relation.name1!]?.point, let value2 = instructions[relation.name2!]?.point {
                            let value = value1 + ( value2 - value1 )
                            instructions[instruction.name] = instruction.found( point: value )
                            changed = true
                            break LOOP
                        }
                    }
                }
            }
            if !changed { break }
        }
    }
    
    mutating func resolve( name: String ) -> Point2D {
        guard let instruction = instructions[name] else { fatalError( "Uh oh" ) }
        if let point = instruction.point { return point }
        let relation = instruction.relations.last!
        switch relation.type {
        case .from:
            let value = resolve( name: relation.name1! ) + relation.vector!
            instructions[name] = instruction.found( point: value )
            return value
        case .between:
            let point1 = resolve( name: relation.name1! )
            let point2 = resolve( name: relation.name2! )
            let value = point1.between( other: point2 )
            instructions[name] = instruction.found( point: value )
            return value
        case .beyond:
            let point1 = resolve( name: relation.name1! )
            let point2 = resolve( name: relation.name2! )
            let value = point2 + ( point2 - point1 )
            instructions[name] = instruction.found( point: value )
            return value
        }
    }
}


func parse( input: AOCinput ) -> Any? {
    return nil
}

func part1( input: AOCinput ) -> String {
    var instructions = Instructions( lines: input.lines )
    let location = instructions.resolve( name: "SHOVEL" )
    return "\(location.x),\(location.y)"
}


func part2( input: AOCinput ) -> String {
//    var instructions = Instructions( lines: input.lines )
//    instructions.simplify()
//    print( instructions.instructions.values.filter { $0.point == nil }.count )
//    let location = instructions.resolve( name: "X" )
//    return "\(location.x),\(location.y)"
    return ""
}


try print( projectInfo() )
try runTests( part1: part1 )
try runTests( part2: part2 )
try solve( part1: part1 )
try solve( part2: part2 )
