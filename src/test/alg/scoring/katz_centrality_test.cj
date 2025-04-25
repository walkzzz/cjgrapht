package cjgrapht.test.alg.scoring

import cjgrapht.alg.interfaces.*
import cjgrapht.alg.scoring.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class KatzCentralityTest {
    @TestCase
    public func testGraph2Nodes() {
        let g: DirectedPseudograph<String, DefaultEdge<String>> = 
            DirectedPseudograph<String, DefaultEdge<String>>({ => DefaultEdge<String>() })
        
        g.addVertex("1")
        g.addVertex("2")
        g.addEdge("1", "2")
        g.addEdge("2", "1")

        let pr: VertexScoringAlgorithm<String, Float64> = KatzCentrality<String, DefaultEdge<String>>(g)

        @Expect(abs(pr.getVertexScore("1") - pr.getVertexScore("2")) < 0.0001)
    }

    @TestCase
    public func testExogenousFactor() {
        let g: DirectedPseudograph<String, DefaultEdge<String>> = 
            DirectedPseudograph<String, DefaultEdge<String>>({ => DefaultEdge<String>() })
        
        g.addVertex("1")
        g.addVertex("2")
        g.addEdge("1", "2")
        g.addEdge("2", "1")

        let pr: VertexScoringAlgorithm<String, Float64> = KatzCentrality<String, DefaultEdge<String>>(g, 0.5, {x =>
            if (x == "1") {
                0.5
            } else {
                1.0
            }
        })

        @Expect(abs(pr.getVertexScore("1") - 4.0 / 3.0) < 0.0001)
        @Expect(abs(pr.getVertexScore("2") - 5.0 / 3.0) < 0.0001)
    }

    @TestCase
    public func testGraph3Nodes() {
        let g: DirectedPseudograph<String, DefaultEdge<String>> =
            DirectedPseudograph<String, DefaultEdge<String>>({ => DefaultEdge<String>() })
        
        g.addVertex("1")
        g.addVertex("2")
        g.addVertex("3")
        g.addEdge("1", "2")
        g.addEdge("2", "3")
        g.addEdge("3", "1")

        let pr: VertexScoringAlgorithm<String, Float64> = KatzCentrality<String, DefaultEdge<String>>(g)

        @Expect(abs(pr.getVertexScore("1") - pr.getVertexScore("2")) < 0.0001)
        @Expect(abs(pr.getVertexScore("1") - pr.getVertexScore("3")) < 0.0001)
    }

    @TestCase
    public func testGraph1() {
        let g: DirectedPseudograph<String, DefaultEdge<String>> =
            DirectedPseudograph<String, DefaultEdge<String>>({ => DefaultEdge<String>() })
        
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

        g.addEdge("A", "E")
        g.addEdge("A", "F")
        g.addEdge("B", "E")
        g.addEdge("B", "F")
        g.addEdge("C", "E")
        g.addEdge("D", "E")
        g.addEdge("1", "E")
        g.addEdge("1", "F")
        g.addEdge("E", "1")
        g.addEdge("2", "E")
        g.addEdge("2", "F")
        g.addEdge("3", "F")
        g.addEdge("F", "3")
        g.addEdge("4", "F")
        g.addEdge("E", "4")
        g.addEdge("4", "5")
        g.addEdge("E", "F")

        let pr: VertexScoringAlgorithm<String, Float64> = KatzCentrality<String, DefaultEdge<String>>(g, 0.85)

        @Expect(abs(pr.getVertexScore("A") - 1.0000) < 0.5)
        @Expect(abs(pr.getVertexScore("B") - 1.0000) < 0.5)
        @Expect(abs(pr.getVertexScore("C") - 1.0000) < 0.5)
        @Expect(abs(pr.getVertexScore("D") - 1.0000) < 0.5)
        @Expect(abs(pr.getVertexScore("E") - 22.000) < 0.5)
        @Expect(abs(pr.getVertexScore("F") - 204.00) < 0.5)
        @Expect(abs(pr.getVertexScore("1") - 20.000) < 0.5)
        @Expect(abs(pr.getVertexScore("2") - 1.0000) < 0.5)
        @Expect(abs(pr.getVertexScore("3") - 174.00) < 0.5)
        @Expect(abs(pr.getVertexScore("4") - 20.000) < 0.5)
        @Expect(abs(pr.getVertexScore("5") - 18.000) < 0.5)
    }

    @TestCase
    public func testGraph2() {
        let g: DirectedPseudograph<String, DefaultEdge<String>> =
            DirectedPseudograph<String, DefaultEdge<String>>({ => DefaultEdge<String>() })
        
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

        g.addEdge("A", "E")
        g.addEdge("A", "F")
        g.addEdge("B", "E")
        g.addEdge("B", "F")
        g.addEdge("C", "E")
        g.addEdge("D", "E")
        g.addEdge("1", "E")
        g.addEdge("1", "F")
        g.addEdge("E", "1")
        g.addEdge("2", "E")
        g.addEdge("2", "F")
        g.addEdge("3", "F")
        g.addEdge("F", "3")
        g.addEdge("4", "F")
        g.addEdge("E", "4")
        g.addEdge("4", "5")
        g.addEdge("E", "F")

        let pr: VertexScoringAlgorithm<String, Float64> = KatzCentrality<String, DefaultEdge<String>>(g, 0.15)

        @Expect(abs(pr.getVertexScore("A") - 1.0000) < 0.05)
        @Expect(abs(pr.getVertexScore("B") - 1.0000) < 0.05)
        @Expect(abs(pr.getVertexScore("C") - 1.0000) < 0.05)
        @Expect(abs(pr.getVertexScore("D") - 1.0000) < 0.05)
        @Expect(abs(pr.getVertexScore("E") - 1.9400) < 0.05)
        @Expect(abs(pr.getVertexScore("F") - 2.3300) < 0.05)
        @Expect(abs(pr.getVertexScore("1") - 1.2900) < 0.05)
        @Expect(abs(pr.getVertexScore("2") - 1.0000) < 0.05)
        @Expect(abs(pr.getVertexScore("3") - 1.3500) < 0.05)
        @Expect(abs(pr.getVertexScore("4") - 1.2900) < 0.05)
        @Expect(abs(pr.getVertexScore("5") - 1.1900) < 0.05)
    }

    @TestCase
    public func testGraph3() {
        let g: DirectedPseudograph<String, DefaultEdge<String>> = 
            DirectedPseudograph<String, DefaultEdge<String>>({ => DefaultEdge<String>() })
        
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

        g.addEdge("A", "E")
        g.addEdge("A", "F")
        g.addEdge("B", "E")
        g.addEdge("B", "F")
        g.addEdge("C", "E")
        g.addEdge("D", "E")
        g.addEdge("1", "E")
        g.addEdge("1", "F")
        g.addEdge("E", "1")
        g.addEdge("2", "E")
        g.addEdge("2", "F")
        g.addEdge("3", "F")
        g.addEdge("F", "3")
        g.addEdge("4", "F")
        g.addEdge("E", "4")
        g.addEdge("4", "5")
        g.addEdge("E", "F")

        let exogenousfactormap: HashMap<String, Float64> = HashMap<String, Float64>()
        for (v in g.vertexSet()) {
            exogenousfactormap.put(v, 1.0)
        }
        exogenousfactormap.put("4", 2.0)

        let pr: VertexScoringAlgorithm<String, Float64> = KatzCentrality<String, DefaultEdge<String>>(g, 0.15, { v => exogenousfactormap.get(v).getOrThrow()})

        @Expect(abs(pr.getVertexScore("A") - 1.0000) < 0.005)
        @Expect(abs(pr.getVertexScore("B") - 1.0000) < 0.005)
        @Expect(abs(pr.getVertexScore("C") - 1.0000) < 0.005)
        @Expect(abs(pr.getVertexScore("D") - 1.0000) < 0.005)
        @Expect(abs(pr.getVertexScore("E") - 1.9400) < 0.005)
        @Expect(abs(pr.getVertexScore("F") - 2.4800) < 0.005)
        @Expect(abs(pr.getVertexScore("1") - 1.2900) < 0.005)
        @Expect(abs(pr.getVertexScore("2") - 1.0000) < 0.005)
        @Expect(abs(pr.getVertexScore("3") - 1.3700) < 0.005)
        @Expect(abs(pr.getVertexScore("4") - 2.2900) < 0.005)
        @Expect(abs(pr.getVertexScore("5") - 1.3400) < 0.005)
    }

    @TestCase
    public func testWeightedGraph1() {
        let g: DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>> = 
            DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>>({ => DefaultWeightedEdge<String>() })
        
        g.addVertex("center")
        g.addVertex("a")
        g.addVertex("b")
        g.addVertex("c")

        g.setEdgeWeight(g.addEdge("center", "a").getOrThrow(), 75.0)
        g.setEdgeWeight(g.addEdge("center", "b").getOrThrow(), 20.0)
        g.setEdgeWeight(g.addEdge("center", "c").getOrThrow(), 5.0)

        let pr: VertexScoringAlgorithm<String, Float64> = KatzCentrality<String, DefaultWeightedEdge<String>>(g, 0.85, 100, 0.0001)

        @Expect(abs(pr.getVertexScore("center") - 1.0000) < 0.0001)
        @Expect(abs(pr.getVertexScore("a") - 64.7500) < 0.0001)
        @Expect(abs(pr.getVertexScore("b") - 18.0000) < 0.0001)
        @Expect(abs(pr.getVertexScore("c") - 5.2500) < 0.0001)
    }

    @TestCase
    public func testWeightedGraph2() {
        let g: DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>> = 
            DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>>({ => DefaultWeightedEdge<String>() })
        
        g.addVertex("center")
        g.addVertex("a")
        g.addVertex("b")
        g.addVertex("c")

        g.setEdgeWeight(g.addEdge("center", "a").getOrThrow(), 1.0)
        g.setEdgeWeight(g.addEdge("center", "b").getOrThrow(), 1.0)
        g.setEdgeWeight(g.addEdge("center", "c").getOrThrow(), 1.0)

        let pr: VertexScoringAlgorithm<String, Float64> = KatzCentrality<String, DefaultWeightedEdge<String>>(g, 0.85, 100, 0.0001)

        @Expect(abs(pr.getVertexScore("center") - 1.0000) < 0.0001)
        @Expect(abs(pr.getVertexScore("a") - 1.8500) < 0.0001)
        @Expect(abs(pr.getVertexScore("b") - 1.8500) < 0.0001)
        @Expect(abs(pr.getVertexScore("c") - 1.8500) < 0.0001)
    }

    @TestCase
    public func testUnweightedGraph2() {
        let g: DirectedPseudograph<String, DefaultEdge<String>> = 
            DirectedPseudograph<String, DefaultEdge<String>>({ => DefaultEdge<String>() })
        
        g.addVertex("center")
        g.addVertex("a")
        g.addVertex("b")
        g.addVertex("c")
        g.addVertex("d")

        g.addEdge("center", "a");
        g.addEdge("center", "b");
        g.addEdge("center", "c");

        let pr: VertexScoringAlgorithm<String, Float64> = KatzCentrality<String, DefaultEdge<String>>(g, 0.85, 100, 0.0001)

        @Expect(abs(pr.getVertexScore("center") - 1.0000) < 0.0001)
        @Expect(abs(pr.getVertexScore("a") - 1.8500) < 0.0001)
        @Expect(abs(pr.getVertexScore("b") - 1.8500) < 0.0001)
        @Expect(abs(pr.getVertexScore("c") - 1.8500) < 0.0001)
        @Expect(abs(pr.getVertexScore("d") - 1.0000) < 0.0001)
    }

    @TestCase
    public func testEmptyGraph() {
        let g: DirectedPseudograph<String, DefaultEdge<String>> = 
            DirectedPseudograph<String, DefaultEdge<String>>({ => DefaultEdge<String>() })
        
        let pr: VertexScoringAlgorithm<String, Float64> = KatzCentrality<String, DefaultEdge<String>>(g, 0.85, 100, 0.0001)

        @Expect(pr.getScores().isEmpty())
    }

    @TestCase
    public func testNonExistantVertex() {
        let g: DirectedPseudograph<String, DefaultEdge<String>> = 
            DirectedPseudograph<String, DefaultEdge<String>>({ => DefaultEdge<String>() })
        
        g.addVertex("center")
        g.addVertex("a")
        g.addVertex("b")
        g.addVertex("c")
        g.addVertex("d")

        g.addEdge("center", "a")
        g.addEdge("center", "b")
        g.addEdge("center", "c")

        let pr: VertexScoringAlgorithm<String, Float64> = KatzCentrality<String, DefaultEdge<String>>(g, 0.85, 100, 0.0001)

        let _ = @ExpectThrows(pr.getVertexScore("unknown"))
    }

    @TestCase
    public func testBadParameters1() {
        let g: DirectedPseudograph<String, DefaultEdge<String>> = 
            DirectedPseudograph<String, DefaultEdge<String>>({ => DefaultEdge<String>() })

        let _ = @ExpectThrows(KatzCentrality<String, DefaultEdge<String>>(g, -1.0, 100, 0.0001))
    }

    @TestCase
    public func testBadParameters2() {
        let g: DirectedPseudograph<String, DefaultEdge<String>> = 
            DirectedPseudograph<String, DefaultEdge<String>>({ => DefaultEdge<String>() })

        let _ = @ExpectThrows(KatzCentrality<String, DefaultEdge<String>>(g, 0.85, 0, 0.0001))
    }

    @TestCase
    public func testBadParameters3() {
        let g: DirectedPseudograph<String, DefaultEdge<String>> = 
            DirectedPseudograph<String, DefaultEdge<String>>({ => DefaultEdge<String>() })
        
        let _ = @ExpectThrows(KatzCentrality<String, DefaultEdge<String>>(g, 0.85, 100, 0.0))
    }
}