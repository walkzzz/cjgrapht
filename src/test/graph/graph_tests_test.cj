package cjgrapht.test.graph

import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.graph.*
import std.collection.*

@Test
public class GraphTestsTest {
    private let v1: String = "v1"
    private let v2: String = "v2"
    private let v3: String = "v3"

    @TestCase
    public func testIsEmpty(): Unit {
        let g: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(GraphTests.isEmpty(g))
        g.addVertex(v1)
        @Expect(GraphTests.isEmpty(g))
        g.addVertex(v2)
        @Expect(GraphTests.isEmpty(g))
        let e: ?DefaultEdge<String> = g.addEdge(v1, v2)
        @Expect(!GraphTests.isEmpty(g))
        g.removeEdge(e.getOrThrow())
        @Expect(GraphTests.isEmpty(g))
    }

    @TestCase
    public func testIsSimple(): Unit {
        let g1: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(GraphTests.isSimple(g1))

        let g2: Graph<String, DefaultEdge<String>> = SimpleGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(GraphTests.isSimple(g2))

        let g3: Graph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(GraphTests.isSimple(g3))

        Graphs.addAllVertices(g3, ArrayList<String>(v1, v2))
        g3.addEdge(v2, v1)
        g3.addEdge(v1, v2)
        @Expect(GraphTests.isSimple(g3))
        let g3e11: ?DefaultEdge<String> = g3.addEdge(v1, v1)
        @Expect(!GraphTests.isSimple(g3))
        g3.removeEdge(g3e11.getOrThrow())
        @Expect(GraphTests.isSimple(g3))
        g3.addEdge(v2, v1)
        @Expect(!GraphTests.isSimple(g3))

        let g4: Graph<String, DefaultEdge<String>> = Pseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        Graphs.addAllVertices(g4, ArrayList<String>(v1, v2))
        @Expect(GraphTests.isSimple(g4))
        let g4e12: ?DefaultEdge<String> = g4.addEdge(v1, v2)
        g4.addEdge(v2, v1)
        @Expect(!GraphTests.isSimple(g4))
        g4.removeEdge(g4e12.getOrThrow())
        @Expect(GraphTests.isSimple(g4))
        g4.addEdge(v1, v1)
        @Expect(!GraphTests.isSimple(g4))
    }

    @TestCase
    public func testHasSelfLoops(): Unit {
        let g1: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(!GraphTests.hasSelfLoops(g1))

        let g2: Graph<String, DefaultEdge<String>> = SimpleGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(!GraphTests.hasSelfLoops(g2))

        let g3: Graph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(!GraphTests.hasSelfLoops(g3))
        Graphs.addAllVertices(g3, ArrayList(v1, v2))
        g3.addEdge(v1, v2)
        g3.addEdge(v2, v1)
        @Expect(!GraphTests.hasSelfLoops(g3))
        g3.addEdge(v2, v2)
        @Expect(GraphTests.hasSelfLoops(g3))

        let g4: Graph<String, DefaultEdge<String>> = Pseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        Graphs.addAllVertices(g4, ArrayList<String>(v1, v2))
        @Expect(!GraphTests.hasSelfLoops(g4))
        let g4e12: ?DefaultEdge<String> = g4.addEdge(v1, v2)
        g4.addEdge(v2, v1)
        @Expect(!GraphTests.hasSelfLoops(g4))
        g4.removeEdge(g4e12.getOrThrow())
        @Expect(!GraphTests.hasSelfLoops(g4))
        g4.addEdge(v1, v1)
        @Expect(GraphTests.hasSelfLoops(g4))
    }

    @TestCase
    public func testHasMultipleEdges(): Unit {
        let g1: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(!GraphTests.hasMultipleEdges(g1))

        let g2: Graph<String, DefaultEdge<String>> = SimpleGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(!GraphTests.hasMultipleEdges(g2))

        let g3: Graph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(!GraphTests.hasMultipleEdges(g3))
        Graphs.addAllVertices(g3, ArrayList(v1, v2))
        g3.addEdge(v1, v2)
        g3.addEdge(v2, v1)
        g3.addEdge(v1, v1)
        @Expect(!GraphTests.hasMultipleEdges(g3))
        g3.addEdge(v2, v2)
        @Expect(!GraphTests.hasMultipleEdges(g3))
        g3.addEdge(v2, v1)
        @Expect(GraphTests.hasMultipleEdges(g3))

        let g4: Graph<String, DefaultEdge<String>> = Pseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        Graphs.addAllVertices(g4, ArrayList<String>(v1, v2))
        g4.addEdge(v2, v1)
        g4.addEdge(v1, v1)
        @Expect(!GraphTests.hasMultipleEdges(g4))
        g4.addEdge(v2, v1)
        @Expect(GraphTests.hasMultipleEdges(g4))

        let g5: Graph<String, DefaultEdge<String>> = Pseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        Graphs.addAllVertices(g5, ArrayList<String>(v1, v2))
        g5.addEdge(v2, v1)
        g5.addEdge(v1, v1)
        @Expect(!GraphTests.hasMultipleEdges(g5))
        g5.addEdge(v1, v1)
        @Expect(GraphTests.hasMultipleEdges(g5))
    }

    @TestCase
    public func testIsCompleteDirected(): Unit {
        let g: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(GraphTests.isComplete(g))

        g.addVertex(v1)
        @Expect(GraphTests.isComplete(g)) // true, 只有一个顶点
        g.addVertex(v2)
        @Expect(!GraphTests.isComplete(g)) // false, 两个顶点时应有 2*(2-1)=2 条边
        g.addEdge(v1, v2)
        @Expect(!GraphTests.isComplete(g)) // false, 当前边数为1，不等于2
        g.addEdge(v2, v1)
        @Expect(GraphTests.isComplete(g)) // true, 边数为2，符合完全图
        g.addVertex(v3)
        @Expect(!GraphTests.isComplete(g)) // false, 3个顶点应有 3*(3-1)=6 条边
        g.addEdge(v1, v3)
        @Expect(!GraphTests.isComplete(g)) // false, 边数不足6
        g.addEdge(v3, v1)
        @Expect(!GraphTests.isComplete(g)) // false
        g.addEdge(v2, v3)
        @Expect(!GraphTests.isComplete(g)) // false
        g.addEdge(v3, v2)
        @Expect(GraphTests.isComplete(g)) // true, 边数达到6，满足完全图要求

        // check loops
        let g1: Graph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(GraphTests.isComplete(g1))
        g1.addVertex(v1)
        @Expect(GraphTests.isComplete(g1))
        g1.addVertex(v2)
        @Expect(!GraphTests.isComplete(g1))
        g1.addEdge(v1, v1)
        g1.addEdge(v2, v2)
        @Expect(!GraphTests.isComplete(g1))

        // check multiple edges
        let g2: Graph<String, DefaultEdge<String>> = DirectedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(GraphTests.isComplete(g2))
        Graphs.addAllVertices(g2, ArrayList(v1, v2, v3))
        @Expect(!GraphTests.isComplete(g2))
        g2.addEdge(v1, v2)
        g2.addEdge(v1, v3)
        g2.addEdge(v2, v3)
        g2.addEdge(v1, v1)
        g2.addEdge(v2, v2)
        g2.addEdge(v3, v3)
        @Expect(!GraphTests.isComplete(g2))
    }

    @TestCase
    public func testMultiplyExact(): Unit {
        let a = 20
        let b = 20
        let product = GraphTests<String, String>.multiplyExact(a, b)
        @Expect(product,400)

        let c = 9223372036854775807
        let d = 2
        let _ = @ExpectThrows(GraphTests<String,String>.multiplyExact(c,d))
    }

    @TestCase
    public func testIsCompleteUndirected(): Unit {
        let g: Graph<String, DefaultEdge<String>> = SimpleGraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()});
        @Expect(GraphTests.isComplete(g))

        g.addVertex(v1)
        @Expect(GraphTests.isComplete(g)) // true, 只有一个顶点
        g.addVertex(v2)
        @Expect(!GraphTests.isComplete(g)) // false, 两个顶点时应有 2*(2-1)=2 条边
        g.addEdge(v1, v2)
        @Expect(GraphTests.isComplete(g)) // true, 边数为1，符合完全图
        g.addVertex(v3)
        @Expect(!GraphTests.isComplete(g)) // false, 3个顶点应有 3*(3-1)=6 条边
        g.addEdge(v1, v3)
        @Expect(!GraphTests.isComplete(g)) // false, 边数不足6
        g.addEdge(v2, v3)
        @Expect(GraphTests.isComplete(g)) // true, 边数达到6，满足完全图要求

        // check loops
        let g1: Graph<String, DefaultEdge<String>> = Pseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()});
        @Expect(GraphTests.isComplete(g1))
        g1.addVertex(v1)
        @Expect(GraphTests.isComplete(g1))
        g1.addVertex(v2)
        @Expect(!GraphTests.isComplete(g1))
        g1.addEdge(v1, v1)
        @Expect(!GraphTests.isComplete(g1))

        // check multiple edges
        let g2: Graph<String, DefaultEdge<String>> = Pseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        @Expect(GraphTests.isComplete(g2))
        g2.addVertex(v1)
        @Expect(GraphTests.isComplete(g2))
        g2.addVertex(v2)
        @Expect(!GraphTests.isComplete(g2))
        g2.addEdge(v1, v2)
        @Expect(GraphTests.isComplete(g2))
        g2.addEdge(v1, v2)
        @Expect(!GraphTests.isComplete(g2))
        g2.addVertex(v3)
        g2.addEdge(v1, v3)
        @Expect(!GraphTests.isComplete(g2))
    }

    //TODO 测试testRequireUndirected、testRequireWeighted
}
