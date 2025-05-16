package cjgrapht.test.alg.drawing.model

import cjgrapht.alg.drawing.model.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class BoxesTest {
    @TestCase
    public func testContainsPoint2D(): Unit {
        let region: Box2D = Box2D(0.0,0.0,10.0,10.0)
        @Expect(true, Boxes.containsPoint(region, Point2D.of(5.0, 5.0)))
        @Expect(true, Boxes.containsPoint(region, Point2D.of(10.0, 5.0)))
        @Expect(true, Boxes.containsPoint(region, Point2D.of(10.0, 10.0)))
        @Expect(true, Boxes.containsPoint(region, Point2D.of(0.0, 0.0)))
        @Expect(true, Boxes.containsPoint(region, Point2D.of(0.0, 10.0)))
        @Expect(true, Boxes.containsPoint(region, Point2D.of(10.0, 0.0)))
        @Expect(false, Boxes.containsPoint(region, Point2D.of(11.0, 0.0)))
        @Expect(false, Boxes.containsPoint(region, Point2D.of(0.0, 11.0)))

    }
    @TestCase
    public func testSplitAlongXAxis(): Unit {
        let region: Box2D = Box2D.of(5.0,5.0,10.0,10.0)
        let split: Array<Box2D> = Boxes.splitAlongXAxis(region)
        @Expect(5.0, split[0].getMinX())
        @Expect(5.0, split[0].getMinY())
        @Expect(5.0, split[0].getWidth())
        @Expect(10.0, split[0].getHeight())
        @Expect(10.0, split[1].getMinX())
        @Expect(5.0, split[1].getMinY())
        @Expect(5.0, split[1].getWidth())
        @Expect(10.0, split[1].getHeight())
    }
    @TestCase
    public func testSplitAlongYAxis(): Unit {
        let region: Box2D = Box2D.of(5.0,5.0,10.0,10.0)
        let split: Array<Box2D> = Boxes.splitAlongYAxis(region)
        @Expect(5.0, split[0].getMinX())
        @Expect(5.0, split[0].getMinY())
        @Expect(10.0, split[0].getWidth())
        @Expect(5.0, split[0].getHeight())
        @Expect(5.0, split[1].getMinX())
        @Expect(10.0, split[1].getMinY())
        @Expect(10.0, split[1].getWidth())
        @Expect(5.0, split[1].getHeight())
    }
}