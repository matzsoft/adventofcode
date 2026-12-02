//
//         FILE: day02.swift
//  DESCRIPTION: Advent of Code 2026 Day 2: Fulminating Farmland
//        NOTES: ---
//       AUTHOR: Mark T. Johnson, markj@matzsoft.com
//    COPYRIGHT: © 2026 MATZ Software & Consulting. All rights reserved.
//      VERSION: 1.0
//      CREATED: 12/01/26 21:09:41
//

import Foundation
import Library
import MATZMiscSwiftLibrary

let pattern = Array( "roygbv" )
let indices = pattern.indices.reduce(into: [ Character : Int ]() ) { $0[pattern[$1]] = $1 }

func parse( input: AOCinput ) -> [Character] {
    return Array( input.line )
}


func part1( input: AOCinput ) -> String {
    let program = parse( input: input )
    var current = 0
    var moves = 0
    
    for instruction in program {
        let index = indices[instruction]!
        
        moves += index <= current ? ( pattern.count - current + index ) : ( index - current )
        current = index
    }
    return "\(moves)"
}


func part2( input: AOCinput ) -> String {
    let program = parse( input: input )
    let counts = Dictionary( program.map { ( $0, 1 ) }, uniquingKeysWith: + )
    var current = 0
    var moves = pattern.count * counts[ pattern[current], default: 0 ]
    
    for next in pattern.indices.dropFirst().reversed() {
        if let count = counts[ pattern[next] ] {
            let jump = ( next - current + pattern.count ) % pattern.count
            moves += jump + pattern.count * ( count - 1 )
            current = next
        }
    }
    return "\(moves)"
}


try print( projectInfo() )
try runTests( part1: part1 )
try runTests( part2: part2 )
try solve( part1: part1 )
try solve( part2: part2 )
