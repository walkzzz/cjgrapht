package cjgrapht.test.alg.transform

import cjgrapht.generate.*
import cjgrapht.graph.*
import cjgrapht.alg.transform.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*

@Test
public class LineGraphConverterTest {
    @TestCase
    public func testEmptyGraph() {
        // Line Graph of an empty graph should be empty
        let g = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        Graphs.addAllVertices(g, [0, 1, 2, 3])

        let lgc = LineGraphConverter<Int64, DefaultEdge<Int64>, DefaultEdge<Int64>>(g)
        lgc.convertToLineGraph(SimpleWeightedGraph({=> DefaultEdge<Int64>()}))

        @Expect(GraphTests.isEmpty(g))
    }

    @TestCase
    public func testStarGraph() {
        // Line Graph of a star graph is a complete graph
        let starGraph = SimpleGraph<Int64, DefaultEdge<Int64>>(SupplierUtil<Int64>.createIntegerSupplier(),
            SupplierUtil<Int64>.DEFAULT_EDGE_SUPPLIER, false)
        let generator = StarGraphGenerator<Int64, DefaultEdge<Int64>>(5)
        let resultMap = HashMap<String, Int64>()
        generator.generateGraph(starGraph, resultMap)

        let lgc = LineGraphConverter<Int64, DefaultEdge<Int64>, DefaultEdge<Int64>>(starGraph)
        let target = SimpleGraph<DefaultEdge<Int64>, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        lgc.convertToLineGraph(target)

        @Expect(GraphTests.isComplete(target))
    }

    @TestCase
    public func testUndirectedGraph() {
        let g = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        Graphs.addAllVertices(g, [1, 2, 3, 4, 5])
        let e12 = g.addEdge(1, 2).getOrThrow()
        let e25 = g.addEdge(2, 5).getOrThrow()
        let e54 = g.addEdge(5, 4).getOrThrow()
        let e41 = g.addEdge(4, 1).getOrThrow()
        let e43 = g.addEdge(4, 3).getOrThrow()
        let e13 = g.addEdge(1, 3).getOrThrow()

        let lgc = LineGraphConverter<Int64, DefaultEdge<Int64>, DefaultEdge<Int64>>(g)
        let target = SimpleGraph<DefaultEdge<Int64>, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        lgc.convertToLineGraph(target)

        @Expect(isSetEqual(target.vertexSet(), g.edgeSet()))
        @Expect(9, target.edgeSet().size)

        @Expect(target.containsEdge(e12, e25))
        @Expect(target.containsEdge(e25, e54))
        @Expect(target.containsEdge(e54, e43))
        @Expect(target.containsEdge(e43, e13))
        @Expect(target.containsEdge(e12, e13))
        @Expect(target.containsEdge(e41, e12))
        @Expect(target.containsEdge(e41, e54))
        @Expect(target.containsEdge(e41, e43))
        @Expect(target.containsEdge(e41, e13))
    }

    @TestCase
    public func testDirectedGraph() {
        let g = SimpleDirectedGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        Graphs.addAllVertices(g, [1, 2, 3, 4])
        let e12 = g.addEdge(1, 2).getOrThrow()
        let e14 = g.addEdge(1, 4).getOrThrow()
        let e23 = g.addEdge(2, 3).getOrThrow()
        let e31 = g.addEdge(3, 1).getOrThrow()
        let e32 = g.addEdge(3, 2).getOrThrow()
        let e34 = g.addEdge(3, 4).getOrThrow()
        let e43 = g.addEdge(4, 3).getOrThrow()

        let lgc = LineGraphConverter<Int64, DefaultEdge<Int64>, DefaultEdge<Int64>>(g)
        let target = SimpleDirectedGraph<DefaultEdge<Int64>, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        lgc.convertToLineGraph(target)

        @Expect(isSetEqual(target.vertexSet(), g.edgeSet()))
        @Expect(12, target.edgeSet().size)

        @Expect(target.containsEdge(e12, e23))
        @Expect(target.containsEdge(e23, e32))
        @Expect(target.containsEdge(e23, e34))
        @Expect(target.containsEdge(e23, e31))
        @Expect(target.containsEdge(e32, e23))
        @Expect(target.containsEdge(e31, e12))
        @Expect(target.containsEdge(e31, e14))
        @Expect(target.containsEdge(e34, e43))
        @Expect(target.containsEdge(e43, e34))
        @Expect(target.containsEdge(e43, e32))
        @Expect(target.containsEdge(e43, e31))
        @Expect(target.containsEdge(e14, e43))
    }

    @TestCase
    public func selfLoopTestUndirected() {
        let g = Pseudograph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        Graphs.addAllVertices(g, [1, 2, 3])
        let e12 = g.addEdge(1, 2).getOrThrow()
        let e23 = g.addEdge(2, 3).getOrThrow()
        let e31 = g.addEdge(3, 1).getOrThrow()
        let e22 = g.addEdge(2, 2).getOrThrow()
        let lgc = LineGraphConverter<Int64, DefaultEdge<Int64>, DefaultEdge<Int64>>(g)
        let target = SimpleGraph<DefaultEdge<Int64>, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        lgc.convertToLineGraph(target)

        @Expect(isSetEqual(target.vertexSet(), g.edgeSet()))
        @Expect(5, target.edgeSet().size)

        @Expect(target.containsEdge(e12, e23))
        @Expect(target.containsEdge(e12, e31))
        @Expect(target.containsEdge(e23, e31))
        @Expect(target.containsEdge(e12, e22))
        @Expect(target.containsEdge(e22, e23))
    }

    @TestCase
    public func selfLoopTestDirected() {
        let g = DirectedPseudograph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        Graphs.addAllVertices(g, [1, 2, 3])
        let e12 = g.addEdge(1, 2).getOrThrow()
        let e23 = g.addEdge(2, 3).getOrThrow()
        let e31 = g.addEdge(3, 1).getOrThrow()
        let e22 = g.addEdge(2, 2).getOrThrow()
        let lgc = LineGraphConverter<Int64, DefaultEdge<Int64>, DefaultEdge<Int64>>(g)
        let target = DirectedPseudograph<DefaultEdge<Int64>, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        lgc.convertToLineGraph(target)

        @Expect(isSetEqual(target.vertexSet(), g.edgeSet()))
        @Expect(6, target.edgeSet().size)

        @Expect(target.containsEdge(e12, e23))
        @Expect(target.containsEdge(e23, e31))
        @Expect(target.containsEdge(e31, e12))

        @Expect(target.containsEdge(e22, e22))
        @Expect(target.containsEdge(e12, e22))
        @Expect(target.containsEdge(e22, e23))
    }

    private func isSetEqual<T>(setA: Set<T>, setB: Set<T>): Bool where T <: Equatable<T> {
        if (setA.size != setB.size) {
            return false
        }

        for (element in setA) {
            if (!setB.contains(element)) {
                return false
            }
        }
        return true
    }
}
