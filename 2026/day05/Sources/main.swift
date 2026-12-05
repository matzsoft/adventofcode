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

var seen = Set( [ 0 ] )

struct Button {
    enum ButtonType {
        case append, multiply, divide, replace, octal, backspace
    }
    
    let type: ButtonType
    let affectsZero: Bool
    let values: [Int]
    
    init( name: String ) {
        switch name.first! {
        case "o":
            type = .octal
            affectsZero = false
            values = []
        case "b":
            type = .backspace
            affectsZero = false
            values = []
        case "*":
            type = .multiply
            affectsZero = false
            values = [ Int( name.dropFirst() )! ]
        case "/":
            type = .divide
            affectsZero = false
            values = [ Int( name.dropFirst() )! ]
        case let c where c.isWholeNumber:
            if name.contains( "-" ) {
                type = .replace
                values = name.split( separator: "->" ).map { Int( $0 )! }
                affectsZero = values[0] == 0
            } else {
                type = .append
                affectsZero = true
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
    
    func reachable( from: Int, steps: Int, buttons: [Button] ) -> Set<Int> {
        if steps == 0 || from == 0 && !affectsZero { return Set( [ from ] ) }
        let result = action( from: from )
        if from == result { return Set<Int>() }
        let next = buttons.reduce( into: Set<Int>() ) { next, button in
            next.formUnion( button.reachable( from: result, steps: steps - 1, buttons: buttons ) )
        }
        
        return Set( [ from ] ).union( next )
    }
    
    @MainActor func allReachable( from: Int, buttons: [Button] ) -> Void {
        if from == 0 && !affectsZero { return }
        let result = action( from: from )
        if seen.insert( result ).inserted {
            buttons.forEach { $0.allReachable( from: result, buttons: buttons ) }
        }
    }
}

func parse( input: AOCinput ) -> [Button] {
    return input.line.split { "[ ]".contains( $0 ) }.map { Button( name: String( $0 ) ) }
}


func part1( input: AOCinput ) -> String {
    let buttons = parse( input: input )
    let reachable = buttons.reduce( into: Set<Int>() ) { reachable, button in
        reachable.formUnion( button.reachable( from: 0, steps: 3, buttons: buttons ) )
    }
    return "\(reachable.reduce( 0, + ))"
}


@MainActor func part2( input: AOCinput ) -> String {
    seen = Set( [0] )
    let buttons = parse( input: input )
    buttons.forEach { $0.allReachable( from: 0, buttons: buttons ) }
    return "\(seen.reduce( 0, + ))"
}


try print( projectInfo() )
try runTests( part1: part1 )
try runTests( part2: part2 )
try solve( part1: part1 )
try solve( part2: part2 )
