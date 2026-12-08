//
//         FILE: day08.swift
//  DESCRIPTION: Advent of Code 2026 Day 8: Word Pass
//        NOTES: ---
//       AUTHOR: Mark T. Johnson, markj@matzsoft.com
//    COPYRIGHT: © 2026 MATZ Software & Consulting. All rights reserved.
//      VERSION: 1.0
//      CREATED: 12/07/26 21:00:02
//

import Foundation
import Library
import MATZMiscSwiftLibrary

struct PasswordParameters {
    let seed: String
    let start: Int
    let length: Int
    
    init( lines: [String] ) {
        let words = lines.map { $0.split { ": ".contains( $0 ) } }
        seed = String( words[0][1] )
        start = Int( words[1][2] )!
        length = Int( words[2][2] )!
    }
}


func expand( parameters: PasswordParameters ) -> [Character] {
    var current = Array( parameters.seed )
    let needed = parameters.start + parameters.length + 1
    for n in 0 ..< Int.max {
        guard current.count < needed else { break }
        let next = current[ n ..< 2 * n + 1 ]
        current += next.reversed()
    }
    return current
}


func parse( input: AOCinput ) -> Any? {
    return nil
}


// x != wbdfdvswfdhvswww
func part1( input: AOCinput ) -> String {
    let parameters = PasswordParameters( lines: input.lines )
    let expanded = expand( parameters: parameters )
    let result = expanded[ parameters.start - 1 ..< parameters.start - 1 + parameters.length ]
    return "\(String(result))"
}


func part2( input: AOCinput ) -> String {
    let something = parse( input: input )
    return ""
}


try print( projectInfo() )
try runTests( part1: part1 )
try runTests( part2: part2 )
try solve( part1: part1 )
try solve( part2: part2 )
