package cjgrapht.test.alg.matching

import cjgrapht.alg.interfaces.*
import cjgrapht.alg.matching.*
import cjgrapht.graph.*
import cjgrapht.generate.*
import std.collection.*
import std.random.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class HopcroftKarpMaximumCardinalityBipartiteMatchingTest {
    public func getMatchingAlgorithm(graph: Graph<Int64, DefaultEdge<Int64>>, partition1: Set<Int64>,
        partition2: Set<Int64>): MatchingAlgorithm<Int64, DefaultEdge<Int64>> {
        return HopcroftKarpMaximumCardinalityBipartiteMatching<Int64, DefaultEdge<Int64>>(graph, partition1, partition2)
    }

    @TestCase
    public func testBipartiteMatching1() {
        let graph = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()});
        let partition1 = [0, 1, 2, 3]
        let partition2 = [4, 5, 6, 7]
        Graphs.addAllVertices(graph, partition1)
        Graphs.addAllVertices(graph, partition2)

        let e02 = graph.addEdge(partition1[0], partition2[2]).getOrThrow()
        let e11 = graph.addEdge(partition1[1], partition2[1]).getOrThrow()
        let e20 = graph.addEdge(partition1[2], partition2[0]).getOrThrow()

        let bm = getMatchingAlgorithm(graph, HashSet<Int64>(partition1), HashSet<Int64>(partition2))
        let l1 = [e11, e02, e20]
        let matching = HashSet<DefaultEdge<Int64>>(l1)
        let bmMatching = bm.getMatching()
        @Expect(3, bmMatching.getEdges().size)
        @Expect(isSetEqual(matching, bmMatching.getEdges()))
    }

    @TestCase
    public func testBipartiteMatching2() {
        let graph = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()});
        let partition1 = [0, 1, 2, 3, 4, 5]
        let partition2 = [6, 7, 8, 9, 10, 11]
        Graphs.addAllVertices(graph, partition1)
        Graphs.addAllVertices(graph, partition2)

        let e00 = graph.addEdge(partition1[0], partition2[0]).getOrThrow()
        let e13 = graph.addEdge(partition1[1], partition2[3]).getOrThrow()
        let e21 = graph.addEdge(partition1[2], partition2[1]).getOrThrow()
        let e34 = graph.addEdge(partition1[3], partition2[4]).getOrThrow()
        let e42 = graph.addEdge(partition1[4], partition2[2]).getOrThrow()
        let e55 = graph.addEdge(partition1[5], partition2[5]).getOrThrow()

        let bm = getMatchingAlgorithm(graph, HashSet<Int64>(partition1), HashSet<Int64>(partition2))
        let bmMatching = bm.getMatching()
        @Expect(6, bmMatching.getEdges().size)
        let l1 = [e21, e13, e00, e42, e34, e55]
        let matching = HashSet<DefaultEdge<Int64>>(l1)
        @Expect(isSetEqual(matching, bmMatching.getEdges()))
    }

    @TestCase
    public func testEmptyMatching() {
        let graph = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()});
        let partition1 = [0]
        let partition2 = [1]
        Graphs.addAllVertices(graph, partition1)
        Graphs.addAllVertices(graph, partition2)
        let bm = getMatchingAlgorithm(graph, HashSet<Int64>(partition1), HashSet<Int64>(partition2))
        let bmMatching = bm.getMatching()
        @Expect(bmMatching.getEdges().isEmpty())
    }

    @TestCase
    public func testGraph1() {
        let graph = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()});
        let partition1 = [0, 1, 2, 3, 4, 5, 6]
        let partition2 = [7, 8, 9]
        Graphs.addAllVertices(graph, partition1)
        Graphs.addAllVertices(graph, partition2)
        let edges = [[5, 8], [4, 9], [2, 7], [6, 9], [1, 9]]
        for (edge in edges) {
            graph.addEdge(edge[0], edge[1])
        }

        let matcher = getMatchingAlgorithm(graph, HashSet<Int64>(partition1), HashSet<Int64>(partition2))
        let matching = matcher.getMatching()
        @Expect(3, matching.getEdges().size)
    }

    @TestCase
    public func testGraph2() {
        let graph = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()});
        let partition1 = [0, 1, 2, 3, 4, 5, 6]
        let partition2 = [7, 8, 9]
        Graphs.addAllVertices(graph, partition1)
        Graphs.addAllVertices(graph, partition2)
        let edges = [[5, 8], [4, 9], [2, 7], [6, 9], [1, 9], [0, 8], [3, 7], [1, 7]]
        for (edge in edges) {
            graph.addEdge(edge[0], edge[1])
        }

        let matcher = getMatchingAlgorithm(graph, HashSet<Int64>(partition1), HashSet<Int64>(partition2))
        let matching = matcher.getMatching()

        this.verifyMatching(graph, matching, matching.getEdges().size)
    }

    @TestCase
    public func testBipartiteMatchingIssue233() {
        let g = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        Graphs.addAllVertices(g, [0, 1, 2, 3])

        let left = HashSet<Int64>([0, 1])
        let right = HashSet<Int64>([2, 3])

        g.addEdge(0, 2)
        g.addEdge(0, 3)
        g.addEdge(1, 2)

        let m = getMatchingAlgorithm(g, left, right).getMatching()

        @Expect(m.getEdges().contains(g.getEdge(1, 2).getOrThrow()))
        @Expect(m.getEdges().contains(g.getEdge(0, 3).getOrThrow()))
        @Expect(2, m.getEdges().size)
    }

    @TestCase
    public func testPseudoGraph() {
        let graph = Pseudograph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        let partition1 = [0, 1, 2]
        let partition2 = [3, 4, 5]
        Graphs.addAllVertices(graph, partition1)
        Graphs.addAllVertices(graph, partition2)
        let edges = [[0, 3], [1, 4], [2, 5], [0, 3], [0, 0]]
        for (edge in edges) {
            graph.addEdge(edge[0], edge[1])
        }

        let matcher = getMatchingAlgorithm(graph, HashSet<Int64>(partition1), HashSet<Int64>(partition2))
        let matching = matcher.getMatching()

        this.verifyMatching(graph, matching, 3)
    }

    @TestCase
    public func testRandomBipartiteGraphs() {
        let random = Random(1)
        let vertices = 100

        for (_ in 0..100) {
            let edges = random.nextInt64(maxEdges(vertices) / 2)
            let generator = GnmRandomBipartiteGraphGenerator<Int64, DefaultEdge<Int64>>(vertices, vertices / 2, edges, 0
            )
            let graph = SimpleGraph<Int64, DefaultEdge<Int64>>(SupplierUtil<Int64>.createIntegerSupplier(),
                SupplierUtil<Int64>.DEFAULT_EDGE_SUPPLIER, false)
            generator.generateGraph(graph)

            let matcher = getMatchingAlgorithm(graph, generator.getFirstPartition(), generator.getSecondPartition())
            let m = matcher.getMatching()
            this.verifyMatching(graph, m, m.getEdges().size)
        }
    }

    private func verifyMatching<V, E>(g: Graph<V, E>, m: Matching<V, E>, cardinality: Int64) where E <: Equatable<E> & Hashable & ToString,
        V <: Equatable<V> & Hashable & ToString {
        let matched = HashSet<V>()
        var weight = 0.0
        for (e in m.getEdges()) {
            let source = g.getEdgeSource(e)
            let target = g.getEdgeTarget(e)
            if (matched.contains(source)) {
                let _ = @ExpectThrows[Exception](throw Exception("vertex is incident to multiple matches in the matching"))
            }
            matched.put(source)
            if (matched.contains(target)) {
                let _ = @ExpectThrows[Exception](throw Exception("vertex is incident to multiple matches in the matching"))
            }
            matched.put(target)
            weight += g.getEdgeWeight(e)
        }
        @Expect(m.getWeight(), weight)
        @Expect(cardinality, m.getEdges().size)
        @Expect(m.getEdges().size * 2, matched.size) // Ensure that there are no self-loops
    }

    private static func maxEdges(n: Int64): Int64 {
        if (n % 2 == 0) {
            return (n / 2) * (n - 1);
        } else {
            return n * (n - 1) / 2;
        }
    }

    private func isSetEqual<T>(setA: Set<T>, setB: Set<T>): Bool where T <: Equatable<T> {
        if (setA.size != setB.size) {
            return false
        }

        for (element in setA) {
            if (!setB.contains(element)) {
                return false
            }
        }
        return true
    }
}
