package cjgrapht.alg.drawing.model

import std.collection.*
import std.random.*

public class Box2D{
    public let coordinates: Array<Float64>
    public let sides: Array<Float64>

    public init(x: Float64, y: Float64, width: Float64, height: Float64) {
        this.coordinates = Array<Float64>([x, y])
        this.sides = Array<Float64>([width, height])
        
    }

    public init(width: Float64, height: Float64) {
        this.coordinates = Array<Float64>([0.0, 0.0])
        this.sides = Array<Float64>([width, height])
    }

    public init(coordinates: Array<Float64>, sides: Array<Float64>) {
        this.coordinates = coordinates
        this.sides = sides
    }

    public func getMinX(): Float64 {
        return coordinates[0]
    }

    public func getMinY(): Float64 {
        return coordinates[1]
    }

    public func getWidth(): Float64 {
        return sides[0]
    }

    public func getHeight(): Float64 {
        return sides[1]
    }

    public func getMaxX(): Float64 {
        return coordinates[0] + sides[0]
    }

    public func getMaxY(): Float64 {
        return coordinates[1] + sides[1]
    }

    public func hashCode(): Int64 {
        var result: Int64 = 1
        for (i in 0..=coordinates.size - 1) {
            result = 31 * result + coordinates[i].hashCode()
        }
        for (i in 0..=sides.size - 1) {
            result = 31 * result + sides[i].hashCode()
        }
        return result
    }

    public func equals(obj: Object): Bool {
        if (obj is Box2D) {
            let other: Box2D = (obj as Box2D).getOrThrow() 
            return coordinates == other.coordinates && sides == other.sides
        }
        return false
    }

    public func toString(): String {
        return "Box2D(coordinates: $coordinates, sides: $sides)"
    }

    public static func of(x: Float64, y: Float64, width: Float64, height: Float64): Box2D {
        return Box2D(x, y, width, height)
    }
}