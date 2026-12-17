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
    
    func reverseValue( acc: Int ) -> Int {
        switch opcode {
        case .minus: return value - acc
        case .plus: return acc - value
        }
    }
    
    func reverseRange( range: Range<Int> ) -> Range<Int> {
        let reverseLowerBound = reverseValue( acc: range.lowerBound )
        let reverseUpperBound = reverseValue( acc: range.upperBound )
        switch opcode {
        case .plus:
            if range.count == 1 { return reverseLowerBound ..< reverseLowerBound + 1 }
            return reverseLowerBound ..< reverseUpperBound
        case .minus:
            if range.count == 1 { return reverseUpperBound + 1 ..< reverseUpperBound + 2 }
            return reverseUpperBound + 1 ..< reverseLowerBound + 1
        }
//        let reverseUpperBound = reverseValue( acc: range.upperBound )
//        let actualLowerBound = min( reverseLowerBound, reverseUpperBound )
//        let actualUpperBound = max( reverseLowerBound, reverseUpperBound )
//        return actualLowerBound ..< actualUpperBound
    }

    func reverse( range: Range<Int> ) -> [Range<Int>] {
        let reverseRange = reverseRange( range: range )
        
        switch condition {
        case .none:
            return [ reverseRange ]
        case .less, .greater:
            let satisfiedRange = condition == .less ? Int.min ..< other : other + 1 ..< Int.max
            let unsatisfiedRange = condition == .less ? other ..< Int.max : Int.min ..< other + 1
            var resultRanges = [Range<Int>]()
            if satisfiedRange.contains( reverseRange ) {
                resultRanges.append( reverseRange )
            } else if satisfiedRange.overlaps( reverseRange ) {
                let resultRange = satisfiedRange.clamped( to: reverseRange )
                if !resultRange.isEmpty { resultRanges.append( resultRange ) }
            }
            if unsatisfiedRange.contains( range ) {
                resultRanges.append( range )
            } else {
                let resultRange = unsatisfiedRange.clamped( to: range )
                if !resultRange.isEmpty { resultRanges.append( resultRange ) }
            }
            return resultRanges.condensed
        }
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
