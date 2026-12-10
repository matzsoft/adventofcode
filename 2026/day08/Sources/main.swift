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

func sqrt( _ x: Int ) -> Int { Int( sqrt( Double( x ) ) ) }


struct PasswordParameters {
    let seed: String
    let start: Int
    let length: Int
    
    init( seed: String, start: Int, length: Int) {
        self.seed = seed
        self.start = start
        self.length = length
    }
    
    init( lines: [String] ) {
        let words = lines.map { $0.split { ": ".contains( $0 ) } }
        seed = String( words[0][1] )
        start = Int( words[1][2] )!
        length = Int( words[2][2] )!
    }
    
    func expand() -> [Character] {
        let needed = start + length - 1
        var current = Array( seed )
        for n in 0 ..< Int.max {
            guard current.count < needed else { break }
            let next = current[ n ..< 2 * n + 1 ]
            current += next.reversed()
        }
        return current
    }
    
    func easyPassword() -> String {
        String( expand()[ start - 1 ..< start - 1 + length ] )
    }
    
    func expand( steps: Int ) -> [Character] {
        var current = Array( seed )
        for n in 0 ..< steps {
            let next = current[ n ..< 2 * n + 1 ]
            current += next.reversed()
        }
        return current
    }
    
    func character( at: Int ) -> Character {
        var at = at
        
        while at >= seed.count {
            let index = at - seed.count
            let block = ( 1 + sqrt( 8 * index + 1 ) ) / 2
            let k = index - block * ( block - 1 ) / 2
            at = 2 * block - 2 - k
        }
        
        return Array( seed )[at]
    }
}


func part1( input: AOCinput ) -> String {
    let parameters = PasswordParameters( lines: input.lines )
    return "\(parameters.easyPassword())"
}


func part2( input: AOCinput ) -> String {
    let parameters = PasswordParameters( lines: input.lines )
    let realStart = parameters.start + 100000000000000 - 1
    let expanded = ( realStart ..< realStart + parameters.length ).reduce(into: [Character]() ) {
        $0.append( parameters.character(at: $1 ) )
    }
    return String( expanded )
}


try print( projectInfo() )
try runTests( part1: part1 )
try runTests( part2: part2 )
try solve( part1: part1 )
try solve( part2: part2 )
