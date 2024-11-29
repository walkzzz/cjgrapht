package cjgrapht.test.graph

import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.graph.*
import std.collection.*

@Test
public class UnweightedGraphAsWeightedGraphTest {
    private var v1: String = "v1";
    private var v2: String = "v2";
    private var v3: String = "v3";
    private var v4: String = "v4";

    @TestCase
    public func testSetEdgeWeight(): Unit {
        var loop: DefaultWeightedEdge<String>
        var e12: DefaultWeightedEdge<String>
        let e12weight: Float64 = -123.54
        var e23: DefaultWeightedEdge<String>
        let e23weight: Float64 = 89.00
        var e24: DefaultWeightedEdge<String>
        let e24weight: Float64 = 3.00
        var weightedGraph: Graph<String, DefaultWeightedEdge<String>>

        var graph: Graph<String, DefaultWeightedEdge<String>> = GraphBuilder<String, DefaultWeightedEdge<String>, Graph<String,
                DefaultWeightedEdge<String>>>(
            DefaultUndirectedWeightedGraph<String, DefaultWeightedEdge<String>>({=> DefaultWeightedEdge<String>()})).
            addVertex(v1).addVertices(v2, v3).addVertex(v4).build();

        e12 = graph.addEdge(v1, v2).getOrThrow()
        e23 = graph.addEdge(v2, v3).getOrThrow()
        e24 = graph.addEdge(v2, v4).getOrThrow()
        loop = graph.addEdge(v4, v4).getOrThrow()

        var graphWeights: Map<DefaultWeightedEdge<String>, Float64> = HashMap<DefaultWeightedEdge<String>, Float64>()
        graphWeights.put(e12, e12weight)
        graphWeights.put(e23, e23weight)
        graphWeights.put(e24, e24weight)

        weightedGraph = asWeightedGraph<String, DefaultWeightedEdge<String>>(graph, graphWeights)

        var newWeight: Float64 = -999.00
        weightedGraph.setEdgeWeight(e12, newWeight)
        @Expect(newWeight,weightedGraph.getEdgeWeight(e12))
    }

    @TestCase
    public func testGetEdgeWeight(): Unit {
        var loop: DefaultWeightedEdge<String>
        var e12: DefaultWeightedEdge<String>
        let e12weight: Float64 = -123.54
        var e23: DefaultWeightedEdge<String>
        let e23weight: Float64 = 89.00
        var e24: DefaultWeightedEdge<String>
        let e24weight: Float64 = 3.00
        var weightedGraph: Graph<String, DefaultWeightedEdge<String>>

        var graph: Graph<String, DefaultWeightedEdge<String>> = GraphBuilder<String, DefaultWeightedEdge<String>, Graph<String,
                DefaultWeightedEdge<String>>>(
            DefaultUndirectedWeightedGraph<String, DefaultWeightedEdge<String>>({=> DefaultWeightedEdge<String>()})).
            addVertex(v1).addVertices(v2, v3).addVertex(v4).build();

        e12 = graph.addEdge(v1, v2).getOrThrow()
        e23 = graph.addEdge(v2, v3).getOrThrow()
        e24 = graph.addEdge(v2, v4).getOrThrow()
        loop = graph.addEdge(v4, v4).getOrThrow()

        var graphWeights: Map<DefaultWeightedEdge<String>, Float64> = HashMap<DefaultWeightedEdge<String>, Float64>()
        graphWeights.put(e12, e12weight)
        graphWeights.put(e23, e23weight)
        graphWeights.put(e24, e24weight)

        weightedGraph = asWeightedGraph<String, DefaultWeightedEdge<String>>(graph, graphWeights)

        @Expect(e23weight,weightedGraph.getEdgeWeight(e23))
    }

    @TestCase
    public func testGetType(): Unit {
        var loop: DefaultWeightedEdge<String>
        var e12: DefaultWeightedEdge<String>
        let e12weight: Float64 = -123.54
        var e23: DefaultWeightedEdge<String>
        let e23weight: Float64 = 89.00
        var e24: DefaultWeightedEdge<String>
        let e24weight: Float64 = 3.00
        var weightedGraph: Graph<String, DefaultWeightedEdge<String>>

        var graph: Graph<String, DefaultWeightedEdge<String>> = GraphBuilder<String, DefaultWeightedEdge<String>, Graph<String,
                DefaultWeightedEdge<String>>>(
            DefaultUndirectedWeightedGraph<String, DefaultWeightedEdge<String>>({=> DefaultWeightedEdge<String>()})).
            addVertex(v1).addVertices(v2, v3).addVertex(v4).build();

        e12 = graph.addEdge(v1, v2).getOrThrow()
        e23 = graph.addEdge(v2, v3).getOrThrow()
        e24 = graph.addEdge(v2, v4).getOrThrow()
        loop = graph.addEdge(v4, v4).getOrThrow()

        var graphWeights: Map<DefaultWeightedEdge<String>, Float64> = HashMap<DefaultWeightedEdge<String>, Float64>()
        graphWeights.put(e12, e12weight)
        graphWeights.put(e23, e23weight)
        graphWeights.put(e24, e24weight)

        weightedGraph = asWeightedGraph<String, DefaultWeightedEdge<String>>(graph, graphWeights)

        @Expect(weightedGraph.getType().isWeighted(),true)
    }
}
