package cjgrapht.test.alg.drawing

import cjgrapht.alg.drawing.model.*
import cjgrapht.alg.drawing.*
import cjgrapht.graph.*
import cjgrapht.util.*

import std.collection.*
import std.unittest.*
import std.unittest.mock.mockmacro.*
import std.unittest.testmacro.*

// 测试 CircularLayoutAlgorithm2D
@Test
public class CircularLayoutAlgorithm2DTest {

    @TestCase
    public func testSimple() {

        let graph = GraphTypeBuilder<String, DefaultEdge<Float64>>
            .unDirected<String, DefaultEdge<Float64>>()
            .vertexSupplier(SupplierUtil<String>.createStringSupplier())
            .edgeSupplier(SupplierUtil<Float64>.createDefaultEdgeSupplier())
            .buildGraph()

        let v1 = graph.addVertex().getOrThrow()
        let v2 = graph.addVertex().getOrThrow()
        let v3 = graph.addVertex().getOrThrow()
        let v4 = graph.addVertex().getOrThrow()

        let alg = CircularLayoutAlgorithm2D<String, DefaultEdge<Float64>>(1.0)
        let model = MapLayoutModel2D<String>(Box2D(0.0, 0.0, 2.0, 2.0))

        alg.layout(graph, model)

        @Expect(Points.equals(Point2D.of(2.0, 1.0), 
                            model.get(v1).getOrThrow()), true)
        @Expect(Points.equals(Point2D.of(1.0, 2.0), 
                            model.get(v2).getOrThrow()), true)
        @Expect(Points.equals(Point2D.of(0.0, 1.0), 
                            model.get(v3).getOrThrow()), true)
        @Expect(Points.equals(Point2D.of(1.0, 0.0), 
                            model.get(v4).getOrThrow()), true)
    }

    @TestCase
    public func testWithOrder() {
        let graph = GraphTypeBuilder<String, DefaultEdge<Float64>>
            .unDirected<String, DefaultEdge<Float64>>()
            .vertexSupplier(SupplierUtil<String>.createStringSupplier())
            .edgeSupplier(SupplierUtil<Float64>.createDefaultEdgeSupplier())
            .buildGraph()

        let v1 = '4'
        graph.addVertex(v1)
        let v2 = '3'
        graph.addVertex(v2)
        let v3 = '2'
        graph.addVertex(v3)
        let v4 = '1'
        graph.addVertex(v4)

        let alg = CircularLayoutAlgorithm2D<String, DefaultEdge<Float64>>(1.0,
        {a: String, b: String => a.compare(b)})
        let model = MapLayoutModel2D<String>(Box2D(0.0, 0.0, 2.0, 2.0))

        alg.layout(graph, model)

        @Expect(Points.equals(Point2D.of(2.0, 1.0),
                            model.get(v4).getOrThrow()), true)
        @Expect(Points.equals(Point2D.of(1.0, 2.0), 
                            model.get(v3).getOrThrow()), true)
        @Expect(Points.equals(Point2D.of(0.0, 1.0), 
                            model.get(v2).getOrThrow()), true)
        @Expect(Points.equals(Point2D.of(1.0, 0.0), 
                            model.get(v1).getOrThrow()), true)
    }
}