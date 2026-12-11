//
//         FILE: day04.swift
//  DESCRIPTION: Advent of Code 2026 Day 4: Perilous Pier
//        NOTES: ---
//       AUTHOR: Mark T. Johnson, markj@matzsoft.com
//    COPYRIGHT: © 2026 MATZ Software & Consulting. All rights reserved.
//      VERSION: 1.0
//      CREATED: 12/03/26 21:00:02
//

import Foundation
import Library
import MATZMiscSwiftLibrary

func solve( barcode: [Character] ) -> Int {
    let known = barcode.indices.filter { barcode[$0] != "?" }
    OUTER: for length in 1 ... barcode.count {
        var map = [ Int : Character ]()
        for position in known {
            let slot = position % length
            if let solid = map[slot], solid != barcode[position] { continue OUTER }
            map[slot] = barcode[position]
        }
        return length
    }
    return 0
}


func part1( input: AOCinput ) -> String {
    let barcodes = input.lines.map { Array( $0 ) }
    let counts = barcodes.map { solve( barcode: $0 ) }
    return "\(counts.reduce( 0, + ))"
}


func part2( input: AOCinput ) -> String {
    let barcodes = input.lines.map { Array( $0 ) }
    return "\(solve(barcode: Array(barcodes.joined())))"
}


try print( projectInfo() )
try runTests( part1: part1 )
try runTests( part2: part2 )
try solve( part1: part1 )
try solve( part2: part2 )
