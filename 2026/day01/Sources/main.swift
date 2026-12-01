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


func parse( input: AOCinput ) -> [ Int : Int ] {
    let IDnumbers = input.lines.map { Int( $0 )! }
    return IDnumbers.reduce(into: [ Int : Int ]() ) { $0[ $1, default: 0 ] += 1 }
}


func part1( input: AOCinput ) -> String {
    let histogram = parse( input: input )
    let sorted = histogram.sorted(by: { $0.value > $1.value } )
    return "\( sorted[0].key * sorted[1].key * sorted[2].key )"
}


func part2( input: AOCinput ) -> String {
    let histogram = parse( input: input )
    let sorted = histogram.sorted(by: { $0.value < $1.value } )
    return "\( sorted[0].key * sorted[1].key * sorted[2].key )"
}


try print( projectInfo() )
try runTests( part1: part1 )
try runTests( part2: part2 )
try solve( part1: part1 )
try solve( part2: part2 )
