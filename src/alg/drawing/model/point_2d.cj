package cjgrapht.alg.drawing.model

import std.collection.*
import std.random.*

public class Point2D {
    public let x: Float64
    public let y: Float64

    public init(x: Float64, y: Float64) {
        this.x = x
        this.y = y
    }

    public func getNumDimensions(): Int64 {
        return 2
    }

    public func getX(): Float64 {
        return x
    }

    public func getY(): Float64 {
        return y
    }

    public func hashCode(): Int64 {
        return (x.hashCode() * 31) + y.hashCode()
    }

    public func equals(obj: Object): Bool {
        if (obj is Point2D) {
            let other: Point2D = (obj as Point2D).getOrThrow()
            return (x == other.x) && (y == other.y)
        }
        return false
    }
    public static func of(x: Float64, y: Float64): Point2D {
        return Point2D(x, y)
    }
    public func toString(): String {
        return "Point2D(x: $x, y: $y)"
    }
}
