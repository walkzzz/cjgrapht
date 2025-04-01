package cjgrapht.test.alg.scoring

import cjgrapht.alg.interfaces.*
import cjgrapht.alg.scoring.*
import cjgrapht.graph.*
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class HarmonicCenralityTest{
    @TestCase
    public func testOutgoing(){
        let g:Graph<String,DefaultEdge<String>>=createInstance1()
        let pr:VertexScoringAlgorithm<String, Float64>=HarmonicCentrality(g, false, true);

        @Expect(abs((1.0 / 1.0 + 1.0 / 1.0 + 1.0 / 2.0 + 1.0 / 3.0) / 4.0 - pr.getVertexScore("1")) <= 1e-9)
        @Expect(abs((1.0 / 3.0 + 1.0 / 1.0 + 1.0 / 2.0 + 1.0 / 3.0) / 4.0 - pr.getVertexScore("2")) <= 1e-9)
        @Expect(abs((1.0 / 2.0 + 1.0 / 3.0 + 1.0 / 1.0 + 1.0 / 2.0) / 4.0 - pr.getVertexScore("3")) <= 1e-9)
        @Expect(abs((1.0 / 1.0 + 1.0 / 2.0 + 1.0 / 2.0 + 1.0 / 1.0) / 4.0 - pr.getVertexScore("4")) <= 1e-9)
        @Expect(abs((1.0 / 3.0 + 1.0 / 4.0 + 1.0 / 1.0 + 1.0 / 2.0) / 4.0 - pr.getVertexScore("5")) <= 1e-9)
    }

    @TestCase
    public func testIncoming(){
        let g:Graph<String,DefaultEdge<String>>=createInstance1()
        let pr:VertexScoringAlgorithm<String, Float64>=HarmonicCentrality(g, true, true);

        @Expect(abs((1.0 / 3.0 + 1.0 / 2.0 + 1.0 / 1.0 + 1.0 / 3.0) / 4.0 - pr.getVertexScore("1")) <= 1e-9)
        @Expect(abs((1.0 / 1.0 + 1.0 / 3.0 + 1.0 / 2.0 + 1.0 / 4.0) / 4.0 - pr.getVertexScore("2")) <= 1e-9)
        @Expect(abs((1.0 / 1.0 + 1.0 / 1.0 + 1.0 / 2.0 + 1.0 / 1.0) / 4.0 - pr.getVertexScore("3")) <= 1e-9)
        @Expect(abs((1.0 / 2.0 + 1.0 / 2.0 + 1.0 / 1.0 + 1.0 / 2.0) / 4.0 - pr.getVertexScore("4")) <= 1e-9)
        @Expect(abs((1.0 / 3.0 + 1.0 / 3.0 + 1.0 / 2.0 + 1.0 / 1.0) / 4.0 - pr.getVertexScore("5")) <= 1e-9)
    }

    @TestCase
    public func testIncomingNoNormalization(){
        let g:Graph<String,DefaultEdge<String>>=createInstance1()
        let pr:VertexScoringAlgorithm<String, Float64>=HarmonicCentrality(g, true, false);

        @Expect(abs((1.0 / 3.0 + 1.0 / 2.0 + 1.0 / 1.0 + 1.0 / 3.0) - pr.getVertexScore("1")) <= 1e-9)
        @Expect(abs((1.0 / 1.0 + 1.0 / 3.0 + 1.0 / 2.0 + 1.0 / 4.0) - pr.getVertexScore("2")) <= 1e-9)
        @Expect(abs((1.0 / 1.0 + 1.0 / 1.0 + 1.0 / 2.0 + 1.0 / 1.0) - pr.getVertexScore("3")) <= 1e-9)
        @Expect(abs((1.0 / 2.0 + 1.0 / 2.0 + 1.0 / 1.0 + 1.0 / 2.0) - pr.getVertexScore("4")) <= 1e-9)
        @Expect(abs((1.0 / 3.0 + 1.0 / 3.0 + 1.0 / 2.0 + 1.0 / 1.0) - pr.getVertexScore("5")) <= 1e-9)
    }

    @TestCase
    public func testUndirected(){
        let g:Graph<String,DefaultEdge<String>>=AsUndirectedGraph(createInstance1())
        let pr1:VertexScoringAlgorithm<String, Float64>=HarmonicCentrality(g, true, true);
        let pr2:VertexScoringAlgorithm<String, Float64>=HarmonicCentrality(g, false, true);

        @Expect(abs((1.0 / 1.0 + 1.0 / 1.0 + 1.0 / 1.0 + 1.0 / 2.0) / 4.0 - pr1.getVertexScore("1")) <= 1e-9)
        @Expect(abs((1.0 / 1.0 + 1.0 / 1.0 + 1.0 / 1.0 + 1.0 / 2.0) / 4.0 - pr2.getVertexScore("1")) <= 1e-9)
        @Expect(abs((1.0 / 1.0 + 1.0 / 1.0 + 1.0 / 2.0 + 1.0 / 2.0) / 4.0 - pr1.getVertexScore("2")) <= 1e-9)
        @Expect(abs((1.0 / 1.0 + 1.0 / 1.0 + 1.0 / 2.0 + 1.0 / 2.0) / 4.0 - pr2.getVertexScore("2")) <= 1e-9)
        @Expect(abs((1.0 / 1.0 + 1.0 / 1.0 + 1.0 / 1.0 + 1.0 / 1.0) / 4.0 - pr1.getVertexScore("3")) <= 1e-9)
        @Expect(abs((1.0 / 1.0 + 1.0 / 1.0 + 1.0 / 1.0 + 1.0 / 1.0) / 4.0 - pr2.getVertexScore("3")) <= 1e-9)
        @Expect(abs((1.0 / 1.0 + 1.0 / 2.0 + 1.0 / 1.0 + 1.0 / 1.0) / 4.0 - pr1.getVertexScore("4")) <= 1e-9)
        @Expect(abs((1.0 / 1.0 + 1.0 / 2.0 + 1.0 / 1.0 + 1.0 / 1.0) / 4.0 - pr2.getVertexScore("4")) <= 1e-9)
        @Expect(abs((1.0 / 2.0 + 1.0 / 2.0 + 1.0 / 1.0 + 1.0 / 1.0) / 4.0 - pr1.getVertexScore("5")) <= 1e-9)
        @Expect(abs((1.0 / 2.0 + 1.0 / 2.0 + 1.0 / 1.0 + 1.0 / 1.0) / 4.0 - pr2.getVertexScore("5")) <= 1e-9)
    }

    @TestCase
    public func testNegativeWeights(){
        let g: DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>> = DirectedWeightedPseudograph<String, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        g.addVertex("1");
        g.addVertex("2");
        g.addVertex("3");
        g.addVertex("4");
        g.addVertex("5");
        g.addEdge("1", "2");

        let e13=g.addEdge("1","3").getOrThrow()

        g.addEdge("2", "3");
        g.addEdge("3", "4");
        g.addEdge("4", "1");
        g.addEdge("4", "5");
        g.addEdge("5", "3");

        g.setEdgeWeight(e13, -1.0)

        let pr:VertexScoringAlgorithm<String, Float64>=HarmonicCentrality(g, false, true);

        @Expect(Float64.Inf, pr.getVertexScore("1"))
        @Expect(abs((1.0 / 3.0 + 1.0 / 1.0 + 1.0 / 2.0 + 1.0 / 3.0) / 4.0 - pr.getVertexScore("2")) <= 1e-9)
        @Expect(abs((1.0 / 2.0 + 1.0 / 3.0 + 1.0 / 1.0 + 1.0 / 2.0) / 4.0 - pr.getVertexScore("3")) <= 1e-9)
        @Expect(Float64.Inf, pr.getVertexScore("4"))
        @Expect(abs((1.0 / 3.0 + 1.0 / 4.0 + 1.0 / 1.0 + 1.0 / 2.0) / 4.0 - pr.getVertexScore("5")) <= 1e-9)
    }

    @TestCase
    public func testDisconnectedOutgoing(){
        let g:Graph<String,DefaultEdge<String>>=createInstance1()
        g.addVertex("6")

        let pr:VertexScoringAlgorithm<String, Float64>=HarmonicCentrality(g, false, true);

        @Expect(abs((1.0 / 1.0 + 1.0 / 1.0 + 1.0 / 2.0 + 1.0 / 3.0) / 5.0 - pr.getVertexScore("1")) <= 1e-9)
        @Expect(abs((1.0 / 3.0 + 1.0 / 1.0 + 1.0 / 2.0 + 1.0 / 3.0) / 5.0 - pr.getVertexScore("2")) <= 1e-9)
        @Expect(abs((1.0 / 2.0 + 1.0 / 3.0 + 1.0 / 1.0 + 1.0 / 2.0) / 5.0 - pr.getVertexScore("3")) <= 1e-9)
        @Expect(abs((1.0 / 1.0 + 1.0 / 2.0 + 1.0 / 2.0 + 1.0 / 1.0) / 5.0 - pr.getVertexScore("4")) <= 1e-9)
        @Expect(abs((1.0 / 3.0 + 1.0 / 4.0 + 1.0 / 1.0 + 1.0 / 2.0) / 5.0 - pr.getVertexScore("5")) <= 1e-9)
        @Expect(abs(0.0 - pr.getVertexScore("6")) <= 1e-9)
    }

    @TestCase
    public func testSingletonWithNormalize(){
        let g: DirectedPseudograph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        g.addVertex("1")

        let pr:VertexScoringAlgorithm<String, Float64>=HarmonicCentrality(g, false, true);
        @Expect(abs(0.0 - pr.getVertexScore("1")) <= 1e-9)
    }

    @TestCase
    public func testSingletonWithoutNormalize(){
        let g: DirectedPseudograph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        g.addVertex("1")

        let pr:VertexScoringAlgorithm<String, Float64>=HarmonicCentrality(g, false, false);
        @Expect(abs(0.0 - pr.getVertexScore("1")) <= 1e-9)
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