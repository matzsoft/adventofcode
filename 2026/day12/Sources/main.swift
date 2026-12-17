//
//         FILE: day12.swift
//  DESCRIPTION: Advent of Code 2026 Day 12: Unfathomable Workshop
//        NOTES: ---
//       AUTHOR: Mark T. Johnson, markj@matzsoft.com
//    COPYRIGHT: © 2026 MATZ Software & Consulting. All rights reserved.
//      VERSION: 1.0
//      CREATED: 12/11/26 21:00:02
//

import Foundation
import Library
import MATZMiscSwiftLibrary

struct Room: CustomStringConvertible {
    let name:      Character
    let recursive: [[Character]]
    let mundane:   [[Character]]
    let rect:      Rect2D
    let doors:     [Point2D]
    let distances: [[Int]]
    
    var description: String {
        [
            "Room \(name)",
            "Distances: \(distances)",
            "Recursive",
            recursive.map { $0.map{ String( $0 ) }.joined() }.joined( separator: "\n" ),
            "Mundane",
            mundane.map { $0.map{ String( $0 ) }.joined() }.joined( separator: "\n" ),
        ].joined( separator: "\n" )
    }
    
    subscript( _ point: Point2D ) -> Character {
        guard rect.min.x <= point.x && point.x <= rect.max.x else { return "#" }
        guard rect.min.y <= point.y && point.y <= rect.max.y else { return "#" }
        return mundane[point.y][point.x]
    }
    
    init(
        name: Character, recursive: [[Character]], mundane: [[Character]],
        rect: Rect2D, doors: [Point2D], distances: [[Int]]
    ) {
        self.name = name
        self.recursive = recursive
        self.mundane = mundane
        self.rect = rect
        self.doors = doors
        self.distances = distances
    }
    
    init( paragrahs: [[String]] ) {
        let words = paragrahs[0][0].split { " \"".contains( $0 ) }
        name = Character( String( words[1] ) )
        
        recursive = paragrahs[1].map { Array( $0 ) }
        mundane = paragrahs[2].map { Array( $0 ) }
        
        rect = Rect2D( min: Point2D.origin, width: mundane.count, height: mundane.count )!
        doors = [
            Point2D( x: rect.mid.x, y: rect.min.y ),     // top
            Point2D( x: rect.min.x, y: rect.mid.y ),     // left
            Point2D( x: rect.max.x, y: rect.mid.y ),     // right
            Point2D( x: rect.mid.x, y: rect.max.y ),     // bottom
        ]
        distances = Array( repeating: Array( repeating: 0, count: doors.count ), count: doors.count )
    }
    
    func calculateDistances() -> Room {
        let initial = Array( repeating: Array( repeating: 0, count: doors.count ), count: doors.count )
        let distances = ( 0 ..< doors.count - 1 ).reduce( into: initial ) { distances, index1 in
            for index2 in ( index1 + 1 ) ..< doors.count {
                let distance = distance( from: doors[index1], to: doors[index2] )
                distances[index1][index2] = distance
                distances[index2][index1] = distance
            }
        }
        return Room( name: name, recursive: recursive, mundane: mundane, rect: rect, doors: doors, distances: distances )
    }
    
    func distance( from: Point2D, to: Point2D ) -> Int {
        struct Entry {
            let point: Point2D
            let distance: Int
        }
        var seen = Set( [ from ] )
        var queue = [ Entry( point: from, distance: 0 ) ]
        
        while !queue.isEmpty {
            let current = queue.removeFirst()
            let reachable = Direction4.allCases
                .reduce( into: [Point2D]() ) { reachable, direction in
                    let next = current.point.move( direction: direction )
                    if self[next] == "." {
                        if seen.insert( next ).inserted {
                            reachable.append( next )
                        }
                    }
                }
                .map { Entry( point: $0, distance: current.distance + 1 ) }
            if let target = reachable.first( where: { $0.point == to } ) {
                return target.distance
            }
            queue.append( contentsOf: reachable )
        }
        return 0
    }
}


struct Workshop: CustomStringConvertible {
    let list: [Room]
    let dict: [ Character : Room ]
    
    var description: String {
        list.map { $0.description }.joined( separator: "\n" )
    }
    
    init( paragraphs: [[String]] ) {
        let chunks = paragraphs.chunks( of: 4 )
        list = chunks.map { Room( paragrahs: $0 ).calculateDistances() }
        let pairs = list.map { ( $0.name, $0 ) }
        dict = Dictionary( pairs, uniquingKeysWith: { _, new in new } )
    }
    
    func expand( name: Character ) -> [[Character]] {
        var current = dict[name]!
        for _ in 1 ... 9 {
            current = dict[ current.recursive[0][0] ]!
        }
        var expanded = [[Character]]()
        for outerRow in current.recursive {
            let outerRooms = outerRow.map{ dict[$0]! }
            var expandedRow = [[Character]]()
            for index in 0 ..< current.mundane.count {
                expandedRow.append( outerRooms.flatMap { $0.mundane[index] } )
            }
            expanded.append( contentsOf: expandedRow )
        }
        return expanded
    }
}

func part1( input: AOCinput ) -> String {
    let workshop = Workshop( paragraphs: input.paragraphs )
    // print( workshop.description )
    let expanded = workshop.expand( name: "T" )
    let string = expanded.map { String( $0 ) }.joined( separator: "\n" ) + "\n"
    try! string.write( toFile: "output/result.txt", atomically: true, encoding: .utf8 )
    return "\(workshop.list.count)"
}


func part2( input: AOCinput ) -> String {
    return "None"
}


try print( projectInfo() )
try runTests( part1: part1 )
try runTests( part2: part2 )
try solve( part1: part1 )
try solve( part2: part2 )
