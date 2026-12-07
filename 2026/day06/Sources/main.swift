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


struct Location {
    let id: Int
    let location: Point2D
}


struct Puzzle {
    let lights: [ Int : Light ]
    var usedIDs: Set<Int>
    var layout: [[Light]]
    
    init( lines: [String] ) {
        usedIDs = Set()
        layout = []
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
        layout = untangle()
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
    
    func find( ids: Int... ) -> [Location] {
        var ids = Set( ids )
        return layout.indices.reduce( into: [Location]() ) { locations, y in
            for x in layout[y].indices {
                let id = layout[y][x].id
                if ids.contains( id ) {
                    locations.append( Location( id: id, location: Point2D( x: x, y: y ) ) )
                    ids.remove( id )
                    if ids.isEmpty { return }
                }
            }
        }.sorted { $0.id < $1.id }
    }
}


func part1( input: AOCinput ) -> String {
    let puzzle = Puzzle( lines: input.lines )
    let middle = puzzle.layout.count / 2
    return "\(puzzle.layout[middle][middle].id)"
}


func part2( input: AOCinput ) -> String {
    let puzzle = Puzzle( lines: input.lines )
    let layoutLocations = puzzle.find( ids: 1, 2, 3, 7 )
    let desiredLocations = input.extras.map {
        let numbers = $0.split { "@,".contains( $0 ) }.map { Int( $0 )! }
        return Location( id: numbers[0], location: Point2D( x: numbers[1], y: numbers[2] ) )
    }
//    layoutLocations.forEach { print( $0 ) }
//    print( "------------" )
//    desiredLocations.forEach { print( $0 ) }
    
    let oldLocations = layoutLocations.map { CGPoint(x: $0.location.x, y: $0.location.y ) }
    let newLocations = desiredLocations.map { CGPoint(x: $0.location.x, y: $0.location.y ) }
    
    let ydiff23 = oldLocations[1].y - oldLocations[2].y
    let ydiff31 = oldLocations[2].y - oldLocations[0].y
    let ydiff12 = oldLocations[0].y - oldLocations[1].y

    let xdiff32 = oldLocations[2].x - oldLocations[1].x
    let xdiff13 = oldLocations[0].x - oldLocations[2].x
    let xdiff21 = oldLocations[1].x - oldLocations[0].x

    let determinant = oldLocations[0].x * ydiff23 + oldLocations[1].x * ydiff31 + oldLocations[2].x * ydiff12

    let a = ( newLocations[0].x * ydiff23 + newLocations[1].x * ydiff31 + newLocations[2].x * ydiff12 ) / determinant
    let b = ( newLocations[0].x * xdiff32 + newLocations[1].x * xdiff13 + newLocations[2].x * xdiff21 ) / determinant
    let c = ( newLocations[0].y * ydiff23 + newLocations[1].y * ydiff31 + newLocations[2].y * ydiff12 ) / determinant
    let d = ( newLocations[0].y * xdiff32 + newLocations[1].y * xdiff13 + newLocations[2].y * xdiff21 ) / determinant

    let xydiff23 = oldLocations[1].x * oldLocations[2].y - oldLocations[2].x * oldLocations[1].y
    let xydiff31 = oldLocations[2].x * oldLocations[0].y - oldLocations[0].x * oldLocations[2].y
    let xydiff12 = oldLocations[0].x * oldLocations[1].y - oldLocations[1].x * oldLocations[0].y
    
    let xTranslation = ( newLocations[0].x * xydiff23 + newLocations[1].x * xydiff31 + newLocations[2].x * xydiff12 ) / determinant
    let yTranslation = ( newLocations[0].y * xydiff23 + newLocations[1].y * xydiff31 + newLocations[2].y * xydiff12 ) / determinant

    let newX = Int( a * oldLocations[3].x + b * oldLocations[3].y + xTranslation )
    let newY = Int( c * oldLocations[3].x + d * oldLocations[3].y + yTranslation )

    return "\(newX),\(newY)"
}


try print( projectInfo() )
try runTests( part1: part1 )
try runTests( part2: part2 )
try solve( part1: part1 )
try solve( part2: part2 )
