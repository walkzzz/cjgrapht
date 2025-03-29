package cjgrapht.test.alg.scoring

import std.collection.*
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.alg.interfaces.*
import cjgrapht.alg.scoring.*
import cjgrapht.graph.*


@Test
public class ClosenessCentralityTest {
    @TestCase
    public func testOutgoing() {
        let g = createInstance1()

        let pr: VertexScoringAlgorithm<String, Float64> = ClosenessCentrality(g, false, true)

        @Expect(4.0 / 7.0, pr.getVertexScore("1"))
        @Expect(4.0/ 9.0, pr.getVertexScore("2"))
        @Expect(4.0/ 8.0, pr.getVertexScore("3"))
        @Expect(4.0/ 6.0, pr.getVertexScore("4"))
        @Expect(4.0/ 10.0, pr.getVertexScore("5"))
    }

    @TestCase
    public func testIncoming() {
        let g = createInstance1()

        let pr: VertexScoringAlgorithm<String, Float64> = ClosenessCentrality(g, true, true)

        @Expect(4.0 / 9.0, pr.getVertexScore("1"))
        @Expect(4.0/ 10.0, pr.getVertexScore("2"))
        @Expect(4.0/ 5.0, pr.getVertexScore("3"))
        @Expect(4.0/ 7.0, pr.getVertexScore("4"))
        @Expect(4.0/ 9.0, pr.getVertexScore("5"))
    }

    @TestCase
    public func testIncomingNoNormalization() {
        let g = createInstance1()

        let pr: VertexScoringAlgorithm<String, Float64> = ClosenessCentrality(g, true, false)

        @Expect(1.0 / 9.0, pr.getVertexScore("1"))
        @Expect(1.0/ 10.0, pr.getVertexScore("2"))
        @Expect(1.0/ 5.0, pr.getVertexScore("3"))
        @Expect(1.0/ 7.0, pr.getVertexScore("4"))
        @Expect(1.0/ 9.0, pr.getVertexScore("5"))
    }

    @TestCase
    public func testUndirected() {
        let g = AsUndirectedGraph(createInstance1())

        let pr1: VertexScoringAlgorithm<String, Float64> = ClosenessCentrality(g, true, true);
        let pr2: VertexScoringAlgorithm<String, Float64> = ClosenessCentrality(g, false, true);

        @Expect(4.0 / 5.0, pr1.getVertexScore("1"))
        @Expect(4.0 / 5.0, pr2.getVertexScore("1"))
        @Expect(4.0 / 6.0, pr1.getVertexScore("2"))
        @Expect(4.0 / 6.0, pr2.getVertexScore("2"))
        @Expect(4.0 / 4.0, pr1.getVertexScore("3"))
        @Expect(4.0 / 4.0, pr2.getVertexScore("3"))
        @Expect(4.0 / 5.0, pr1.getVertexScore("4"))
        @Expect(4.0 / 5.0, pr2.getVertexScore("4"))
        @Expect(4.0 / 6.0, pr1.getVertexScore("5"))
        @Expect(4.0 / 6.0, pr2.getVertexScore("5"))
    }

    @TestCase
    public func testNegativeWeights() {
        let g: DirectedWeightedPseudograph<String, DefaultEdge<String>> = DirectedWeightedPseudograph(
            {=> DefaultEdge<String>()});

        g.addVertex("1");
        g.addVertex("2");
        g.addVertex("3");
        g.addVertex("4");
        g.addVertex("5");
        g.addEdge("1", "2");
        let e13 = g.addEdge("1", "3").getOrThrow();
        g.addEdge("2", "3");
        g.addEdge("3", "4");
        g.addEdge("4", "1");
        g.addEdge("4", "5");
        g.addEdge("5", "3");

        g.setEdgeWeight(e13, -1.0);

        let pr: VertexScoringAlgorithm<String, Float64> = ClosenessCentrality(g, false, true)

        @Expect(4.0 / 1.0, pr.getVertexScore("1"))
        @Expect(4.0/ 9.0, pr.getVertexScore("2"))
        @Expect(4.0/ 8.0, pr.getVertexScore("3"))
        @Expect(4.0/ 4.0, pr.getVertexScore("4"))
        @Expect(4.0/ 10.0, pr.getVertexScore("5"))
    }

    @TestCase
    public func testDisconnectedOutgoing() {
        let g = createInstance1()
        g.addVertex("6");

        let pr: VertexScoringAlgorithm<String, Float64> = ClosenessCentrality(g, false, true)

        @Expect(0.0, pr.getVertexScore("1"))
        @Expect(0.0, pr.getVertexScore("2"))
        @Expect(0.0, pr.getVertexScore("3"))
        @Expect(0.0, pr.getVertexScore("4"))
        @Expect(0.0, pr.getVertexScore("5"))
        @Expect(0.0, pr.getVertexScore("6"))
    }

    @TestCase
    public func testSingletonWithNormalize()
    {
        let g = DirectedPseudograph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})
        g.addVertex("1");
        let pr: VertexScoringAlgorithm<String, Float64> = ClosenessCentrality(g, false, true)
        @Expect(pr.getVertexScore("1").isNaN());
    }

    @TestCase
    public func testSingletonWithoutNormalize()
    {
        let g = DirectedPseudograph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})
        g.addVertex("1");
        let pr: VertexScoringAlgorithm<String, Float64> = ClosenessCentrality(g, false, false)
        @Expect(Float64.Inf, pr.getVertexScore("1"));
    }

    private func createInstance1(): Graph<String, DefaultEdge<String>> {
        let g = DirectedPseudograph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})
        g.addVertex("1");
        g.addVertex("2");
        g.addVertex("3");
        g.addVertex("4");
        g.addVertex("5");
        g.addEdge("1", "2");
        g.addEdge("1", "3");
        g.addEdge("2", "3");
        g.addEdge("3", "4");
        g.addEdge("4", "1");
        g.addEdge("4", "5");
        g.addEdge("5", "3");
        return g;
    }
}
