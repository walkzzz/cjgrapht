package cjgrapht.test.alg.drawing.model

import cjgrapht.alg.drawing.model.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class Box2DTest {
    @TestCase
    public func testConstuctor1(): Unit {
        let box: Box2D = Box2D(5.0, 10.0)
        @Expect(0.0, box.getMinX())
        @Expect(0.0, box.getMinY())
        @Expect(5.0, box.getWidth())
        @Expect(10.0, box.getHeight())
        @Expect(5.0, box.getMaxX())
        @Expect(10.0, box.getMaxY())
    }

    @TestCase
    public func testConstuctor2(): Unit {
        let box: Box2D = Box2D(5.0,4.0,7.0, 8.0)
        @Expect(5.0, box.getMinX())
        @Expect(4.0, box.getMinY())
        @Expect(7.0, box.getWidth())
        @Expect(8.0, box.getHeight())
        @Expect(12.0, box.getMaxX())
        @Expect(12.0, box.getMaxY())
    }

    @TestCase
    public func testFactoryMethod1(): Unit {
        let box: Box2D = Box2D(5.0, 10.0)
        @Expect(0.0, box.getMinX())
        @Expect(0.0, box.getMinY())
        @Expect(5.0, box.getWidth())
        @Expect(10.0, box.getHeight())
        @Expect(5.0, box.getMaxX())
        @Expect(10.0, box.getMaxY())
    }

    @TestCase
    public func testFactoryMethod2(): Unit {
        let box: Box2D = Box2D(5.0,4.0,7.0, 8.0)
        @Expect(5.0, box.getMinX())
        @Expect(4.0, box.getMinY())
        @Expect(7.0, box.getWidth())
        @Expect(8.0, box.getHeight())
        @Expect(12.0, box.getMaxX())
        @Expect(12.0, box.getMaxY())
    }
}