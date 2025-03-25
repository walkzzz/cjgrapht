package cjgrapht.test.alg.shortestpath

import cjgrapht.alg.shortestpath.*
import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class DijkstraClosestFirstIteratorTest {
    @TestCase
    public func testUndirected() {
        let g = WeightedPseudograph<String, DefaultWeightedEdge<String>>({ => DefaultWeightedEdge<String>() })

        let V1 = "1"
        let V2 = "2"
        let V3 = "3"
        let V4 = "4"
        let V5 = "5"

        g.addVertex(V1)
        g.addVertex(V2)
        g.addVertex(V3)
        g.addVertex(V4)
        g.addVertex(V5)

        let e12 = Graphs.addEdgeWithVertices(g, V1, V2).getOrThrow()
        let e13 = Graphs.addEdgeWithVertices(g, V1, V3).getOrThrow()
        let e15 = Graphs.addEdgeWithVertices(g, V1, V5).getOrThrow()
        let e24 = Graphs.addEdgeWithVertices(g, V2, V4).getOrThrow()
        let e34 = Graphs.addEdgeWithVertices(g, V3, V4).getOrThrow()
        let e45 = Graphs.addEdgeWithVertices(g, V4, V5).getOrThrow()

        g.setEdgeWeight(e12, 2.0)
        g.setEdgeWeight(e13, 3.0)
        g.setEdgeWeight(e15, 100.0)
        g.setEdgeWeight(e24, 5.0)
        g.setEdgeWeight(e34, 20.0)
        g.setEdgeWeight(e45, 5.0)

        let it = DijkstraClosestFirstIterator<String, DefaultWeightedEdge<String>>(g, "3", Float64.Inf)

        @Expect(it.next(), "3")
        @Expect(it.next(), "1")
        @Expect(it.next(), "2")
        @Expect(it.next(), "4")
        @Expect(it.next(), "5")
        @Expect(it.hasNext(), false)

        let it1 = DijkstraClosestFirstIterator<String, DefaultWeightedEdge<String>>(g, "1", Float64.Inf)

        @Expect(it1.next(), "1")
        @Expect(it1.next(), "2")
        @Expect(it1.next(), "3")
        @Expect(it1.next(), "4")
        @Expect(it1.next(), "5")
        @Expect(it1.hasNext(), false)

        let it2 = DijkstraClosestFirstIterator<String, DefaultWeightedEdge<String>>(g, "1", 11.0)
        @Expect(it2.next(), "1")
        @Expect(it2.next(), "2")
        @Expect(it2.next(), "3")
        @Expect(it2.next(), "4")
        @Expect(it2.hasNext(), false)

        let it3 = DijkstraClosestFirstIterator<String, DefaultWeightedEdge<String>>(g, "3", 12.0)
        @Expect(it3.next(), "3")
        @Expect(it3.next(), "1")
        @Expect(it3.next(), "2")
        @Expect(it3.next(), "4")
        @Expect(it3.hasNext(), false)
    }
}