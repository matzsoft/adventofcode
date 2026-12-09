//
//         FILE: day09.swift
//  DESCRIPTION: Advent of Code 2026 Day 9: Peaceful Parlor
//        NOTES: ---
//       AUTHOR: Mark T. Johnson, markj@matzsoft.com
//    COPYRIGHT: © 2026 MATZ Software & Consulting. All rights reserved.
//      VERSION: 1.0
//      CREATED: 12/08/26 21:00:02
//

import Foundation
import Library
import MATZMiscSwiftLibrary

extension Point2D {
    init( _ x: Int, _ y: Int ) {
        self = Point2D( x: x, y: y )
    }
}

enum TraceType: String, CaseIterable {
    case damaged = ".", blocked = "#", vertical = "|", horizontal = "-", F, seven = "7", L, J
}

struct Trace {
    let type: TraceType
    let baseTime: Int
    let connections: [ DirectionUDLR ]
    let blocked: [ DirectionUDLR ]
    let placeable: Bool
    let connector: Bool
    
    init(
        type: TraceType, baseTime: Int, connections: [DirectionUDLR], blocked: [DirectionUDLR]? = nil,
        placeable: Bool = true, connector: Bool = false
    ) {
        self.type = type
        self.baseTime = baseTime
        self.connections = connections
        if let blocked {
            self.blocked = blocked
        } else {
            self.blocked = DirectionUDLR.allCases.filter { !connections.contains( $0 ) }
        }
        self.placeable = placeable
        self.connector = connector
    }
}


struct Board: CustomStringConvertible {
    let traces = [
        TraceType.damaged:    Trace( type: .damaged, baseTime: 0, connections: [], blocked: [], placeable: false ),
        TraceType.blocked:    Trace( type: .blocked, baseTime: 0, connections: [], placeable: false ),
        TraceType.vertical:   Trace( type: .vertical, baseTime: 2, connections: [ .up, .down ], connector: true ),
        TraceType.horizontal: Trace( type: .horizontal, baseTime: 3, connections: [ .left, .right ], connector: true ),
        TraceType.F:          Trace( type: .F, baseTime: 5, connections: [ .right, .down ] ),
        TraceType.seven:      Trace( type: .seven, baseTime: 7, connections: [ .left, .down ] ),
        TraceType.L:          Trace( type: .L, baseTime: 11, connections: [ .up, .right ] ),
        TraceType.J:          Trace( type: .J, baseTime: 13, connections: [ .up, .left ] ),
    ]
    var map: [[TraceType]]
    
    subscript( point: Point2D ) -> TraceType {
        get {
            if isOutside( point: point ) { return .blocked }
            return map[point.y][point.x]
        }
        set( newValue ) {
            if isOutside( point: point ) { fatalError( "Can't outside the board" ) }
            map[point.y][point.x] = newValue
        }
    }
    
    var description: String {
        map.map { $0.map { $0.rawValue }.joined() }.joined(separator: "\n" )
    }
    
    init( lines: [String] ) {
        map = lines.map { $0.map { TraceType( rawValue: String( $0 ) )! } }
    }
    
    func isOutside( point: Point2D ) -> Bool {
        guard 0 <= point.y && point.y < map.count else { return true }
        guard 0 <= point.x && point.x < map[point.y].count else { return true }
        return false
    }
    
    func isBlocked( _ point: Point2D, _ type: TraceType ) -> Bool {
        let directions = traces[type]!.blocked
        return directions.allSatisfy {
            let target = point.move( direction: $0 )
            let pointBlocked = traces[type]!.blocked.contains( $0 )
            let targetBlocked = traces[self[target]]!.blocked.contains( $0.turn( .back ) )
            return pointBlocked && targetBlocked
//            return traces[self[point]]!.blocked.contains( $0 ) && traces[self[target]]!.blocked.contains( $0 )
        }
    }
    
    func isAvailable( _ point: Point2D, _ type: TraceType ) -> Bool {
        let directions = traces[type]!.connections
        return directions.allSatisfy {
            let target = point.move( direction: $0 )
            if !traces[type]!.connector && self[target] == .damaged { return true }
            let pointConnections = traces[type]!.connections.contains( $0 )
            let targetConnections = traces[self[target]]!.connections.contains( $0.turn( .back ) )
            return pointConnections && targetConnections
//            return traces[self[point]]!.connections.contains( $0 ) && traces[self[target]]!.connections.contains( $0 )
        }
    }
    
    func isPlaceable( _ point: Point2D, type: TraceType ) -> Bool {
        let blocked = isBlocked( point, type )
        let available = isAvailable( point, type )
        return traces[type]!.connector && available || blocked && available
//        isBlocked( point, traces[type]!.blocked ) && isAvailable( point, traces[type]!.connections )
    }
    
    func connects( x: Int, y: Int, directions: DirectionUDLR... ) -> Bool {
        for direction in directions {
            let target = Point2D( x: x, y: y ) + direction.vector
            guard 0 <= target.y && target.y < map.count else { return false }
            guard 0 <= target.x && target.x < map[target.y].count else { return false }
            if !traces[map[target.y][target.x]]!.connections.contains( direction.turn( .back ) ) { return false }
        }
        return true
    }
    
//    func typeOf( x: Int, y: Int, direction: DirectionUDLR ) -> TraceType {
//        let target = Point2D( x: x, y: y ) + direction.vector
//        guard 0 <= target.y && target.y < map.count else { return .blocked }
//        guard 0 <= target.x && target.x < map[target.y].count else { return .blocked }
//        return map[target.y][target.x]
//    }
    
    mutating func deduce() -> Void {
        while true {
            var changed = false
            for y in map.indices {
                for x in map[y].indices {
                    let point = Point2D(x,y)
                    if self[point] == .damaged {
                        let placeables = TraceType.allCases.filter { traces[$0]!.placeable && isPlaceable( point, type: $0 ) }
                        if placeables.count == 1 {
                            self[point] = placeables[0]
                            changed = true
                            break
                        }
//                        for type in TraceType.allCases where  traces[type]!.placeable {
//                            if isPlaceable( point, type: type ) {
//                                self[point] = type
//                                changed = true
//                                break
//                            }
//                        }
                    }
                }
            }
            if !changed { break }
        }
    }
}


func parse( input: AOCinput ) -> Any? {
    return nil
}


func part1( input: AOCinput ) -> String {
    var board = Board( lines: input.lines )
    board.deduce()
    print( "\(board)" )
    return ""
}


func part2( input: AOCinput ) -> String {
    let something = parse( input: input )
    return ""
}


try print( projectInfo() )
try runTests( part1: part1 )
try runTests( part2: part2 )
try solve( part1: part1 )
try solve( part2: part2 )
