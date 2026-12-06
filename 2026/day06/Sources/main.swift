//
//         FILE: day06.swift
//  DESCRIPTION: Advent of Code 2026 Day 6: Obscured Airfield
//        NOTES: ---
//       AUTHOR: Mark T. Johnson, markj@matzsoft.com
//    COPYRIGHT: © 2026 MATZ Software & Consulting. All rights reserved.
//      VERSION: 1.0
//      CREATED: 12/05/26 21:00:02
//

import Foundation
import Library
import MATZMiscSwiftLibrary

struct Light {
    let id: Int
    let connections: [Int]
    
    init( id: Int, connections: [Int] ) {
        self.id = id
        self.connections = connections
    }
    
    init( connecctions: String ) {
        let ids = connecctions.split { "-,".contains( $0 ) }.map { Int( $0 )! }
        self.id = ids[0]
        self.connections = Array( ids[1...] )
    }
    
    func add( ids: [Int] ) -> Light {
        Light( id: self.id, connections: self.connections + ids )
    }
}


struct Puzzle {
    let lights: [ Int : Light ]
    var usedIDs: Set<Int>
    
    init( lines: [String] ) {
        usedIDs = Set()
        lights = lines.reduce( into: [ Int : Light ]() ) { lights, line in
            let light = Light( connecctions: line )
            if let old = lights[light.id] {
                lights[light.id] = old.add( ids: light.connections )
            } else {
                lights[light.id] = light
            }
            for connection in light.connections {
                if let old = lights[connection] {
                    lights[connection] = old.add( ids: [light.id] )
                } else {
                    lights[connection] = Light( id: connection, connections: [ light.id ] )
                }
            }
        }
    }
    
    mutating func untangle() -> [[Light]] {
        var network = [ firstRow() ]
        repeat {
            network.append( nextRow( puzzle: network ) )
        } while network.last!.first!.connections.count == 3
        return network
    }
    
    mutating func firstRow() -> [Light] {
        let corner = lights.first( where: { $0.value.connections.count == 2 } )!.value
        var row = [ corner ]
        var next = lights[ corner.connections[0] ]!
        
        usedIDs.insert( corner.id )
        while true {
            row.append( next )
            usedIDs.insert( next.id )
            guard next.connections.count == 3 else { break }
            let nextConnection = next.connections.first { !usedIDs.contains( $0 ) && lights[$0]!.connections.count < 4 }!
            next = lights[nextConnection]!
        }
        return row
    }
    
    mutating func nextRow( puzzle: [[Light]] ) -> [Light] {
        var row: [Light]
        if puzzle.count == 1 {
            let id = puzzle[0].first!.connections[1]
            row = [ lights[id]! ]
            usedIDs.insert( id )
        } else {
            let id = puzzle.last!.first!.connections.first { !usedIDs.contains( $0 ) && lights[$0]!.connections.count < 4 }!
            row = [ lights[id]! ]
            usedIDs.insert( id )
        }
        for index in 1 ..< puzzle.last!.count {
            let set1 = Set( puzzle.last![index].connections )
            let set2 = Set( row[index-1].connections )
            let intersection = set1.intersection( set2 )
            let candidate = intersection.first { !usedIDs.contains( $0 ) }!
            row.append( lights[candidate]! )
            usedIDs.insert( candidate )
        }
        return row
    }
}


func parse( input: AOCinput ) -> [ Int : Light ] {
    return input.lines.reduce( into: [ Int : Light ]() ) { lights, line in
        let light = Light( connecctions: line )
        if let old = lights[light.id] {
            lights[light.id] = old.add( ids: light.connections )
        } else {
            lights[light.id] = light
        }
        for connection in light.connections {
            if let old = lights[connection] {
                lights[connection] = old.add( ids: [light.id] )
            } else {
                lights[connection] = Light( id: connection, connections: [ light.id ] )
            }
        }
    }
}


func part1( input: AOCinput ) -> String {
    var puzzle = Puzzle( lines: input.lines )
    let untangled = puzzle.untangle()
    let middle = untangled.count / 2
    return "\(untangled[middle][middle].id)"
}


//func part1( input: AOCinput ) -> String {
//    let lights = parse( input: input )
//    let corner = lights.first( where: { $0.value.connections.count == 2 } )!.value
//    let counts = Dictionary( lights.map { ( $0.value.connections.count, 1 ) }, uniquingKeysWith: + )
//    var puzzle = [[ corner.id ]]
//    var next = lights[ corner.connections[0] ]!
//    while true {
//        let last = puzzle[0].last
//        puzzle[0].append( next.id )
//        let count = lights[next.id]!.connections.count
//        guard count == 3 else { break }
//        let nextConnection = next.connections.first( where: { $0 != last && lights[$0]!.connections.count < 4 } )!
//        next = lights[nextConnection]!
//    }
//    return "\(puzzle[0].count)"
//}


func part2( input: AOCinput ) -> String {
    let something = parse( input: input )
    return ""
}


try print( projectInfo() )
try runTests( part1: part1 )
try runTests( part2: part2 )
try solve( part1: part1 )
try solve( part2: part2 )
