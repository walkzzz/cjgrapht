package cjgrapht.test.alg.drawing.model

import cjgrapht.alg.drawing.model.*
import cjgrapht.alg.drawing.*

import std.math.*
import std.unittest.*
import std.unittest.testmacro.*

// 测试 Points 类
@Test
public class PointsTest {

    @TestCase
    public func testLength() {
        let p = Point2D.of(5.0, 5.0)

        @Expect(Points.length(p), sqrt(50.0))
    }

    @TestCase
    public func testAdd() {
        let p1 = Point2D.of(5.0, 5.0)
        let p2 = Point2D.of(3.0, 4.0)
        let p3 = Points.add(p1, p2)

        @Expect(8.0, p3.getX())
        @Expect(9.0, p3.getY())
    }
    
    @TestCase
    public func testSub() {
        let p1 = Point2D.of(5.0, 5.0)
        let p2 = Point2D.of(3.0, 4.0)
        let p3 = Points.subtract(p1, p2)

        @Expect(2.0, p3.getX())
        @Expect(1.0, p3.getY())
    }

    @TestCase
    public func testMinus() {
        let p1 = Point2D.of(5.0, 3.0)
        let p2 = Points.negate(p1)

        @Expect(-5.0, p2.getX())
        @Expect(-3.0, p2.getY())
    }

    @TestCase
    public func testScalarMultiply() {
        let p1 = Point2D.of(5.0, 3.0)
        let p2 = Points.scalarMultiply(p1, 2.0)

        @Expect(10.0, p2.getX())
        @Expect(6.0, p2.getY())

    }
}