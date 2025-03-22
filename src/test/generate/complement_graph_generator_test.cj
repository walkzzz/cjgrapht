package cjgrapht.test.generate

import cjgrapht.generate.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class ComplementGraphGeneratorTest {
    @TestCase
    public func testEmptyGraph(): Unit {
        // Complement of a graph without edges is the complete graph
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()})

        Graphs.addAllVertices(g, ArrayList<Int>([0, 1, 2, 3]))

        let cgg = ComplementGraphGenerator<Int, DefaultEdge<String>>(g)
        let target: Graph<Int, DefaultEdge<String>> = SimpleWeightedGraph<Int, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        cgg.generateGraph(target)

        @Expect(GraphTests.isComplete(target))

        // complement of a complement graph is the original graph
        let cgg2 = ComplementGraphGenerator<Int, DefaultEdge<String>>(target)
        let target2: Graph<Int, DefaultEdge<String>> = SimpleWeightedGraph<Int, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        cgg2.generateGraph(target2)

        @Expect(target2.edgeSet().isEmpty())
        @Expect(judgeSet(target2.vertexSet(),g.vertexSet()))
    }

    @TestCase
    public func testUndirectedGraph(): Unit {
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()})

        Graphs.addAllVertices(g, ArrayList<Int>([0, 1, 2, 3]))
        g.addEdge(0, 1)
        g.addEdge(1, 2)
        g.addEdge(0, 2)

        let cgg = ComplementGraphGenerator<Int, DefaultEdge<String>>(g)
        let target: Graph<Int, DefaultEdge<String>> = SimpleWeightedGraph<Int, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        cgg.generateGraph(target)

        let expectSet = HashSet<Int>([0, 1, 2, 3])
        @Expect(judgeSet(target.vertexSet(),expectSet))
        @Expect(3 == target.edgeSet().size)
        @Expect(target.containsEdge(0, 3))
        @Expect(target.containsEdge(2, 3))
        @Expect(target.containsEdge(1, 3))
    }

    @TestCase
    public func testDirectedGraph(): Unit {
        let g: Graph<Int, DefaultEdge<String>> = SimpleDirectedGraph<Int, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        Graphs.addAllVertices(g, ArrayList<Int>([0, 1, 2]))
        g.addEdge(0, 1)
        g.addEdge(1, 2)
        g.addEdge(0, 2)

        let cgg = ComplementGraphGenerator<Int, DefaultEdge<String>>(g)
        let target: Graph<Int, DefaultEdge<String>> = SimpleWeightedGraph<Int, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        cgg.generateGraph(target)

        let expectSet = HashSet<Int>([0, 1, 2])
        @Expect(judgeSet(target.vertexSet(),expectSet))
        @Expect(3 == target.edgeSet().size)
        @Expect(target.containsEdge(1, 0))
        @Expect(target.containsEdge(2, 1))
        @Expect(target.containsEdge(2, 0))
    }

    @TestCase
    public func testGraphWithSelfLoops(): Unit {
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()})

        Graphs.addAllVertices(g, ArrayList<Int>([0, 1, 2]))
        g.addEdge(0, 1)
        g.addEdge(1, 2)
        g.addEdge(0, 2)

        let cgg = ComplementGraphGenerator<Int, DefaultEdge<String>>(g, true)
        let target: Graph<Int, DefaultEdge<String>> = Pseudograph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()})
        cgg.generateGraph(target)

        let expectSet = HashSet<Int>([0, 1, 2])
        @Expect(judgeSet(target.vertexSet(),expectSet))
        @Expect(3 == target.edgeSet().size)

        for (v in target.vertexSet()) {
            @Expect(target.containsEdge(v, v))
        }
    }

    @TestCase
    public func testJudgeSet(): Unit {
        let expectSet = HashSet<Int>([0, 1, 2])
        let actualSet = HashSet<Int>([0, 1, 2])
        @Expect(judgeSet(actualSet,expectSet))

        let wrongSet = HashSet<Int>([0, 1, 2, 3, 4])
        @Expect(!judgeSet(wrongSet,expectSet))
    }

    private func judgeSet(actualSet: Set<Int>, expectSet: Set<Int>): Bool {
        let actual = HashSet<Int>()
        for (i in actualSet) {
            actual.put(i)
        }

        let expect = HashSet<Int>()
        for (j in expectSet) {
            expect.put(j)
        }

        return actual == expect
    }
}
