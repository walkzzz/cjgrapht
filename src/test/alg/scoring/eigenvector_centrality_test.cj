package cjgrapht.test.alg.scoring

import cjgrapht.alg.interfaces.*
import cjgrapht.alg.scoring.*
import cjgrapht.graph.*
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class EigenvectorCentralityTest {
    @TestCase
    public func testGraph2Nodes() {
        let g: DirectedPseudograph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        g.addVertex("1")
        g.addVertex("2")
        g.addEdge("1", "2")
        g.addEdge("2", "1")

        let pr: VertexScoringAlgorithm<String, Float64> = EigenverctorCentrality(g)

        @Expect(abs(pr.getVertexScore("1") - 1.0/sqrt(Float64(2))) <= 0.0001)
        @Expect(abs(pr.getVertexScore("2") - 1.0/sqrt(Float64(2))) <= 0.0001)
    }

    @TestCase
    public func testGraph3Nodes() {
        let g: DirectedPseudograph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        g.addVertex("1")
        g.addVertex("2")
        g.addVertex("3")
        g.addEdge("1", "2")
        g.addEdge("2", "3")
        g.addEdge("3", "1")

        let pr: VertexScoringAlgorithm<String, Float64> = EigenverctorCentrality(g)

        @Expect(abs(pr.getVertexScore("1") - 1.0/sqrt(Float64(3))) <= 0.0001)
        @Expect(abs(pr.getVertexScore("2") - 1.0/sqrt(Float64(3))) <= 0.0001)
        @Expect(abs(pr.getVertexScore("3") - 1.0/sqrt(Float64(3))) <= 0.0001)
    }

    @TestCase
    public func testGraph1() {
        let g: DirectedPseudograph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        g.addVertex("0");
        g.addVertex("1");
        g.addVertex("2");
        g.addVertex("3");
        g.addVertex("4");

        g.addEdge("0", "1");
        g.addEdge("0", "2");
        g.addEdge("1", "3");
        g.addEdge("1", "2");
        g.addEdge("2", "1");
        g.addEdge("2", "4");
        g.addEdge("2", "3");
        g.addEdge("3", "1");
        g.addEdge("3", "2");
        g.addEdge("3", "3");
        g.addEdge("4", "2");
        g.addEdge("4", "0");

        let pr: VertexScoringAlgorithm<String, Float64> = EigenverctorCentrality(g)

        @Expect(abs(pr.getVertexScore("0") - 0.0804118124269846) <= 0.0001)
        @Expect(abs(pr.getVertexScore("1") - 0.4874638887709156) <= 0.0001)
        @Expect(abs(pr.getVertexScore("2") - 0.5455684699467233) <= 0.0001)
        @Expect(abs(pr.getVertexScore("3") - 0.6437373631538519) <= 0.0001)
        @Expect(abs(pr.getVertexScore("4") - 0.20945202182423747) <= 0.0001)
    }

    @TestCase
    public func testWeightedGraph1() {
        let g: DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>> = DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        g.addVertex("a");
        g.addVertex("b");
        g.addVertex("c");
        g.addVertex("d");

        g.setEdgeWeight(g.addEdge("a", "b").getOrThrow(), 1.0 / 2.0);
        g.setEdgeWeight(g.addEdge("a", "c").getOrThrow(), 1.0 / 3.0);
        g.setEdgeWeight(g.addEdge("b", "a").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("b", "b").getOrThrow(), 2.0);
        g.setEdgeWeight(g.addEdge("b", "d").getOrThrow(), 1.0 / 4.0);
        g.setEdgeWeight(g.addEdge("c", "a").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("c", "d").getOrThrow(), 3.0);
        g.setEdgeWeight(g.addEdge("d", "b").getOrThrow(), 1.0 / 5.0);
        g.setEdgeWeight(g.addEdge("d", "d").getOrThrow(), 1.0);

        let pr: VertexScoringAlgorithm<String, Float64> = EigenverctorCentrality(g)

        @Expect(abs(pr.getVertexScore("a") - 0.400610775759173) <= 0.0001)
        @Expect(abs(pr.getVertexScore("b") - 0.863882834704165) <= 0.0001)
        @Expect(abs(pr.getVertexScore("c") - 0.0580276877361552) <= 0.0001)
        @Expect(abs(pr.getVertexScore("d") - 0.299750298600000) <= 0.0001)
    }

    @TestCase
    public func testNonExistantVertex() {
        let _ = @ExpectThrows[IllegalArgumentException]({
            let g: DirectedPseudograph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

            g.addVertex("center");
            g.addVertex("a");
            g.addVertex("b");
            g.addVertex("c");

            g.addEdge("center", "a");
            g.addEdge("center", "b");
            g.addEdge("center", "c");

            let pr: VertexScoringAlgorithm<String, Float64> = EigenverctorCentrality(g)

            pr.getVertexScore("unknown")
        })
    }

    @TestCase
    public func testBadParameters1() {
        let _ = @ExpectThrows[IllegalArgumentException]({
            let g: DirectedPseudograph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

            EigenverctorCentrality(g, -1)
        })
    }

    @TestCase
    public func testBadParameters2() {
        let _ = @ExpectThrows[IllegalArgumentException]({
            let g: DirectedPseudograph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

            EigenverctorCentrality(g, 1, 0.0)
        })
    }
}
