package cjgrapht.test.alg.matching

import cjgrapht.alg.interfaces.*
import cjgrapht.alg.matching.*
import cjgrapht.graph.*
import std.collection.*
import std.math.numeric.*
import std.random.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class MaximumWeightBipartiteMatchingTest {
    private var graph: SimpleWeightedGraph<String, DefaultWeightedEdge<String>> = SimpleWeightedGraph<String, DefaultWeightedEdge<String>>(
        {=> DefaultWeightedEdge<String>()})
    private var partition1: Set<String> = HashSet<String>()
    private var partition2: Set<String> = HashSet<String>()
    private var matcher: MaximumWeightBipartiteMatching<String, DefaultWeightedEdge<String>> = MaximumWeightBipartiteMatching<String, DefaultWeightedEdge<String>>(
        graph, partition1, partition2)

    @BeforeEach
    public func setUpGraph(): Unit {
        graph = SimpleWeightedGraph<String, DefaultWeightedEdge<String>>({=> DefaultWeightedEdge<String>()})
        graph.addVertex("s1")
        graph.addVertex("s2")
        graph.addVertex("s3")
        graph.addVertex("s4")
        graph.addVertex("t1")
        graph.addVertex("t2")
        graph.addVertex("t3")
        graph.addVertex("t4")

        partition1 = HashSet<String>()
        partition1.put("s1")
        partition1.put("s2")
        partition1.put("s3")
        partition1.put("s4")

        partition2 = HashSet<String>()
        partition2.put("t1")
        partition2.put("t2")
        partition2.put("t3")
        partition2.put("t4")

        for (v in partition1) {
            if (!graph.containsVertex(v)) {
                throw IllegalArgumentException("Vertex " + v + " in partition1 does not exist in the graph")
            }
        }
        for (v in partition2) {
            if (!graph.containsVertex(v)) {
                throw IllegalArgumentException("Vertex " + v + " in partition2 does not exist in the graph")
            }
        }
    }

    @TestCase
    func maximumWeightBipartiteMatching1(): Unit {
        let e1: DefaultWeightedEdge<String> = graph.addEdge("s1", "t1").getOrThrow()
        graph.setEdgeWeight(e1, 1.0)
        matcher = MaximumWeightBipartiteMatching<String, DefaultWeightedEdge<String>>(graph, partition1, partition2)
        let matchings: Matching<String, DefaultWeightedEdge<String>> = matcher.getMatching()
        @Assert(matchings.getEdges().size, 1)
        @Assert(matchings.getEdges().contains(e1), true)
    }

    @TestCase
    func maximumWeightBipartiteMatching2(): Unit {
        let e1: DefaultWeightedEdge<String> = graph.addEdge("s1", "t1").getOrThrow()
        graph.setEdgeWeight(e1, 1.0)
        let e2: DefaultWeightedEdge<String> = graph.addEdge("s2", "t1").getOrThrow()
        graph.setEdgeWeight(e2, 2.0)
        matcher = MaximumWeightBipartiteMatching<String, DefaultWeightedEdge<String>>(graph, partition1, partition2)
        let matchings: Matching<String, DefaultWeightedEdge<String>> = matcher.getMatching()
        @Assert(matchings.getEdges().size, 1)
        @Assert(matchings.getEdges().contains(e2), true)
    }

    @TestCase
    func maximumWeightBipartiteMatching3(): Unit {
        let e1: DefaultWeightedEdge<String> = graph.addEdge("s1", "t1").getOrThrow()
        graph.setEdgeWeight(e1, 1.0)
        let e2: DefaultWeightedEdge<String> = graph.addEdge("s1", "t2").getOrThrow()
        graph.setEdgeWeight(e2, 2.0)
        let e3: DefaultWeightedEdge<String> = graph.addEdge("s2", "t1").getOrThrow()
        graph.setEdgeWeight(e3, 2.0)
        matcher = MaximumWeightBipartiteMatching<String, DefaultWeightedEdge<String>>(graph, partition1, partition2)
        let matchings: Matching<String, DefaultWeightedEdge<String>> = matcher.getMatching()
        @Assert(matchings.getEdges().size, 2)
        @Assert(matchings.getEdges().contains(e2), true)
        @Assert(matchings.getEdges().contains(e3), true)
    }

    @TestCase
    func maximumWeightBipartiteMatching4(): Unit {
        let e1: DefaultWeightedEdge<String> = graph.addEdge("s1", "t1").getOrThrow()
        graph.setEdgeWeight(e1, 1.0)
        let e2: DefaultWeightedEdge<String> = graph.addEdge("s1", "t2").getOrThrow()
        graph.setEdgeWeight(e2, 1.0)
        let e3: DefaultWeightedEdge<String> = graph.addEdge("s2", "t2").getOrThrow()
        graph.setEdgeWeight(e3, 1.0)
        matcher = MaximumWeightBipartiteMatching<String, DefaultWeightedEdge<String>>(graph, partition1, partition2)
        let matchings: Matching<String, DefaultWeightedEdge<String>> = matcher.getMatching()
        @Assert(matchings.getEdges().size, 2)
        @Assert(matchings.getEdges().contains(e1), true)
        @Assert(matchings.getEdges().contains(e3), true)
    }

    @TestCase
    func maximumWeightBipartiteMatching5(): Unit {
        let e1: DefaultWeightedEdge<String> = graph.addEdge("s1", "t1").getOrThrow()
        graph.setEdgeWeight(e1, 2.0)
        let e2: DefaultWeightedEdge<String> = graph.addEdge("s1", "t2").getOrThrow()
        graph.setEdgeWeight(e2, 1.0)
        let e3: DefaultWeightedEdge<String> = graph.addEdge("s2", "t2").getOrThrow()
        graph.setEdgeWeight(e3, 1.0)
        let e4: DefaultWeightedEdge<String> = graph.addEdge("s3", "t2").getOrThrow()
        graph.setEdgeWeight(e4, 1.0)
        let e5: DefaultWeightedEdge<String> = graph.addEdge("s3", "t3").getOrThrow()
        graph.setEdgeWeight(e5, 2.0)
        let e6: DefaultWeightedEdge<String> = graph.addEdge("s4", "t1").getOrThrow()
        graph.setEdgeWeight(e6, 2.0)
        let e7: DefaultWeightedEdge<String> = graph.addEdge("s4", "t4").getOrThrow()
        graph.setEdgeWeight(e7, 1.0)
        matcher = MaximumWeightBipartiteMatching<String, DefaultWeightedEdge<String>>(graph, partition1, partition2)
        let matchings: Matching<String, DefaultWeightedEdge<String>> = matcher.getMatching()
        @Assert(matchings.getEdges().size, 4)
        @Assert(matchings.getEdges().contains(e1), true)
        @Assert(matchings.getEdges().contains(e3), true)
        @Assert(matchings.getEdges().contains(e5), true)
        @Assert(matchings.getEdges().contains(e7), true)
        @Assert(matchings.getWeight(), 6.0)
    }
}
