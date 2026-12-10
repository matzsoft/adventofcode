//
//         FILE: day10.swift
//  DESCRIPTION: Advent of Code 2026 Day 10: Icy Expanse
//        NOTES: ---
//       AUTHOR: Mark T. Johnson, markj@matzsoft.com
//    COPYRIGHT: © 2026 MATZ Software & Consulting. All rights reserved.
//      VERSION: 1.0
//      CREATED: 12/09/26 21:00:02
//

import Foundation
import Library
import MATZMiscSwiftLibrary

extension Point2D: @retroactive CustomStringConvertible {
    public var description: String { "(\(self.x),\(self.y))" }
}

enum TileType: String { case path = ".", crystal = "#", robot = "@", shelter = "S" }

struct Region: CustomStringConvertible {
    var map: [[TileType]]
    let robots: [Point2D]
    let shelters: [Point2D]
    
    var description: String {
        let lines = map.map { $0.map{ $0.rawValue }.joined() } +
            [ "robots at: \(robots)", "shelters at: \(shelters)" ]
        return lines.joined( separator: "\n" )
        
    }
    
    subscript( _ point: Point2D ) -> TileType {
        guard 0 <= point.y && point.y < map.count else { return .crystal }
        guard 0 <= point.x && point.x < map[point.y].count else { return .crystal }
        return map[point.y][point.x]
    }
    
    init( lines: [String] ) {
        let map = lines.indices.reduce( into: [[TileType]]() ) { map, y in
            let characters = Array( lines[y] )
            let row = characters.indices.reduce( into: [TileType]() ) { row, x in
                row.append( TileType( rawValue: String( characters[x] ) )! )
            }
            map.append( row )
        }
        let robots = map.indices.reduce(into: [Point2D]() ) { robots, y in
            map[y].indices.forEach { x in
                let point = Point2D( x: x, y: y )
                if map[y][x] == .robot { robots.append( point ) }
            }
        }
        let shelters = map.indices.reduce(into: [Point2D]() ) { shelters, y in
            map[y].indices.forEach { x in
                let point = Point2D( x: x, y: y )
                if map[y][x] == .shelter { shelters.append( point ) }
            }
        }
        
        self.map = map
        self.robots = robots
        self.shelters = shelters
    }
    
    func accesible( from: Point2D ) -> [Point2D] {
        DirectionUDLR.allCases.compactMap {
            let target = from.move( direction: $0 )
            if self[target] == .path || self[target] == .shelter { return target }
            return nil
        }
    }
    
    func path( to: Point2D, from: Point2D ) -> Int {
        struct Entry {
            let position: Point2D
            let distance: Int
        }
        var queue = [ Entry( position: from, distance: 0 ) ]
        var seen = Set( [ from ] )
        while !queue.isEmpty {
            let current = queue.removeFirst()
            for next in accesible( from: current.position ) {
                if seen.insert( next ).inserted {
                    if self[next] == .shelter { return current.distance + 1 }
                    queue.append( Entry(position: next, distance: current.distance + 1 ) )
                }
            }
        }
        return 0
    }
    
    func dock() -> Int {
        let distances = robots.indices.map { path( to: shelters[$0], from: robots[$0] ) }
        return distances.reduce( 0, + )
    }
    
    func broadcast() -> Int {
        struct Entry {
            let robots: [Point2D]
            let distance: Int
        }
        var queue = [ Entry( robots: robots, distance: 0 ) ]
        var seen = Set( [robots] )
        while !queue.isEmpty {
            let current = queue.removeFirst()
            for direction in DirectionUDLR.allCases {
                let next = current.robots.map {
                    let trial = $0.move( direction: direction )
                    if self[trial] != .crystal { return trial }
                    return $0
                }
                if seen.insert( next ).inserted {
                    if next.allSatisfy( { self[$0] == .shelter } ) { return current.distance + 1 }
                    queue.append( Entry( robots: next, distance: current.distance + 1 ) )
                }
            }
        }
        return 0
    }
}


func part1( input: AOCinput ) -> String {
    let regions = input.paragraphs.map { Region( lines: $0 ) }
    let result = regions.map { $0.dock() }.reduce( 1, * )
//    for region in regions {
//        print( "\(region)" )
//        print()
//    }
    return "\(result)"
}


func part2( input: AOCinput ) -> String {
    let regions = input.paragraphs.map { Region( lines: $0 ) }
    let result = regions.map { $0.broadcast() }.reduce( 1, * )
    return "\(result)"
}


try print( projectInfo() )
try runTests( part1: part1 )
try runTests( part2: part2 )
try solve( part1: part1 )
try solve( part2: part1 )
