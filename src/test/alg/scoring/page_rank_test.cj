package cjgrapht.test.alg.scoring

import cjgrapht.alg.interfaces.*
import cjgrapht.alg.scoring.*
import cjgrapht.graph.*
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class PageRankTest {
    public static func comparePrWeights(a: Float64, b: Float64, tolerance: Float64): Bool {
        // 比较在容差为 tolerance 的情况下两个结果是否相等
        return abs(a - b) <= tolerance
    }

    @TestCase
    public func testGraph2Nodes() {
        let g: Graph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        g.addVertex("1")
        g.addVertex("2")
        g.addEdge("1", "2")
        g.addEdge("2", "1")

        let pr: VertexScoringAlgorithm<String, Float64> = PageRank(g)

        @Expect(comparePrWeights(pr.getVertexScore("1"), pr.getVertexScore("2"), 0.0001), true)
    }

    @TestCase
    public func testGraph3Nodes() {
        let g: Graph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        g.addVertex("1")
        g.addVertex("2")
        g.addVertex("3")
        g.addEdge("1", "2")
        g.addEdge("2", "3")
        g.addEdge("3", "1")

        let pr: VertexScoringAlgorithm<String, Float64> = PageRank(g)

        @Expect(comparePrWeights(pr.getVertexScore("1"), pr.getVertexScore("2"), 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("1"), pr.getVertexScore("3"), 0.0001), true)
    }

    @TestCase
    public func testGraphWikipedia() {
        let g: Graph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        g.addVertex("A")
        g.addVertex("B")
        g.addVertex("C")
        g.addVertex("D")
        g.addVertex("E")
        g.addVertex("F")
        g.addVertex("1")
        g.addVertex("2")
        g.addVertex("3")
        g.addVertex("4")
        g.addVertex("5")

        g.addEdge("B", "C")
        g.addEdge("C", "B")
        g.addEdge("D", "A")
        g.addEdge("D", "B")
        g.addEdge("E", "D")
        g.addEdge("E", "B")
        g.addEdge("E", "F")
        g.addEdge("F", "B")
        g.addEdge("F", "E")
        g.addEdge("1", "B")
        g.addEdge("1", "E")
        g.addEdge("2", "B")
        g.addEdge("2", "E")
        g.addEdge("3", "B")
        g.addEdge("3", "E")
        g.addEdge("4", "E")
        g.addEdge("5", "E")

        let pr: VertexScoringAlgorithm<String, Float64> = PageRank(g)

        @Expect(comparePrWeights(pr.getVertexScore("A"), 0.03278, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("B"), 0.38435, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("C"), 0.34295, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("D"), 0.03908, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("E"), 0.08088, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("F"), 0.03908, 0.0001), true)

        @Expect(comparePrWeights(pr.getVertexScore("1"), 0.01616, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("2"), 0.01616, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("3"), 0.01616, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("4"), 0.01616, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("5"), 0.01616, 0.0001), true)
    }

    @TestCase
    public func testUndirectedGraphWikipedia() {
        let g: Graph<String, DefaultEdge<String>> = Pseudograph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})

        g.addVertex("A")
        g.addVertex("B")
        g.addVertex("C")
        g.addVertex("D")
        g.addVertex("E")
        g.addVertex("F")
        g.addVertex("1")
        g.addVertex("2")
        g.addVertex("3")
        g.addVertex("4")
        g.addVertex("5")

        g.addEdge("B", "C")
        g.addEdge("C", "B")
        g.addEdge("D", "A")
        g.addEdge("D", "B")
        g.addEdge("E", "D")
        g.addEdge("E", "B")
        g.addEdge("E", "F")
        g.addEdge("F", "B")
        g.addEdge("F", "E")
        g.addEdge("1", "B")
        g.addEdge("1", "E")
        g.addEdge("2", "B")
        g.addEdge("2", "E")
        g.addEdge("3", "B")
        g.addEdge("3", "E")
        g.addEdge("4", "E")
        g.addEdge("5", "E")

        let pr: VertexScoringAlgorithm<String, Float64> = PageRank(g)

        @Expect(comparePrWeights(pr.getVertexScore("A"), 0.0404, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("B"), 0.2152, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("C"), 0.0593, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("D"), 0.0945, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("E"), 0.2511, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("F"), 0.0839, 0.0001), true)

        @Expect(comparePrWeights(pr.getVertexScore("1"), 0.0602, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("2"), 0.0602, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("3"), 0.0602, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("4"), 0.0373, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("5"), 0.0373, 0.0001), true)
    }

    @TestCase
    public func testWeightedGraph1() {
        let g: Graph<String, DefaultWeightedEdge<String>> = DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        g.addVertex("center")
        g.addVertex("a")
        g.addVertex("b")
        g.addVertex("c")

        g.setEdgeWeight(g.addEdge("center", "a").getOrThrow(), 75.0)
        g.setEdgeWeight(g.addEdge("center", "b").getOrThrow(), 20.0)
        g.setEdgeWeight(g.addEdge("center", "c").getOrThrow(), 5.0)

        let pr: VertexScoringAlgorithm<String, Float64> = PageRank(g, 0.85, 100, 0.0001)

        @Expect(comparePrWeights(pr.getVertexScore("center"), 0.2061, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("a"), 0.3376, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("b"), 0.2412, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("c"), 0.2149, 0.0001), true)
    }

    @TestCase
    public func testUnweightedGraph1() {
        let g: Graph<String, DefaultWeightedEdge<String>> = DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        g.addVertex("center")
        g.addVertex("a")
        g.addVertex("b")
        g.addVertex("c")

        g.setEdgeWeight(g.addEdge("center", "a").getOrThrow(), 1.0)
        g.setEdgeWeight(g.addEdge("center", "b").getOrThrow(), 1.0)
        g.setEdgeWeight(g.addEdge("center", "c").getOrThrow(), 1.0)

        let pr: VertexScoringAlgorithm<String, Float64> = PageRank(g, 0.85, 100, 0.0001)

        @Expect(comparePrWeights(pr.getVertexScore("center"), 0.2061, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("a"), 0.2646, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("b"), 0.2646, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("c"), 0.2646, 0.0001), true)
    }

    @TestCase
    public func testUnweightedGraph2() {
        let g: Graph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        g.addVertex("center")
        g.addVertex("a")
        g.addVertex("b")
        g.addVertex("c")
        g.addVertex("d")

        g.addEdge("center", "a")
        g.addEdge("center", "b")
        g.addEdge("center", "c")

        let pr: VertexScoringAlgorithm<String, Float64> = PageRank(g, 0.85, 100, 0.0001)

        @Expect(comparePrWeights(pr.getVertexScore("center"), 0.1709, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("a"), 0.21937, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("b"), 0.21937, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("c"), 0.21937, 0.0001), true)
        @Expect(comparePrWeights(pr.getVertexScore("d"), 0.1709, 0.0001), true)
    }

    @TestCase
    public func testEmptyGraph() {
        let g: Graph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        let pr: VertexScoringAlgorithm<String, Float64> = PageRank(g, 0.85, 100, 0.0001)

        @Expect(pr.getScores().isEmpty(), true)
    }

    @TestCase
    public func testNonExistantVertex() {
        let g: Graph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        g.addVertex("center")
        g.addVertex("a")
        g.addVertex("b")
        g.addVertex("c")
        g.addVertex("d")

        g.addEdge("center", "a")
        g.addEdge("center", "b")
        g.addEdge("center", "c")

        let pr: VertexScoringAlgorithm<String, Float64> = PageRank(g, 0.85, 100, 0.0001)

        @AssertThrows(pr.getVertexScore("unknown"))
    }

    @TestCase
    public func testBadParameters() {
        let g: Graph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        @AssertThrows(PageRank(g, 1.1, 100, 0.0001))
        @AssertThrows(PageRank(g, 0.85, 0, 0.0001))
        @AssertThrows(PageRank(g, 0.85, 100, 0.0))
    }
}
