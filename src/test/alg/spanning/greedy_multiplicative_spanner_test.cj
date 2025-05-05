package cjgrapht.test.alg.spanning

import cjgrapht.alg.spanning.*
import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class GreedyMultiplicativeSpannerTest {
    // 初始化
    private static let V0: String = "v0"
    private static let V1: String = "v1"
    private static let V2: String = "v2"
    private static let V3: String = "v3"
    private static let V4: String = "v4"
    private static let V5: String = "v5"
    private static let V6: String = "v6"
    private static let V7: String = "v7"
    private static let V8: String = "v8"
    private static let V9: String = "v9"
    private static let V10: String = "v10"
    private static let V11: String = "v11"
    private static let V12: String = "v12"
    private static let V13: String = "v13"
    private static let V14: String = "v14"
    private static let V15: String = "v15"

    // 构建图
    public func createGraph1(g: Graph<String, DefaultEdge<String>>) {
        g.addVertex(V0)
        g.addVertex(V1)
        g.addVertex(V2)
        g.addVertex(V3)
        g.addVertex(V4)
        g.addVertex(V5)
        g.addVertex(V6)
        g.addVertex(V7)

        g.addEdge(V0, V1)
        g.addEdge(V1, V2)
        g.addEdge(V0, V5)
        g.addEdge(V1, V5)
        g.addEdge(V1, V4)
        g.addEdge(V2, V4)
        g.addEdge(V2, V3)
        g.addEdge(V5, V4)
        g.addEdge(V4, V3)
        g.addEdge(V5, V6)
        g.addEdge(V4, V6)
        g.addEdge(V3, V6)
        g.addEdge(V3, V7)
        g.addEdge(V6, V7)
    }

    public func createGraph2(g: Graph<String, DefaultEdge<String>>) {
        g.addVertex(V0)
        g.addVertex(V1)
        g.addVertex(V2)
        g.addVertex(V3)
        g.addVertex(V4)
        g.addVertex(V5)
        g.addVertex(V6)
        g.addVertex(V7)
        g.addVertex(V8)
        g.addVertex(V9)
        g.addVertex(V10)
        g.addVertex(V11)
        g.addVertex(V12)
        g.addVertex(V13)
        g.addVertex(V14)
        g.addVertex(V15)

        g.addEdge(V0, V1)
        g.addEdge(V0, V3)
        g.addEdge(V0, V2)
        g.addEdge(V1, V3)
        g.addEdge(V1, V2)
        g.addEdge(V3, V2)
        g.addEdge(V3, V4)
        g.addEdge(V2, V5)
        g.addEdge(V4, V5)
        g.addEdge(V4, V6)
        g.addEdge(V5, V7)
        g.addEdge(V6, V7)

        g.addEdge(V8, V9)
        g.addEdge(V8, V10)
        g.addEdge(V8, V11)
        g.addEdge(V9, V10)
        g.addEdge(V9, V11)
        g.addEdge(V10, V11)
        g.addEdge(V10, V12)
        g.addEdge(V11, V13)
        g.addEdge(V12, V14)
        g.addEdge(V13, V15)
    }

    public func createGraph3(g: Graph<String, DefaultWeightedEdge<String>>) {
        g.addVertex(V0)
        g.addVertex(V1)
        g.addVertex(V2)
        g.addVertex(V3)
        g.addVertex(V4)
        g.addVertex(V5)
        g.addVertex(V6)
        g.addVertex(V7)

        g.setEdgeWeight(g.addEdge(V0, V1).getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge(V1, V2).getOrThrow(), 15.0)
        g.setEdgeWeight(g.addEdge(V0, V5).getOrThrow(), 5.0)
        g.setEdgeWeight(g.addEdge(V1, V5).getOrThrow(), 20.0)
        g.setEdgeWeight(g.addEdge(V1, V4).getOrThrow(), 100.0)
        g.setEdgeWeight(g.addEdge(V2, V4).getOrThrow(), 5.0)
        g.setEdgeWeight(g.addEdge(V2, V3).getOrThrow(), 10.0)
        g.setEdgeWeight(g.addEdge(V5, V4).getOrThrow(), 1.0)
        g.setEdgeWeight(g.addEdge(V4, V3).getOrThrow(), 100.0)
        g.setEdgeWeight(g.addEdge(V5, V6).getOrThrow(), 10.0)
        g.setEdgeWeight(g.addEdge(V4, V6).getOrThrow(), 20.0)
        g.setEdgeWeight(g.addEdge(V3, V6).getOrThrow(), 100.0)
        g.setEdgeWeight(g.addEdge(V3, V7).getOrThrow(), 1000.0)
        g.setEdgeWeight(g.addEdge(V6, V7).getOrThrow(), 5.0)
    }

    private func runTest(g: Graph<String, DefaultEdge<String>>, k: Int64, correct: Set<DefaultEdge<String>>) {
        let result: Spanner<DefaultEdge<String>> = GreedyMultiplicativeSpanner(g, k).getSpanner()

        @Expect(correct.size, result.size)
        for (e in correct) {
            @Expect(result.contains(e),true)
        }
    }

    private func runTest2(g: Graph<String, DefaultWeightedEdge<String>>, k: Int64,
        correct: Set<DefaultWeightedEdge<String>>) {
        let result: Spanner<DefaultWeightedEdge<String>> = GreedyMultiplicativeSpanner(g, k).getSpanner()

        @Expect(correct.size, result.size)
        for (e in correct) {
            @Expect(result.contains(e),true)
        }
    }

    @TestCase
    public func testGraph1() {
        let g: Graph<String, DefaultEdge<String>> = Pseudograph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})
        createGraph1(g)

        // 测试 k = 2
        let spanner3: Set<DefaultEdge<String>> = HashSet<DefaultEdge<String>>()
        spanner3.put(g.getEdge(V0, V1).getOrThrow())
        spanner3.put(g.getEdge(V1, V2).getOrThrow())
        spanner3.put(g.getEdge(V0, V5).getOrThrow())
        spanner3.put(g.getEdge(V1, V4).getOrThrow())
        spanner3.put(g.getEdge(V2, V3).getOrThrow())
        spanner3.put(g.getEdge(V5, V6).getOrThrow())
        spanner3.put(g.getEdge(V4, V6).getOrThrow())
        spanner3.put(g.getEdge(V3, V6).getOrThrow())
        spanner3.put(g.getEdge(V3, V7).getOrThrow())

        runTest(g, 2, spanner3)

        // 测试 k = 3
        let spanner5: Set<DefaultEdge<String>> = HashSet<DefaultEdge<String>>()
        spanner5.put(g.getEdge(V0, V1).getOrThrow())
        spanner5.put(g.getEdge(V1, V2).getOrThrow())
        spanner5.put(g.getEdge(V0, V5).getOrThrow())
        spanner5.put(g.getEdge(V1, V4).getOrThrow())
        spanner5.put(g.getEdge(V2, V3).getOrThrow())
        spanner5.put(g.getEdge(V5, V6).getOrThrow())
        spanner5.put(g.getEdge(V3, V7).getOrThrow())
        spanner5.put(g.getEdge(V6, V7).getOrThrow())

        runTest(g, 3, spanner5)

        // 测试 k = 4
        let spanner7: Set<DefaultEdge<String>> = HashSet<DefaultEdge<String>>()
        spanner7.put(g.getEdge(V0, V1).getOrThrow())
        spanner7.put(g.getEdge(V1, V2).getOrThrow())
        spanner7.put(g.getEdge(V0, V5).getOrThrow())
        spanner7.put(g.getEdge(V1, V4).getOrThrow())
        spanner7.put(g.getEdge(V2, V3).getOrThrow())
        spanner7.put(g.getEdge(V5, V6).getOrThrow())
        spanner7.put(g.getEdge(V3, V7).getOrThrow())

        runTest(g, 4, spanner7);

        runTest(g, 100, spanner7);
    }

    @TestCase
    public func testGraph1WithLoops() {
        let g: Graph<String, DefaultEdge<String>> = Pseudograph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})
        createGraph1(g)

        g.addEdge(V0, V0)
        g.addEdge(V1, V1)
        g.addEdge(V2, V2)

        // 测试 k = 2
        let spanner3: Set<DefaultEdge<String>> = HashSet<DefaultEdge<String>>()
        spanner3.put(g.getEdge(V0, V1).getOrThrow())
        spanner3.put(g.getEdge(V1, V2).getOrThrow())
        spanner3.put(g.getEdge(V0, V5).getOrThrow())
        spanner3.put(g.getEdge(V1, V4).getOrThrow())
        spanner3.put(g.getEdge(V2, V3).getOrThrow())
        spanner3.put(g.getEdge(V5, V6).getOrThrow())
        spanner3.put(g.getEdge(V4, V6).getOrThrow())
        spanner3.put(g.getEdge(V3, V6).getOrThrow())
        spanner3.put(g.getEdge(V3, V7).getOrThrow())

        runTest(g, 2, spanner3);
    }

    @TestCase
    public func testGraph1WithMultipleEdges() {
        let g: Graph<String, DefaultEdge<String>> = Pseudograph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})
        createGraph1(g);

        g.addEdge(V0, V1);
        g.addEdge(V1, V2);
        g.addEdge(V0, V5);

        // 测试 k = 2
        let spanner3: Set<DefaultEdge<String>> = HashSet<DefaultEdge<String>>()
        spanner3.put(g.getEdge(V0, V1).getOrThrow())
        spanner3.put(g.getEdge(V1, V2).getOrThrow())
        spanner3.put(g.getEdge(V0, V5).getOrThrow())
        spanner3.put(g.getEdge(V1, V4).getOrThrow())
        spanner3.put(g.getEdge(V2, V3).getOrThrow())
        spanner3.put(g.getEdge(V5, V6).getOrThrow())
        spanner3.put(g.getEdge(V4, V6).getOrThrow())
        spanner3.put(g.getEdge(V3, V6).getOrThrow())
        spanner3.put(g.getEdge(V3, V7).getOrThrow())

        runTest(g, 2, spanner3);
    }

    @TestCase
    public func testGraph2() {
        let g: Graph<String, DefaultEdge<String>> = Pseudograph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})

        createGraph2(g)

        // 测试 k = 2
        let spanner3: Set<DefaultEdge<String>> = HashSet<DefaultEdge<String>>()
        spanner3.put(g.getEdge(V0, V1).getOrThrow())
        spanner3.put(g.getEdge(V0, V3).getOrThrow());
        spanner3.put(g.getEdge(V0, V2).getOrThrow());
        spanner3.put(g.getEdge(V3, V4).getOrThrow());
        spanner3.put(g.getEdge(V2, V5).getOrThrow());
        spanner3.put(g.getEdge(V4, V5).getOrThrow());
        spanner3.put(g.getEdge(V4, V6).getOrThrow());
        spanner3.put(g.getEdge(V5, V7).getOrThrow());
        spanner3.put(g.getEdge(V8, V9).getOrThrow());
        spanner3.put(g.getEdge(V8, V10).getOrThrow());
        spanner3.put(g.getEdge(V8, V11).getOrThrow());
        spanner3.put(g.getEdge(V10, V12).getOrThrow());
        spanner3.put(g.getEdge(V11, V13).getOrThrow());
        spanner3.put(g.getEdge(V12, V14).getOrThrow());
        spanner3.put(g.getEdge(V13, V15).getOrThrow());

        runTest(g, 2, spanner3);

        // 测试 k = 3
        let spanner5: Set<DefaultEdge<String>> = HashSet<DefaultEdge<String>>()
        spanner5.put(g.getEdge(V0, V1).getOrThrow());
        spanner5.put(g.getEdge(V0, V3).getOrThrow());
        spanner5.put(g.getEdge(V0, V2).getOrThrow());
        spanner5.put(g.getEdge(V3, V4).getOrThrow());
        spanner5.put(g.getEdge(V2, V5).getOrThrow());
        spanner5.put(g.getEdge(V4, V6).getOrThrow());
        spanner5.put(g.getEdge(V5, V7).getOrThrow());
        spanner5.put(g.getEdge(V6, V7).getOrThrow());
        spanner5.put(g.getEdge(V8, V9).getOrThrow());
        spanner5.put(g.getEdge(V8, V10).getOrThrow());
        spanner5.put(g.getEdge(V8, V11).getOrThrow());
        spanner5.put(g.getEdge(V10, V12).getOrThrow());
        spanner5.put(g.getEdge(V11, V13).getOrThrow());
        spanner5.put(g.getEdge(V12, V14).getOrThrow());
        spanner5.put(g.getEdge(V13, V15).getOrThrow());

        runTest(g, 3, spanner5);

        // 测试 k = 4
        let spanner7: Set<DefaultEdge<String>> = HashSet<DefaultEdge<String>>();
        spanner7.put(g.getEdge(V0, V1).getOrThrow());
        spanner7.put(g.getEdge(V0, V3).getOrThrow());
        spanner7.put(g.getEdge(V0, V2).getOrThrow());
        spanner7.put(g.getEdge(V3, V4).getOrThrow());
        spanner7.put(g.getEdge(V2, V5).getOrThrow());
        spanner7.put(g.getEdge(V4, V6).getOrThrow());
        spanner7.put(g.getEdge(V5, V7).getOrThrow());
        spanner7.put(g.getEdge(V8, V9).getOrThrow());
        spanner7.put(g.getEdge(V8, V10).getOrThrow());
        spanner7.put(g.getEdge(V8, V11).getOrThrow());
        spanner7.put(g.getEdge(V10, V12).getOrThrow());
        spanner7.put(g.getEdge(V11, V13).getOrThrow());
        spanner7.put(g.getEdge(V12, V14).getOrThrow());
        spanner7.put(g.getEdge(V13, V15).getOrThrow());

        runTest(g, 4, spanner7);

        runTest(g, 100, spanner7);
    }

    @TestCase
    public func testGraph3() {
        let g: Graph<String, DefaultWeightedEdge<String>> = WeightedPseudograph<String, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        createGraph3(g);

        // 测试 k = 2
        let spanner3: Set<DefaultWeightedEdge<String>> = HashSet<DefaultWeightedEdge<String>>()
        spanner3.put(g.getEdge(V5, V4).getOrThrow());
        spanner3.put(g.getEdge(V0, V1).getOrThrow());
        spanner3.put(g.getEdge(V0, V5).getOrThrow());
        spanner3.put(g.getEdge(V2, V4).getOrThrow());
        spanner3.put(g.getEdge(V2, V3).getOrThrow());
        spanner3.put(g.getEdge(V5, V6).getOrThrow());
        spanner3.put(g.getEdge(V6, V7).getOrThrow());

        runTest2(g, 2, spanner3);

        // 计算最小生成树
        runTest2(g, Int64.Max, spanner3);
    }

    @TestCase
    public func testNegativeWeightsGraph() {
        let g: WeightedPseudograph<String, DefaultWeightedEdge<String>> = WeightedPseudograph<String, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        g.addVertex(V0);
        g.addVertex(V1);
        g.addVertex(V2);

        g.setEdgeWeight(g.addEdge(V0, V1).getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge(V1, V2).getOrThrow(), -1.0);
        g.setEdgeWeight(g.addEdge(V2, V0).getOrThrow(), 1.0);

        @AssertThrows(GreedyMultiplicativeSpanner(g, 2).getSpanner())
    }
}
