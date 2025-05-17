package cjgrapht.alg.drawing.model

import std.collection.*
import std.core.*
import std.random.*

public abstract class Boxes {
    public static func containsPoint(box: Box2D, point: Point2D): Bool {
        return (point.getX() >= box.getMinX()) && (point.getX() <= box.getMaxX()) &&
               (point.getY() >= box.getMinY()) && (point.getY() <= box.getMaxY())
    }

    public static func splitAlongXAxis(box: Box2D): Array<Box2D> {
        let x: Float64 = box.getMinX()
        let y: Float64 = box.getMinY()
        let width: Float64 = box.getWidth() / 2.0
        let height: Float64 = box.getHeight()

        return Array<Box2D>([Box2D(x, y, width, height), Box2D(x + width, y, width, height)])

    }
    public static func splitAlongYAxis(box: Box2D): Array<Box2D> {
        let x: Float64 = box.getMinX()
        let y: Float64 = box.getMinY()
        let width: Float64 = box.getWidth()
        let height: Float64 = box.getHeight() / 2.0

        return Array<Box2D>([Box2D(x, y, width, height), Box2D(x, y + height, width, height)])
    }

    public static func containsPointUsingCompare(box: Box2D, point: Point2D): Bool {
        let pX: Float64 = point.getX()
        let pY: Float64 = point.getY()

        let comparisonMinX = pX.compare(box.getMinX())
        let xGreaterThanOrEqualMinX = (comparisonMinX == Ordering.GT) || (comparisonMinX == Ordering.EQ)

        let comparisonMaxX = pX.compare(box.getMaxX())
        let xLessThanOrEqualMaxX = (comparisonMaxX == Ordering.LT) || (comparisonMaxX == Ordering.EQ)
        
        let comparisonMinY = pY.compare(box.getMinY())
        let yGreaterThanOrEqualMinY = (comparisonMinY == Ordering.GT) || (comparisonMinY == Ordering.EQ)

        let comparisonMaxY = pY.compare(box.getMaxY())
        let yLessThanOrEqualMaxY = (comparisonMaxY == Ordering.LT) || (comparisonMaxY == Ordering.EQ)
        
        return xGreaterThanOrEqualMinX && xLessThanOrEqualMaxX && 
               yGreaterThanOrEqualMinY && yLessThanOrEqualMaxY
    }
}