package cjgrapht.test.alg.linkprediction

import cjgrapht.alg.interfaces.*
import cjgrapht.alg.linkprediction.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class HubDepressedIndexLinkPredictionTest {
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

        // 创建 HubDepressedIndexLinkPrediction 算法实例
        let alg: HubDepressedIndexLinkPrediction<Int, DefaultEdge<String>> = HubDepressedIndexLinkPrediction<Int, DefaultEdge<String>>(
            graph)

        // 计算预测分数
        let scores: Array<Float64> = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
        var pos: Int = 0

        for (u in graph.vertexSet()) {
            for (v in graph.vertexSet()) {
                if (u >= v || graph.containsEdge(u, v)) {
                    continue
                }
                let score: Float64 = alg.predict(u, v)
                scores[pos] = score
                pos += 1
            }
        }

        // 预期结果
        let expected: Array<Float64> = [
            0.6666666666666666,
            0.5,
            0.5,
            0.75,
            0.3333333333333333,
            0.6666666666666666
        ]

        // 验证结果
        @Expect(expected, scores)
    }
}
