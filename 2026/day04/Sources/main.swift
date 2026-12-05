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
    barcode.indices.allSatisfy { barcode[$0] == "?" || barcode[$0] == instructions[ $0 % instructions.count] }
}


func locate( barcode: [Character], instructions: [Character] ) -> Int? {
    let index = instructions.count
    
    if barcode[index] != "?" {
        let trial = instructions + [ barcode[index] ]
        if check( barcode: barcode, instructions: trial ) { return index + 1 }
        return locate( barcode: barcode, instructions: trial )
    } else {
        for color in colors {
            if stride(
                from: index, to: barcode.count, by: instructions.count + 1
            ).allSatisfy( { barcode[$0] == "?" || barcode[$0] == color } ) {
                let trial = instructions + [ color ]
                if check( barcode: barcode, instructions: trial ) { return index + 1 }
            }
        }
    }
    return nil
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


func part1( input: AOCinput ) -> String {
    let barcodes = input.lines.map { Array( $0 ) }
    let count = barcodes.reduce( 0 ) { $0 + find( barcode: $1, instructions: [] ).map { $0.count }.min()! }
    return "\(count)"
}


func trial1( input: AOCinput ) -> String {
    let barcodes = input.lines.map { Array( $0 ) }
    let count = barcodes.reduce( 0 ) { $0 + locate( barcode: $1, instructions: [] )! }
    return "\(count)"
}


func part2( input: AOCinput ) -> String {
    return ""
}


try print( projectInfo() )
try runTests( part1: part1 )
//try runTests( part1: trial1 )
try runTests( part2: part2 )
try solve( part1: part1 )
//try solve( part1: trial1 )
try solve( part2: part2 )
