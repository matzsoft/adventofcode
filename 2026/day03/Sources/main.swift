//
//         FILE: day03.swift
//  DESCRIPTION: Advent of Code 2026 Day 3: Foggy Forest
//        NOTES: ---
//       AUTHOR: Mark T. Johnson, markj@matzsoft.com
//    COPYRIGHT: © 2026 MATZ Software & Consulting. All rights reserved.
//      VERSION: 1.0
//      CREATED: 12/02/26 21:00:02
//

import Foundation
import Library
import MATZMiscSwiftLibrary


func parse( input: AOCinput ) -> Set<Point2D> {
    input.lines.indices.reduce( into: Set<Point2D>() ) { set, y in
        let row = Array( input.lines[y] )
        for x in row.indices {
            if row[x] == "#" { set.insert( Point2D( x: x, y: y ) ) }
        }
    }
}


func part1( input: AOCinput ) -> String {
    let trees = parse( input: input )
    let count = trees.reduce( 0 ) { count, tree in
        var count = count
        let row = trees.filter { $0.y == tree.y && $0.x > tree.x }
        for other in row {
            let distance = other.x - tree.x
            if trees.contains( where: { $0.x == tree.x && $0.y == tree.y + distance } ) {
                if trees.contains( where: { $0.x == other.x && $0.y == other.y + distance } ) {
                    count += 1
                }
            }
        }
        return count
    }
    return "\(count)"
}


func part2( input: AOCinput ) -> String {
    let trees = parse( input: input )
    let count = trees.reduce( 0 ) { count, tree in
        var count = count
        for other in trees where other != tree {
            let vector = other - tree
            if vector.x > 0 && vector.y >= 0 {
                if trees.contains( where: { $0.x == tree.x - vector.y && $0.y == tree.y + vector.x } ) {
                    if trees.contains( where: { $0.x == other.x - vector.y && $0.y == other.y + vector.x } ) {
                        count += 1
                    }
                }
            }
        }
        return count
    }
    return "\(count)"
}


try print( projectInfo() )
try runTests( part1: part1 )
try runTests( part2: part2 )
try solve( part1: part1 )
try solve( part2: part2 )
