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

let colors = Array( "roygbv")


func check( barcode: [Character], instructions: [Character] ) -> Bool {
    let attempt = Array( String( repeating: String( instructions ), count: barcode.count ).prefix( barcode.count) )
    return attempt.indices.allSatisfy { barcode[$0] == "?" || barcode[$0] == attempt[$0] }
}


func find( barcode: [Character], instructions: [Character] ) -> [[Character]] {
    let index = instructions.count
    
    if barcode[index] != "?" {
        let trial = instructions + [ barcode[index] ]
        if check( barcode: barcode, instructions: trial ) { return [ trial ] }
        return find( barcode: barcode, instructions: trial )
    } else {
        for color in colors {
            let trial = instructions + [ color ]
            if check( barcode: barcode, instructions: trial ) { return [ trial ] }
        }
        var results = [[Character]]()
        for color in colors {
            let trial = instructions + [ color ]
            results.append( contentsOf: find(barcode: barcode, instructions: trial ) )
        }
        return results
    }
}


func parse( input: AOCinput ) -> [[Character]] {
    input.lines.map { Array( $0 ) }
}


func part1( input: AOCinput ) -> String {
    let barcodes = parse( input: input )
    let count = barcodes.reduce( 0 ) { count, barcode in
        let current = find( barcode: barcode, instructions: [] ).map { $0.count }.min()!
//        print( current )
        return count + current
    }
    return "\(count)"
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
