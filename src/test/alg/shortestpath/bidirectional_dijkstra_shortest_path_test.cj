package cjgrapht.test.alg.shortestpath

import cjgrapht.alg.shortestpath.*
import cjgrapht.alg.interfaces.*
import cjgrapht.generate.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*
import std.random.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class BidirectionalDijkstraShortestPathTest {

    @TestCase
    public func testGraphDirected() {
        let g = DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>>({ => DefaultWeightedEdge<String>() })
        g.addVertex("1")
        g.addVertex("2")
        g.addVertex("3")
        g.addVertex("4")
        g.addVertex("5")
        g.setEdgeWeight(g.addEdge("1", "2").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("3", "1").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("2", "4").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("3", "5").getOrThrow(), 5.0)
        g.setEdgeWeight(g.addEdge("5", "4").getOrThrow(), 5.0)
        let p: GraphPath<String, DefaultWeightedEdge<String>> = BidirectionalDijkstraShortestPath(g, Float64.Inf).getPath("3", "4").getOrThrow()

        @Expect("3", p.getStartVertex())
        @Expect("4", p.getEndVertex())
        @Expect(3, p.getLength())
        @Expect(9.0, p.getWeight())
        @Expect("3", p.getVertexList().get(0))
        @Expect("1", p.getVertexList().get(1))
        @Expect("2", p.getVertexList().get(2))
        @Expect("4", p.getVertexList().get(3))
        @Expect(g.getEdge("3", "1"), p.getEdgeList().get(0))
        @Expect(g.getEdge("1", "2"), p.getEdgeList().get(1))
        @Expect(g.getEdge("2", "4"), p.getEdgeList().get(2))
    }

    @TestCase
    public func testGraphDirectedRadius() {
        let g = DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>>({ => DefaultWeightedEdge<String>() })
        g.addVertex("1")
        g.addVertex("2")
        g.addVertex("3")
        g.addVertex("4")
        g.addVertex("5")
        g.setEdgeWeight(g.addEdge("1", "2").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("3", "1").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("2", "4").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("3", "5").getOrThrow(), 5.0)
        g.setEdgeWeight(g.addEdge("5", "4").getOrThrow(), 5.0)
        let p: GraphPath<String, DefaultWeightedEdge<String>> = BidirectionalDijkstraShortestPath(g, 9.5).getPath("3", "4").getOrThrow()

        @Expect("3", p.getStartVertex())
        @Expect("4", p.getEndVertex())
        @Expect(3, p.getLength())
        @Expect(9.0, p.getWeight())
        @Expect("3", p.getVertexList().get(0))
        @Expect("1", p.getVertexList().get(1))
        @Expect("2", p.getVertexList().get(2))
        @Expect("4", p.getVertexList().get(3))
        @Expect(g.getEdge("3", "1"), p.getEdgeList().get(0))
        @Expect(g.getEdge("1", "2"), p.getEdgeList().get(1))
        @Expect(g.getEdge("2", "4"), p.getEdgeList().get(2))
    }

    @TestCase
    public func testGraphUndirected() {
        let g = WeightedPseudograph<String, DefaultWeightedEdge<String>>({ => DefaultWeightedEdge<String>() })
        g.addVertex("1")
        g.addVertex("2")
        g.addVertex("3")
        g.addVertex("4")
        g.addVertex("5")
        g.setEdgeWeight(g.addEdge("1", "2").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("3", "1").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("2", "4").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("3", "5").getOrThrow(), 5.0)
        g.setEdgeWeight(g.addEdge("5", "4").getOrThrow(), 5.0)
        let p: GraphPath<String, DefaultWeightedEdge<String>> = BidirectionalDijkstraShortestPath(g, Float64.Inf).getPath("3", "4").getOrThrow()

        @Expect("3", p.getStartVertex())
        @Expect("4", p.getEndVertex())
        @Expect(3, p.getLength())
        @Expect(9.0, p.getWeight())
        @Expect("3", p.getVertexList().get(0))
        @Expect("1", p.getVertexList().get(1))
        @Expect("2", p.getVertexList().get(2))
        @Expect("4", p.getVertexList().get(3))
        @Expect(g.getEdge("3", "1"), p.getEdgeList().get(0))
        @Expect(g.getEdge("1", "2"), p.getEdgeList().get(1))
        @Expect(g.getEdge("2", "4"), p.getEdgeList().get(2))
    }

    @TestCase
    public func testSourceTargetEqualUndirected() {
        let g = WeightedPseudograph<String, DefaultWeightedEdge<String>>({ => DefaultWeightedEdge<String>() })
        g.addVertex("1")
        g.addVertex("2")
        g.addVertex("3")
        g.addVertex("4")
        g.addVertex("5")
        g.setEdgeWeight(g.addEdge("1", "2").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("3", "1").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("2", "4").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("3", "5").getOrThrow(), 5.0)
        g.setEdgeWeight(g.addEdge("5", "4").getOrThrow(), 5.0)
        let p: GraphPath<String, DefaultWeightedEdge<String>> = BidirectionalDijkstraShortestPath(g, Float64.Inf).getPath("3", "3").getOrThrow()

        @Expect("3", p.getStartVertex())
        @Expect("3", p.getEndVertex())
        @Expect(0, p.getLength())
        @Expect(0.0, p.getWeight())
        @Expect("3", p.getVertexList().get(0))
        @Expect(p.getEdgeList().isEmpty())
    }

    @TestCase
    public func testGraphDirectedNoPath() {
        let g = DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>>({ => DefaultWeightedEdge<String>() })
        g.addVertex("1")
        g.addVertex("2")
        g.addVertex("3")
        g.addVertex("4")
        g.addVertex("5")
        g.setEdgeWeight(g.addEdge("1", "2").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("3", "1").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("4", "2").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("3", "5").getOrThrow(), 5.0)
        g.setEdgeWeight(g.addEdge("4", "5").getOrThrow(), 5.0)

        @Expect(BidirectionalDijkstraShortestPath(g, Float64.Inf).getPath("3", "4").isNone())
    }

    @TestCase
    public func testSingleEdgePath() {
        let g = DirectedPseudograph<String, DefaultEdge<String>>({ => DefaultEdge<String>() })
        g.addVertex("1")
        g.addVertex("2")
        g.addVertex("3")

        g.addEdge("1", "2")
        g.addEdge("1", "3")
        g.addEdge("3", "1")

        let p: GraphPath<String, DefaultEdge<String>> = BidirectionalDijkstraShortestPath(g, Float64.Inf).getPath("1", "2").getOrThrow()

        @Expect(p.getLength(), 1)
        @Expect("1", p.getStartVertex())
        @Expect("2", p.getEndVertex())
        @Expect("1", p.getVertexList().get(0))
        @Expect("2", p.getVertexList().get(1))
        @Expect(g.getEdge("1", "2"), p.getEdgeList().get(0))
    }

    @TestCase
    public func testSimple1() {
        let g = DirectedPseudograph<String, DefaultEdge<String>>({ => DefaultEdge<String>() })
        g.addVertex("1")
        g.addVertex("3")
        g.addVertex("4")

        g.addEdge("4", "3")
        g.addEdge("3", "1")
        g.addEdge("4", "1")

        let p: GraphPath<String, DefaultEdge<String>> = BidirectionalDijkstraShortestPath(g, Float64.Inf).getPath("4", "1").getOrThrow()

        @Expect(1, p.getLength())
        @Expect(1.0, p.getWeight())
        @Expect("4", p.getStartVertex())
        @Expect("1", p.getEndVertex())
        @Expect("4", p.getVertexList().get(0))
        @Expect("1", p.getVertexList().get(1))
        @Expect(g.getEdge("4", "1"), p.getEdgeList().get(0))
    }

    @TestCase
    public func testGraphAllPairsDirected() {
        let g = DirectedWeightedPseudograph<Int64, DefaultWeightedEdge<String>>({ => DefaultWeightedEdge<String>() })

        for (i in 0..9) {
            g.addVertex(i)
        }
        for (i in 0..9) {
            for (j in 0..9) {
                if (i != j) {
                    g.setEdgeWeight(g.addEdge(i, j).getOrThrow(), 1.0)
                }
            }
        }
        g.addVertex(10)
        g.setEdgeWeight(g.addEdge(0, 10).getOrThrow(), 100.0)
        for (i in 11..20) {
            g.addVertex(i)
        }
        for (i in 11..20) {
            for (j in 11..20) {
                if (i != j) {
                    g.setEdgeWeight(g.addEdge(i, j).getOrThrow(), 1.0)
                }
            }
        }
        g.setEdgeWeight(g.addEdge(10, 11).getOrThrow(), 100.0)

        for (i in 0..9) {
            for (j in 11..20) {
                let p: GraphPath<Int64, DefaultWeightedEdge<String>> = BidirectionalDijkstraShortestPath(g, Float64.Inf).getPath(i, j).getOrThrow()

                if (i == 0 && j == 11) {
                    @Expect(200.0, p.getWeight())
                } else if (i == 0) {
                    @Expect(201.0, p.getWeight())
                } else if (j == 11) {
                    @Expect(201.0, p.getWeight())
                } else {
                    @Expect(202.0, p.getWeight())
                }
            }
        }
    }

    @TestCase
    public func testRandomGraphsDirected() {
        let gen = GnmRandomGraphGenerator<String, DefaultEdge<String>>(20, 100, 1)
        let g: DirectedPseudograph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
                SupplierUtil<String>.createStringSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        for (v in g.vertexSet()) {
            for (u in g.vertexSet()) {
                let p1: ?GraphPath<String, DefaultEdge<String>> = DijkstraShortestPath(g, Float64.Inf).getPath(v, u)
                let p2: ?GraphPath<String, DefaultEdge<String>> = BidirectionalDijkstraShortestPath(g, Float64.Inf).getPath(v, u)

                if (p1.isNone()) {
                    @Expect(p2.isNone())
                } else if (p2.isNone()) {
                    @Expect(p1.isNone())
                } else {
                    let p3 = p1.getOrThrow()
                    let p4 = p2.getOrThrow()
                    @Expect(p3.getLength(), p4.getLength())
                    @Expect(abs(p3.getWeight() - p4.getWeight()) <= 0.0001)
                    @Expect(abs(p4.getWeight() - computePathWeight(g, p4)) <= 0.0001)
                    @Expect(p3.getStartVertex(), p4.getStartVertex())
                    @Expect(p3.getEndVertex(), p4.getEndVertex())
                }
            }
        }
    }

    @TestCase
    public func testRandomGraphsWeightedUndirected() {
        let gen = GnmRandomGraphGenerator<String, DefaultWeightedEdge<String>>(20, 100, 1)
        let g = DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>>(
                SupplierUtil<String>.createStringSupplier(),
                SupplierUtil<String>.DEFAULT_WEIGHTED_EDGE_SUPPLIER.getOrThrow()
            )
        gen.generateGraph(g)

        let weightedGenerator: Random = Random(7)
        for(e in g.edgeSet()) {
            g.setEdgeWeight(e, weightedGenerator.nextFloat64())
        }

        for (v in g.vertexSet()) {
            for (u in g.vertexSet()) {
                let p1: ?GraphPath<String, DefaultWeightedEdge<String>> = DijkstraShortestPath(g, Float64.Inf).getPath(v, u)
                let p2: ?GraphPath<String, DefaultWeightedEdge<String>> = BidirectionalDijkstraShortestPath(g, Float64.Inf).getPath(v, u)

                if (p1.isNone()) {
                    @Expect(p2.isNone())
                } else if (p2.isNone()) {
                    @Expect(p1.isNone())
                } else {
                    let p3 = p1.getOrThrow()
                    let p4 = p2.getOrThrow()
                    @Expect(p3.getLength(), p4.getLength())
                    @Expect(abs(p3.getWeight() - p4.getWeight()) <= 0.0001)
                    @Expect(abs(p4.getWeight() - computePathWeight(g, p4)) <= 0.0001)
                    @Expect(p3.getStartVertex(), p4.getStartVertex())
                    @Expect(p3.getEndVertex(), p4.getEndVertex())
                }
            }
        }
    }

    @TestCase
    public func testRandomGraphsDirectedWithRadius() {
        let gen = GnmRandomGraphGenerator<String, DefaultEdge<String>>(20, 100, 1)
        let g = DirectedPseudograph<String, DefaultEdge<String>>(
                SupplierUtil<String>.createStringSupplier(),
                SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER,
                false
            )
        gen.generateGraph(g)

        let radius: Float64 = 100.0

        for (v in g.vertexSet()) {
            for (u in g.vertexSet()) {
                let p1: ?GraphPath<String, DefaultEdge<String>> = DijkstraShortestPath(g, radius).getPath(v, u)
                let p2: ?GraphPath<String, DefaultEdge<String>> = BidirectionalDijkstraShortestPath(g, radius).getPath(v, u)

                if (p1.isNone() || p2.isNone()) {
                    println("p1 & p2 isNone")
                    @Expect(p1.isNone())
                    @Expect(p2.isNone())
                } else {
                    let p3 = p1.getOrThrow()
                    let p4 = p2.getOrThrow()
                    @Expect(p3.getLength(), p4.getLength())
                    @Expect(abs(p3.getWeight() - p4.getWeight()) <= 0.0001)
                    @Expect(abs(p4.getWeight() - computePathWeight(g, p4)) <= 0.0001)
                    @Expect(p3.getStartVertex(), p4.getStartVertex())
                    @Expect(p3.getEndVertex(), p4.getEndVertex())
                }
            }
        }
    }

    @TestCase
    public func testWrongParameters() {
        let g = DirectedPseudograph<String, DefaultEdge<String>>({ => DefaultEdge<String>() })
        g.addVertex("1")
        g.addVertex("2")

        g.addEdge("1", "2")

        let _ = @ExpectThrows[IllegalArgumentException]({
            let dijkstra = BidirectionalDijkstraShortestPath<String, DefaultEdge<String>>(g, -2.0)
            dijkstra.getPath("1", "2")
        })
        let _ = @ExpectThrows[IllegalArgumentException]({
            let dijkstra = BidirectionalDijkstraShortestPath<String, DefaultEdge<String>>(g, 2.0)
            dijkstra.getPath("3", "2")
        })
        let _ = @ExpectThrows[IllegalArgumentException]({
            let dijkstra = BidirectionalDijkstraShortestPath<String, DefaultEdge<String>>(g, 2.0)
            dijkstra.getPath("2", "3")
        })
        let _ = @ExpectThrows[NoneValueException]({
            let g2: ?DirectedPseudograph<String, DefaultEdge<String>> = None
            let dijkstra = BidirectionalDijkstraShortestPath<String, DefaultEdge<String>>(g2.getOrThrow(), Float64.Inf)
            dijkstra.getPath("1", "1")
        })
        let _ = @ExpectThrows[IllegalArgumentException]({
            let v: String = "not_in_graph"
            let dijkstra = BidirectionalDijkstraShortestPath<String, DefaultEdge<String>>(g, Float64.Inf)
            dijkstra.getPath(v, "1")
        })
        let _ = @ExpectThrows[IllegalArgumentException]({
            let v: String = "not_in_graph"
            let dijkstra = BidirectionalDijkstraShortestPath<String, DefaultEdge<String>>(g, Float64.Inf)
            dijkstra.getPath("1", v)
        })
    }

    private func computePathWeight<V, E>(g: Graph<V, E>, path: GraphPath<V, E>): Float64 where E <: Equatable<E> & ToString, V <: Equatable<V> & ToString & Hashable {
        if (path.getEdgeList().isEmpty()) {
            if (path.getStartVertex() == path.getEndVertex()) {
                return 0.0
            } else {
                return Float64.Inf
            }
        }

        var total: Float64 = 0.0
        for (e in path.getEdgeList()) {
            total += g.getEdgeWeight(e)
        }
        return total
    }
}