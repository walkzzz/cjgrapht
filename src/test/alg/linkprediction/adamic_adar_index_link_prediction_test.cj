package cjgrapht.test.alg.linkprediction

import cjgrapht.alg.interfaces.*
import cjgrapht.alg.linkprediction.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class AdamicAdarIndexLinkPredictionTest {
    @TestCase
    public func testPrediction(): Unit {
        let graph: Graph<Int64, DefaultEdge<String>> = GraphTypeBuilder<Int64, DefaultEdge<String>>
            .unDirected<Int64, DefaultEdge<String>>()
            .weighted(false)
            .vertexSupplier(SupplierUtil<Int64>.createIntegerSupplier())
            .edgeSupplier(SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER)
            .buildGraph()

        let edges: Array<Array<Int64>> = [[0, 1], [0, 3], [1, 2], [1, 4], [2, 3], [2, 4], [3, 4], [3, 5], [4, 5]]
        TestUtil.constructGraph(graph, edges)

        let linkPrediction: AdamicAdarIndexLinkPrediction<Int64, DefaultEdge<String>> = AdamicAdarIndexLinkPrediction<Int64, DefaultEdge<String>>(
            graph)
        let score: Array<Float64> = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]

        var pos: Int64 = 0
        for (u in graph.vertexSet()) {
            for (v in graph.vertexSet()) {
                if (u >= v || graph.containsEdge(u, v)) {
                    continue
                }
                let result = linkPrediction.predict(u, v)
                score[pos] = result
                pos += 1
            }
        }

        let expected: Array<Float64> = [1.631586747071319, 1.631586747071319, 0.7213475204444817, 3.074281787960283,
            0.7213475204444817, 1.4426950408889634]
        @Expect(expected, score)
    }

    @TestCase
    public func testPredictionWithListOfPairs(): Unit {
        let graph: Graph<Int64, DefaultEdge<String>> = GraphTypeBuilder<Int64, DefaultEdge<String>>
            .unDirected<Int64, DefaultEdge<String>>()
            .weighted(false)
            .vertexSupplier(SupplierUtil<Int64>.createIntegerSupplier())
            .edgeSupplier(SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER)
            .buildGraph()

        let edges: Array<Array<Int64>> = [[0, 1], [0, 3], [1, 2], [1, 4], [2, 3], [2, 4], [3, 4], [3, 5], [4, 5]]
        TestUtil.constructGraph(graph, edges)

        let linkPrediction: AdamicAdarIndexLinkPrediction<Int64, DefaultEdge<String>> = AdamicAdarIndexLinkPrediction<Int64, DefaultEdge<String>>(
            graph)
        let queries: ArrayList<(Int64, Int64)> = ArrayList<(Int64, Int64)>()

        for (u in graph.vertexSet()) {
            for (v in graph.vertexSet()) {
                if (u >= v || graph.containsEdge(u, v)) {
                    continue
                }
                queries.append((u, v))
            }
        }

        let predictions: ArrayList<(Int64, Int64, Float64)> = linkPrediction.predict(queries)

        let scores: Array<Float64> = collectArray((predictions |> map {p => p[2]}))

        let expected: Array<Float64> = [1.631586747071319, 1.631586747071319, 0.7213475204444817, 3.074281787960283,
            0.7213475204444817, 1.4426950408889634]

        @Expect(expected, scores)
    }

    @TestCase
    public func testInvalidPrediction(): Unit {
        let graph: Graph<Int64, DefaultEdge<String>> = GraphTypeBuilder<Int64, DefaultEdge<String>>
            .unDirected<Int64, DefaultEdge<String>>()
            .weighted(false)
            .vertexSupplier(SupplierUtil<Int64>.createIntegerSupplier())
            .edgeSupplier(SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER)
            .buildGraph()

        let edges: Array<Array<Int64>> = [[0, 2], [1, 2]]
        TestUtil.constructGraph(graph, edges)

        let linkPrediction: AdamicAdarIndexLinkPrediction<Int64, DefaultEdge<String>> = AdamicAdarIndexLinkPrediction<Int64, DefaultEdge<String>>(
            graph)

        linkPrediction.predict(0, 1)

        @AssertThrows(throw Exception("Degree of vertex is less than 2"))
    }
}
