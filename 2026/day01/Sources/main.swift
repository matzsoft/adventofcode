//
//         FILE: day01.swift
//  DESCRIPTION: Advent of Code 2026 Day 1: Dusty Shed
//        NOTES: ---
//       AUTHOR: Mark T. Johnson, markj@matzsoft.com
//    COPYRIGHT: © 2026 MATZ Software & Consulting. All rights reserved.
//      VERSION: 1.0
//      CREATED: 11/30/26 22:16:48
//

import Foundation
import Library
import MATZMiscSwiftLibrary


func result( _ input: AOCinput, _ sortBy: ( Int, Int ) -> Bool ) -> String {
    String(
        input.lines.map { Int( $0 )! }
            .reduce( into: [ Int : Int ]() ) { $0[ $1, default: 0 ] += 1 }
            .sorted( by: { sortBy( $0.value, $1.value ) } )[..<3]
            .map { $0.key }
            .reduce( 1, * )
    )
}


func part1( input: AOCinput ) -> String {
    result( input, > )
}


func part2( input: AOCinput ) -> String {
    result( input, < )
}


try print( projectInfo() )
try runTests( part1: part1 )
try runTests( part2: part2 )
try solve( part1: part1 )
try solve( part2: part2 )
