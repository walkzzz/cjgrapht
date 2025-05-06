package cjgrapht.test.alg.tour

import cjgrapht.alg.tour.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*
import std.random.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class HeldKarpTSPTest {
    static func directedGraph(): Graph<String, DefaultWeightedEdge<String>> {
        // Solution exists; cost 26

        let g: Graph<String, DefaultWeightedEdge<String>> = SimpleDirectedWeightedGraph<String, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        g.addVertex("0")
        g.addVertex("1")
        g.addVertex("2")
        g.addVertex("3")
        g.addVertex("4")

        g.setEdgeWeight(g.addEdge("0", "1").getOrThrow(), 9.0)
        g.setEdgeWeight(g.addEdge("0", "3").getOrThrow(), 8.0)
        g.setEdgeWeight(g.addEdge("1", "0").getOrThrow(), 7.0)
        g.setEdgeWeight(g.addEdge("1", "2").getOrThrow(), 1.0)
        g.setEdgeWeight(g.addEdge("1", "4").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("2", "0").getOrThrow(), 5.0)
        g.setEdgeWeight(g.addEdge("2", "4").getOrThrow(), 4.0)
        g.setEdgeWeight(g.addEdge("3", "2").getOrThrow(), 6.0)
        g.setEdgeWeight(g.addEdge("4", "3").getOrThrow(), 7.0)
        g.setEdgeWeight(g.addEdge("4", "1").getOrThrow(), 1.0)

        return g
    }

    static func directedGraph2(): Graph<String, DefaultWeightedEdge<String>> {
        // Solution exists; cost 2166782

        let g: Graph<String, DefaultWeightedEdge<String>> = SimpleDirectedWeightedGraph<String, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        g.addVertex("0")
        g.addVertex("1")
        g.addVertex("2")
        g.addVertex("3")

        g.setEdgeWeight(g.addEdge("1", "3").getOrThrow(), 578985.0)
        g.setEdgeWeight(g.addEdge("1", "2").getOrThrow(), 316670.0)
        g.setEdgeWeight(g.addEdge("2", "3").getOrThrow(), 121118.0)
        g.setEdgeWeight(g.addEdge("3", "2").getOrThrow(), 585978.0)
        g.setEdgeWeight(g.addEdge("0", "1").getOrThrow(), 220022.0)
        g.setEdgeWeight(g.addEdge("2", "1").getOrThrow(), 62190.0)
        g.setEdgeWeight(g.addEdge("0", "3").getOrThrow(), 599952.0)
        g.setEdgeWeight(g.addEdge("3", "1").getOrThrow(), 540561.0)
        g.setEdgeWeight(g.addEdge("0", "2").getOrThrow(), 960850.0)
        g.setEdgeWeight(g.addEdge("2", "0").getOrThrow(), 781797.0)

        return g
    }

    static func noSolutionDirectedGraph(): Graph<String, DefaultWeightedEdge<String>> {
        let g: Graph<String, DefaultWeightedEdge<String>> = SimpleDirectedWeightedGraph<String, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        g.addVertex("0")
        g.addVertex("1")
        g.addVertex("2")
        g.addVertex("3")

        g.setEdgeWeight(g.addEdge("2", "1").getOrThrow(), 200526.0)
        g.setEdgeWeight(g.addEdge("1", "3").getOrThrow(), 427820.0)
        g.setEdgeWeight(g.addEdge("3", "1").getOrThrow(), 375699.0)
        g.setEdgeWeight(g.addEdge("3", "2").getOrThrow(), 541104.0)
        g.setEdgeWeight(g.addEdge("0", "2").getOrThrow(), 311063.0)

        return g
    }

    static func noSolutionUndirectedGraph(): Graph<String, DefaultWeightedEdge<String>> {
        let g: Graph<String, DefaultWeightedEdge<String>> = SimpleWeightedGraph<String, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        g.addVertex("0")
        g.addVertex("1")
        g.addVertex("2")
        g.addVertex("3")

        g.setEdgeWeight(g.addEdge("0", "1").getOrThrow(), 1.0)
        g.setEdgeWeight(g.addEdge("0", "2").getOrThrow(), 1.0)
        g.setEdgeWeight(g.addEdge("0", "3").getOrThrow(), 1.0)

        return g
    }

    static func undirectedGraph(): Graph<String, DefaultWeightedEdge<String>> {
        // Solution exists; cost 80

        let g: Graph<String, DefaultWeightedEdge<String>> = SimpleWeightedGraph<String, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        g.addVertex("1")
        g.addVertex("2")
        g.addVertex("3")
        g.addVertex("4")

        g.setEdgeWeight(g.addEdge("1", "2").getOrThrow(), 10.0)
        g.setEdgeWeight(g.addEdge("1", "3").getOrThrow(), 15.0)
        g.setEdgeWeight(g.addEdge("1", "4").getOrThrow(), 20.0)
        g.setEdgeWeight(g.addEdge("2", "3").getOrThrow(), 35.0)
        g.setEdgeWeight(g.addEdge("2", "4").getOrThrow(), 25.0)
        g.setEdgeWeight(g.addEdge("3", "4").getOrThrow(), 30.0)

        return g
    }

    static func symmetric4CitiesGraph(): Graph<String, DefaultWeightedEdge<String>> {
        // Solution exists; cost 97

        let g: Graph<String, DefaultWeightedEdge<String>> = SimpleWeightedGraph<String, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        g.addVertex("A")
        g.addVertex("B")
        g.addVertex("C")
        g.addVertex("D")

        g.setEdgeWeight(g.addEdge("A", "B").getOrThrow(), 20.0)
        g.setEdgeWeight(g.addEdge("A", "C").getOrThrow(), 42.0)
        g.setEdgeWeight(g.addEdge("A", "D").getOrThrow(), 35.0)
        g.setEdgeWeight(g.addEdge("B", "C").getOrThrow(), 30.0)
        g.setEdgeWeight(g.addEdge("B", "D").getOrThrow(), 34.0)
        g.setEdgeWeight(g.addEdge("C", "D").getOrThrow(), 12.0)

        return g
    }

    static func oneVertexGraph(): Graph<String, DefaultWeightedEdge<String>> {
        let g: Graph<String, DefaultWeightedEdge<String>> = SimpleWeightedGraph<String, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        g.addVertex("A")

        return g
    }

    static func assertHamiltonian<V, E>(g: Graph<V, E>, path: GraphPath<V, E>) where E <: Equatable<E> & ToString & Hashable,
        V <: Equatable<V> & ToString & Hashable {
        let tourVertices = path.getVertexList()
        let tourEdges = path.getEdgeList()

        // check tour length, beginning and end of the tour
        @Expect(path.getStartVertex(),path.getEndVertex())
        @Expect(path.getStartVertex(),tourVertices[0])
        if (g.vertexSet().size == 1) {
            @Expect(tourEdges.isEmpty())
            @Expect(path.getWeight(),0.0)
            return
        }

        @Expect(g.vertexSet().size, tourVertices.size-1)
        @Expect(g.vertexSet().size, tourEdges.size)

        // check tour with edges
        var weight = 0.0
        var v = path.getStartVertex().getOrThrow()
        let visited = HashSet<V>()
        for (e in tourEdges) {
            v = Graphs.getOppositeVertex(g, e, v)
            @Expect(visited.put(v))
            weight += g.getEdgeWeight(e)
        }
        @Expect(path.getWeight(),weight)
        @Expect(visited.size, g.vertexSet().size)

        // check tour with vertices
        visited.clear()
        let vIt = tourVertices.iterator()
        let start = vIt.next().getOrThrow()
        visited.put(start)
        var current = vIt.next()
        while (current.isSome()) {
            let next_element = vIt.next()
            if (next_element.isNone()) {
                @Expect(current.getOrThrow(),start)
            } else {
                visited.put(current.getOrThrow())
            }
            current = next_element
        }
        @Expect(visited.size, g.vertexSet().size)
    }

    public static func compareTourWeights(a: Float64, b: Float64, tolerance: Float64): Bool {
        // 比较两个最小生成树的结果是否相等，容差为 tolerance
        return abs(a - b) <= tolerance
    }

    @TestCase
    public func testDirectedGraph() {
        let g: Graph<String, DefaultWeightedEdge<String>> = directedGraph()

        let tour: GraphPath<String, DefaultWeightedEdge<String>> = HeldKarpTSP<String, DefaultWeightedEdge<String>>()
            .getTour(g)
            .getOrThrow()

        assertHamiltonian(g, tour)
        let result: Bool = compareTourWeights(tour.getWeight(), 26.0, 1e-9)
        @Expect(result, true)
    }

    @TestCase
    public func testDirectedGraph2() {
        let g: Graph<String, DefaultWeightedEdge<String>> = directedGraph2()

        let tour: GraphPath<String, DefaultWeightedEdge<String>> = HeldKarpTSP<String, DefaultWeightedEdge<String>>()
            .getTour(g)
            .getOrThrow()

        assertHamiltonian(g, tour)
        let result: Bool = compareTourWeights(tour.getWeight(), 2166782.0, 1e-9)
        @Expect(result, true)
    }

    @TestCase
    public func testUndirectedGraph() {
        let g: Graph<String, DefaultWeightedEdge<String>> = undirectedGraph()

        let tour: GraphPath<String, DefaultWeightedEdge<String>> = HeldKarpTSP<String, DefaultWeightedEdge<String>>()
            .getTour(g)
            .getOrThrow()

        assertHamiltonian(g, tour)
        let result: Bool = compareTourWeights(tour.getWeight(), 80.0, 1e-9)
        @Expect(result, true)
    }

    @TestCase
    public func testUndirectedGraph2() {
        let g: Graph<Int64, DefaultWeightedEdge<Int64>> = SimpleWeightedGraph<Int64, DefaultWeightedEdge<Int64>>(
            {=> DefaultWeightedEdge<Int64>()})

        let weights: ArrayList<ArrayList<Int64>> = ArrayList<ArrayList<Int64>>(5,
            {_ => ArrayList<Int64>(5, {_ => Int64.Max})})

        weights[0] = ArrayList<Int64>([0, 8, 7, 5, 6])
        weights[1] = ArrayList<Int64>([8, 0, 3, 1, 7])
        weights[2] = ArrayList<Int64>([7, 3, 0, 8, 6])
        weights[3] = ArrayList<Int64>([5, 1, 8, 0, 1])
        weights[4] = ArrayList<Int64>([6, 7, 6, 1, 0])

        for (i in (0..5)) {
            g.addVertex(i)
        }

        for (i in (0..5)) {
            for (j in (i + 1..5)) {
                g.addEdge(i, j)
                g.setEdgeWeight(g.getEdge(i, j).getOrThrow(), Float64(weights[i][j]))
            }
        }

        let tour: GraphPath<Int64, DefaultWeightedEdge<Int64>> = HeldKarpTSP<Int64, DefaultWeightedEdge<Int64>>()
            .getTour(g)
            .getOrThrow()

        assertHamiltonian(g, tour)
        let result: Bool = compareTourWeights(tour.getWeight(), 18.0, 1e-9)
        @Expect(result, true)
    }

    @TestCase
    public func testDirectedWeightedPseudograph() {
        let g: Graph<Int64, DefaultWeightedEdge<Int64>> = DirectedWeightedPseudograph<Int64, DefaultWeightedEdge<Int64>>(
            {=> DefaultWeightedEdge<Int64>()})

        let weights: ArrayList<ArrayList<Int64>> = ArrayList<ArrayList<Int64>>(5,
            {_ => ArrayList<Int64>(5, {_ => Int64.Max})})

        weights[0] = ArrayList<Int64>([0, 9, 3, 3, 7])
        weights[1] = ArrayList<Int64>([9, 0, 10, 7, 5])
        weights[2] = ArrayList<Int64>([3, 10, 0, 1, 1])
        weights[3] = ArrayList<Int64>([3, 7, 1, 0, 10])
        weights[4] = ArrayList<Int64>([7, 5, 1, 10, 0])

        for (i in (0..5)) {
            g.addVertex(i)
        }

        for (i in (0..5)) {
            for (j in (0..5)) {
                g.addEdge(i, j);
                g.setEdgeWeight(g.getEdge(i, j).getOrThrow(), Float64(weights[i][j]))
            }
        }

        let tour: GraphPath<Int64, DefaultWeightedEdge<Int64>> = HeldKarpTSP<Int64, DefaultWeightedEdge<Int64>>()
            .getTour(g)
            .getOrThrow()

        assertHamiltonian(g, tour)
        let result: Bool = compareTourWeights(tour.getWeight(), 19.0, 1e-9)
        @Expect(result, true)
    }

    @TestCase
    public func testWikiExampleSymmetric4Cities() {
        let g: Graph<String, DefaultWeightedEdge<String>> = symmetric4CitiesGraph()

        let tour: GraphPath<String, DefaultWeightedEdge<String>> = HeldKarpTSP<String, DefaultWeightedEdge<String>>()
            .getTour(g)
            .getOrThrow()

        assertHamiltonian(g, tour);
        let result: Bool = compareTourWeights(tour.getWeight(), 97.0, 1e-9)
        @Expect(result, true)
    }

    @TestCase
    public func testNoSolutionDirectedGraph() {
        let g: Graph<String, DefaultWeightedEdge<String>> = noSolutionDirectedGraph()

        let tour: ?GraphPath<String, DefaultWeightedEdge<String>> = HeldKarpTSP<String, DefaultWeightedEdge<String>>()
            .getTour(g)

        @Expect(tour.isNone(),true)
    }

    @TestCase
    public func testNoSolutionUndirectedGraph() {
        let g: Graph<String, DefaultWeightedEdge<String>> = noSolutionUndirectedGraph()

        let tour: ?GraphPath<String, DefaultWeightedEdge<String>> = HeldKarpTSP<String, DefaultWeightedEdge<String>>()
            .getTour(g)

        @Expect(tour.isNone(),true)
    }

    @TestCase
    public func testInvalidInstanceEmpty() {
        let g: Graph<String, DefaultEdge<String>> = SimpleDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})

        @AssertThrows(HeldKarpTSP<String, DefaultEdge<String>>().getTour(g))
    }

    @TestCase
    public func testOneVertexGraph() {
        let g: Graph<String, DefaultWeightedEdge<String>> = oneVertexGraph()

        let tour: GraphPath<String, DefaultWeightedEdge<String>> = HeldKarpTSP<String, DefaultWeightedEdge<String>>()
            .getTour(g)
            .getOrThrow()

        assertHamiltonian(g, tour)
    }

    @TestCase
    public func testRandomGraphs() {
        /*
         * Generate 500 'random' directed multigraphs that contain a tour
         */
        let numTests: Int64 = 500
        let random: Random = Random(123)

        for (_ in 0..numTests) {
            let g: Graph<String, DefaultWeightedEdge<String>> = DirectedMultigraph<String, DefaultWeightedEdge<String>>(
                {=> DefaultWeightedEdge<String>()})

            // Generate n - number of nodes; 2 <= n <= 20
            let n: Int64 = 2 + random.nextInt64(19)
            for (i in 0..n) {
                g.addVertex(i.toString())
            }

            // Make sure that there is at least one path
            for (i in 0..n - 1) {
                g.addEdge(i.toString(), (i + 1).toString())
            }

            if (n > 1) {
                g.addEdge((n - 1).toString(), 0.toString())
            }

            // Add some extra edges
            let m: Int64 = n * (1 + random.nextInt64(6))
            for (_ in 0..m) {
                let u: Int64 = random.nextInt64(n)
                let v: Int64 = random.nextInt64(n)

                if (u != v) {
                    g.addEdge(u.toString(), v.toString())
                }
            }

            let tour: GraphPath<String, DefaultWeightedEdge<String>> = HeldKarpTSP<String, DefaultWeightedEdge<String>>(
            ).getTour(g).getOrThrow()

            assertHamiltonian(g, tour)
        }
    }
}
