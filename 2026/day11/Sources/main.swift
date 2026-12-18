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

extension Range<Int> {
    func merge( with: Range<Int> ) -> [ Range<Int> ] {
        if let union = self.union( other: with ) { return union.isEmpty ? [] : [ union ] }
        return [ self, with ].sorted { $0.lowerBound < $1.lowerBound }
    }
}

struct Instruction {
    let opcode: Opcode
    let value: Int
    let operationalRange: Range<Int>
    let excludedRange: Range<Int>
    let reverseRange: Range<Int>
    let execute: (Int) -> Int
    let reverseValue: (Int) -> Int
    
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
            operationalRange = Int.min ..< Int.max
            excludedRange = 0 ..< 0
            reverseRange = Int.min ..< Int.max
        } else {
            let other = Int( words[8] )!
            if words[7] == "<" {
                operationalRange = Int.min ..< other
                excludedRange = other ..< Int.max
                switch opcode {
                case .minus: reverseRange = value - other + 1 ..< Int.max
                case .plus: reverseRange = Int.min ..< value + other
                }
            } else {
                operationalRange = other + 1 ..< Int.max
                excludedRange = Int.min ..< other + 1
                switch opcode {
                case .minus: reverseRange = Int.min ..< value - other
                case .plus: reverseRange = value + other + 1 ..< Int.max
                }
            }
        }
        
        switch opcode {
        case .minus:
            execute = { [ operationalRange, value ] acc in
                operationalRange.contains(acc) ? value - acc : acc
            }
            reverseValue = { [ value ] acc in value - acc }
        case .plus:
            execute = { [ operationalRange, value ] acc in
                operationalRange.contains(acc) ? acc + value : acc
            }
            reverseValue = { [ value ] acc in acc - value }
        }
    }
    
    func reverseRange( range: Range<Int> ) -> Range<Int> {
        let reverseLowerBound = reverseValue( range.lowerBound )
        let reverseUpperBound = reverseValue( range.upperBound )
        switch opcode {
        case .plus:
            if range.count == 1 { return reverseLowerBound ..< reverseLowerBound + 1 }
            return reverseLowerBound ..< reverseUpperBound
        case .minus:
            if range.count == 1 { return reverseUpperBound + 1 ..< reverseUpperBound + 2 }
            return reverseUpperBound + 1 ..< reverseLowerBound + 1
        }
    }

    func reverse( range: Range<Int> ) -> [Range<Int>] {
        let reverseRange = reverseRange( range: range )
        let workingRange = operationalRange.clamped( to: reverseRange )
        let excludeRange = excludedRange.clamped( to: range )
        
        return workingRange.merge( with: excludeRange )
    }
}

struct Computer {
    let instructions: [Instruction]
    
    init( lines: [String] ) {
        instructions = lines.map { Instruction( line: $0 ) }
    }
    
    func run( acc: Int ) -> Int {
        return instructions.reduce( acc ) { $1.execute( $0 ) }
    }
    
    func reverse( acc: Int ) -> Int {
        var ranges = [ acc ..< acc + 1 ]
        for instruction in instructions.reversed() {
            var newRanges = [Range<Int>]()
            for range in ranges {
                let newArray = instruction.reverse( range: range )
                newRanges = ( newRanges + newArray ).condensed
            }
            ranges = newRanges
        }
        return ranges.map { $0.count }.reduce( 0, + )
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
