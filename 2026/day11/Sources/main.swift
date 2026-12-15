//
//         FILE: day11.swift
//  DESCRIPTION: Advent of Code 2026 Day 11: Sprawling Warehouse
//        NOTES: ---
//       AUTHOR: Mark T. Johnson, markj@matzsoft.com
//    COPYRIGHT: © 2026 MATZ Software & Consulting. All rights reserved.
//      VERSION: 1.0
//      CREATED: 12/10/26 21:00:01
//

import Foundation
import Library
import MATZMiscSwiftLibrary

enum Opcode { case plus, minus }
enum Condition { case none, less, greater }

struct Instruction {
    let opcode: Opcode
    let condition: Condition
    let value: Int
    let other: Int
    
    init( line: String ) {
        let words = line.split(separator: " " )
        if words[3] == "+" {
            opcode = .plus
            value = Int( words[4] )!
        } else {
            opcode = .minus
            value = Int( words[2] )!
        }
        if words.count < 6 {
            condition = .none
            other = 0
        } else {
            condition = words[7] == "<" ? .less : .greater
            other = Int( words[8] )!
        }
    }
    
    func conditionSatisfied( acc: Int ) -> Bool {
        switch condition {
        case .none:
            return true
        case .less:
            return acc < other
        case .greater:
            return acc > other
        }
    }
    
    func execute( acc: Int ) -> Int {
        guard conditionSatisfied( acc: acc ) else { return acc }
        switch opcode {
        case .minus: return value - acc
        case .plus: return acc + value
        }
    }
    
    func reverse( acc: Int ) -> [Int] {
        let original = {
            switch opcode {
            case .minus: return value - acc
            case .plus: return acc - value
            }
        }()
        var result = [Int]()
        if conditionSatisfied( acc: original ) { result.append( original ) }
        if condition != .none && !conditionSatisfied( acc: acc ) { result.append( acc ) }
        return result
    }
}

struct Computer {
    let instructions: [Instruction]
    
    init( lines: [String] ) {
        instructions = lines.map { Instruction( line: $0 ) }
    }
    
    func run( acc: Int ) -> Int {
        var acc = acc
        for instruction in instructions {
            acc = instruction.execute( acc: acc )
        }
        return acc
    }
    
    func reverse( acc: Int ) -> Int {
        var values = Set( [ acc ] )
        for instruction in instructions.reversed() {
            var newValues = Set<Int>()
            for value in values {
                for newValue in instruction.reverse( acc: value ) {
                    newValues.insert( newValue )
                }
            }
            values = newValues
        }
        return values.count
    }
}


func part1( input: AOCinput ) -> String {
    let computer = Computer( lines: input.lines )
    return "\(computer.run( acc: 2026 ))"
}


func part2( input: AOCinput ) -> String {
    let computer = Computer( lines: input.lines )
    return "\(computer.reverse( acc: 2026 ))"
}


try print( projectInfo() )
try runTests( part1: part1 )
try runTests( part2: part2 )
try solve( part1: part1 )
try solve( part2: part2 )
