//
//         FILE: day05.swift
//  DESCRIPTION: Advent of Code 2026 Day 5: Rhythmic Factory
//        NOTES: ---
//       AUTHOR: Mark T. Johnson, markj@matzsoft.com
//    COPYRIGHT: © 2026 MATZ Software & Consulting. All rights reserved.
//      VERSION: 1.0
//      CREATED: 12/04/26 21:00:02
//

import Foundation
import Library
import MATZMiscSwiftLibrary

struct Miccrowave {
    var reached: Set<Int>
    let buttons: [Button]
    
    init( description: String ) {
        reached = Set( [ 0 ] )
        buttons = description.split { "[ ]".contains( $0 ) }.map { Button( name: String( $0 ) ) }
    }
    
    mutating func reachable( maxPresses: Int? ) -> Set<Int> {
        for button in buttons {
            press( button: button, from: 0, maxPresses: maxPresses )
        }
        return reached
    }
    
    mutating func press( button: Button, from: Int, maxPresses: Int? ) -> Void {
        let result = button.action( from: from )
        let inserted = reached.insert( result ).inserted
        if let maxPresses, maxPresses > 1 {
            for button in buttons {
                press( button: button, from: result, maxPresses: maxPresses - 1 )
            }
        } else if inserted && maxPresses == nil {
            for button in buttons {
                press( button: button, from: result, maxPresses: maxPresses )
            }
        }
    }
}

struct Button {
    enum ButtonType { case append, multiply, divide, replace, octal, backspace }
    
    let type: ButtonType
    let values: [Int]
    
    init( name: String ) {
        switch name.first! {
        case "o":
            type = .octal
            values = []
        case "b":
            type = .backspace
            values = []
        case "*":
            type = .multiply
            values = [ Int( name.dropFirst() )! ]
        case "/":
            type = .divide
            values = [ Int( name.dropFirst() )! ]
        case let c where c.isWholeNumber:
            if name.contains( "-" ) {
                type = .replace
                values = name.split( separator: "->" ).map { Int( $0 )! }
            } else {
                type = .append
                values = [ Int( name )! ]
            }
        default:
            fatalError( "Invalid button label '\(name)'." )
        }
    }
    
    func action( from : Int ) -> Int {
        let result = {
            switch type {
            case .append:
                return from == 0 ? values[0] : Int( "\(from)\(values[0])" )!
            case .multiply:
                return from * values[0]
            case .divide:
                return from / values[0]
            case .replace:
                let chars = values.map { String( $0 ) }
                return Int( String( from ).replacing( chars[0], with: chars[1] ) )!
            case .octal:
                return Int( String( from, radix: 8 ) )!
            case .backspace:
                if from < 10 { return 0 }
                return Int( String( from ).dropLast() )!
            }
        }()
        
        return result < 10000 ? result : from
    }
}

func part1( input: AOCinput ) -> String {
    var microwave = Miccrowave( description: input.line )
    let reachable = microwave.reachable( maxPresses: 3 )
    return "\(reachable.reduce( 0, + ))"
}


@MainActor func part2( input: AOCinput ) -> String {
    var microwave = Miccrowave( description: input.line )
    let reachable = microwave.reachable( maxPresses: nil )
    return "\(reachable.reduce( 0, + ))"
}


try print( projectInfo() )
try runTests( part1: part1 )
try runTests( part2: part2 )
try solve( part1: part1 )
try solve( part2: part2 )
