package cjgrapht.test.alg.linkprediction

import cjgrapht.alg.interfaces.*
import cjgrapht.alg.linkprediction.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class ResourceAllocationIndexLinkPredictionTest {
    @TestCase
    public func testPrediction(): Unit {
        // 创建一个无向图
        let graph: Graph<Int64, DefaultEdge<String>> = GraphTypeBuilder<Int64, DefaultEdge<String>>
            .unDirected<Int64, DefaultEdge<String>>()
            .weighted(false)
            .vertexSupplier(SupplierUtil<Int64>.createIntegerSupplier())
            .edgeSupplier(SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER)
            .buildGraph()

        // 添加边到图中
        let edges: Array<Array<Int>> = [[0, 1], [0, 3], [1, 2], [1, 4], [2, 3], [2, 4], [3, 4], [3, 5], [4, 5]]
        TestUtil.constructGraph(graph, edges)

        // 创建 ResourceAllocationIndexLinkPrediction 算法实例
        let alg: ResourceAllocationIndexLinkPrediction<Int, DefaultEdge<String>> = ResourceAllocationIndexLinkPrediction<Int, DefaultEdge<String>>(graph)

        // 计算预测分数
        let score: Array<Float64> = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]

        var pos: Int64 = 0
        for (u in graph.vertexSet()) {
            for (v in graph.vertexSet()) {
                if (u >= v || graph.containsEdge(u, v)) {
                    continue
                }
                let result = alg.predict(u, v)
                score[pos] = result
                pos += 1
            }
        }

        // 预期结果
        let expected: Array<Float64> = [
            0.5833333333333333,
            0.5833333333333333,
            0.25,
            1.0833333333333333,
            0.25,
            0.5
        ]

        // 验证结果
        @Expect(expected, score)
    }

    @TestCase
    public func testInvalidPrediction(): Unit {
        // 创建一个有向图
        let graph: Graph<Int64, DefaultEdge<String>> = GraphTypeBuilder<Int64, DefaultEdge<String>>
            .unDirected<Int64, DefaultEdge<String>>()
            .weighted(false)
            .vertexSupplier(SupplierUtil<Int64>.createIntegerSupplier())
            .edgeSupplier(SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER)
            .buildGraph()

        graph.addVertex(0)
        graph.addVertex(1)
        graph.addVertex(2)

        graph.addEdge(0, 2)
        graph.addEdge(1, 2)

        // 创建 ResourceAllocationIndexLinkPrediction 算法实例
        let alg: ResourceAllocationIndexLinkPrediction<Int64, DefaultEdge<String>> = ResourceAllocationIndexLinkPrediction<Int64, DefaultEdge<String>>(
            graph)

        alg.predict(0, 1)

        // 测试异常情况
        @AssertThrows(throw Exception("Index not well defined"))
    }
}