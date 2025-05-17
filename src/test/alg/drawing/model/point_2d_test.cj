package cjgrapht.test.alg.drawing.model

import cjgrapht.alg.drawing.model.*
import cjgrapht.util.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class Point2DTest {
    @TestCase
    public func testDefaultConstructor(): Unit {
        let point: Point2D = Point2D(0.0, 0.0)
        @Expect(0.0, point.getX())
        @Expect(0.0, point.getY())
        @Expect(2, point.getNumDimensions())
    }
    @TestCase
    public func testConstructorAndGetters(): Unit {
        let point: Point2D = Point2D(3.0, 2.0)
        @Expect(3.0, point.getX())
        @Expect(2.0, point.getY())
        @Expect(2, point.getNumDimensions())
    }
}