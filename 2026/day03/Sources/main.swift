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

struct Forest {
    let map: [[Bool]]
    let trees: [Point2D]
    
    subscript( _ point: Point2D ) -> Bool {
        guard 0 <= point.y && point.y < map.count else { return false }
        guard 0 <= point.x && point.x < map[point.y].count else { return false }
        return map[point.y][point.x]
    }

    init( lines: [String] ) {
        let map = lines.indices.reduce( into: [[Bool]]() ) { map, y in
            let row = Array( lines[y] ).map { $0 == "#" }
            map.append( row )
        }
        let trees = map.indices.reduce(into: [Point2D]() ) { trees, y in
            for x in map[y].indices {
                if map[y][x] { trees.append( Point2D( x: x, y: y ) ) }
            }
        }
        
        self.map = map
        self.trees = trees
    }
    
    func dump( _ trees: Point2D... ) -> Void {
        var map = self.map.map { $0.map { $0 ? "#" : "." } }
        for index in trees.indices {
            map[trees[index].y][trees[index].x] = "\(index + 1)"
        }
        for line in map { print( line.joined() ) }
    }
}


func part1( input: AOCinput ) -> String {
    let forest = Forest( lines: input.lines )
    let count = ( 0 ..< forest.trees.count - 3 ).reduce( 0 ) { count, index1 in
        var count = count
        let tree1 = forest.trees[index1]
        for index2 in ( index1 + 1 ..< forest.trees.count - 2 ) {
            let tree2 = forest.trees[index2]
            guard tree2.y == tree1.y else { break }
            let distance = tree2.x - tree1.x
            let tree3 = Point2D( x: tree1.x, y: tree1.y + distance )
            let tree4 = Point2D( x: tree2.x, y: tree2.y + distance )

            if forest[tree3] && forest[tree4] {
                count += 1
            }
        }
        return count
    }
    return "\(count)"
}


func part2( input: AOCinput ) -> String {
    let forest = Forest( lines: input.lines )
    let count = ( 0 ..< forest.trees.count - 3 ).reduce( 0 ) { count, index1 in
        var count = count
        let tree1 = forest.trees[index1]
        for index2 in ( index1 + 1 ..< forest.trees.count - 1 ) {
            let tree2 = forest.trees[index2]
            let vector = tree2 - tree1
            if vector.x > 0 {
                let tree3 = Point2D( x: tree1.x - vector.y, y: tree1.y + vector.x )
                let tree4 = Point2D( x: tree2.x - vector.y, y: tree2.y + vector.x )
                if forest[tree3] && forest[tree4] { count += 1 }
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
