package cjgrapht.test.alg.spanning

import cjgrapht.alg.spanning.*
import cjgrapht.alg.interfaces.*
import cjgrapht.generate.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*
import std.random.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class BoruvkaMinimumSpanningTreeTest {
    public func createSolver(network: Graph<Int64, DefaultWeightedEdge<Int64>>): SpanningTreeAlgorithm<DefaultWeightedEdge<Int64>> {
        return BoruvkaMinimumSpanningTree(network)
    }

    public static let x: Rune = 'A'
    public static let A = Int64(UInt32(x))
    public static let y: Rune = 'B'
    public static let B = Int64(UInt32(y))
    public static let z: Rune = 'C'
    public static let C = Int64(UInt32(z))
    public static let j: Rune = 'D'
    public static let D = Int64(UInt32(j))
    public static let K: Rune = 'E'
    public static let E = Int64(UInt32(K))
    public static let L: Rune = 'F'
    public static let F = Int64(UInt32(L))
    public static let M: Rune = 'G'
    public static let G = Int64(UInt32(M))
    public static let N: Rune = 'H'
    public static let H = Int64(UInt32(N))

    public static var ab: ?DefaultWeightedEdge<Int64> = None
    public static var ac: ?DefaultWeightedEdge<Int64> = None
    public static var bd: ?DefaultWeightedEdge<Int64> = None
    public static var de: ?DefaultWeightedEdge<Int64> = None
    public static var eg: ?DefaultWeightedEdge<Int64> = None
    public static var gh: ?DefaultWeightedEdge<Int64> = None
    public static var fh: ?DefaultWeightedEdge<Int64> = None

    @TestCase
    public func testSimpleDisconnectedWeightedGraph(): Unit {
        testMinimumSpanningTreeBuilding(
            createSolver(createSimpleDisconnectedWeightedGraph()).getSpanningTree(),
            ArrayList<DefaultWeightedEdge<Int64>>(
                [ab.getOrThrow(), ac.getOrThrow(), bd.getOrThrow(), eg.getOrThrow(), gh.getOrThrow(), fh.getOrThrow()]),
            60.0
        )
    }

    @TestCase
    public func testSimpleConnectedWeightedGraph(): Unit {
        testMinimumSpanningTreeBuilding(
            createSolver(createSimpleConnectedWeightedGraph()).getSpanningTree(),
            ArrayList<DefaultWeightedEdge<Int64>>([ab.getOrThrow(), ac.getOrThrow(), bd.getOrThrow(), de.getOrThrow()]),
            15.0
        )
    }

    @TestCase
    public func testRandomInstances() {
        let rng: Random = Random(33)
        let edgeProbability: Float64 = 0.5
        let numberVertices: Int64 = 200
        let repeat: Int64 = 100
        let gg: GraphGenerator<Int64, DefaultWeightedEdge<Int64>, Int64> = GnpRandomGraphGenerator(numberVertices,
            edgeProbability, rng, false)

        for (_ in 0..repeat) {
            let g = WeightedPseudograph<Int64, DefaultWeightedEdge<Int64>>(
                SupplierUtil<String>.createIntegerSupplier(),
                SupplierUtil<Int64>.DEFAULT_WEIGHTED_EDGE_SUPPLIER
            )
            gg.generateGraph(g)

            for (e in g.edgeSet()) {
                g.setEdgeWeight(e, rng.nextFloat64())
            }

            let alg1: SpanningTreeAlgorithm<DefaultWeightedEdge<Int64>> = createSolver(g)
            let alg2: SpanningTreeAlgorithm<DefaultWeightedEdge<Int64>> = KruskalMinimumSpanningTree(g)

            let result: Bool = compareSpanningTreeWeights(alg1, alg2, 1e-9)
            @Expect(result, true)
        }
    }

    public static func testMinimumSpanningTreeBuilding(mst: SpanningTree<DefaultWeightedEdge<Int64>>,
        edgeSet: Collection<DefaultWeightedEdge<Int64>>, weight: Float64): Unit {
        @Expect(weight, mst.getWeight())
        @Expect(true, mst.getEdges().containsAll(edgeSet))
    }

    public static func createSimpleDisconnectedWeightedGraph(): Graph<Int64, DefaultWeightedEdge<Int64>> {
        let g: Graph<Int64, DefaultWeightedEdge<Int64>> = SimpleWeightedGraph<Int64, DefaultWeightedEdge<Int64>>(
            {=> DefaultWeightedEdge<Int64>()})

        g.addVertex(A)
        g.addVertex(B)
        g.addVertex(C)
        g.addVertex(D)

        ab = Graphs.addEdge(g, A, B, 5.0)
        ac = Graphs.addEdge(g, A, C, 10.0)
        bd = Graphs.addEdge(g, B, D, 15.0)
        Graphs.addEdge(g, C, D, 20.0)

        g.addVertex(E)
        g.addVertex(F)
        g.addVertex(G)
        g.addVertex(H)

        Graphs.addEdge(g, E, F, 20.0)
        eg = Graphs.addEdge(g, E, G, 15.0)
        gh = Graphs.addEdge(g, G, H, 10.0)
        fh = Graphs.addEdge(g, F, H, 5.0)

        return g
    }

    public static func createSimpleConnectedWeightedGraph(): Graph<Int64, DefaultWeightedEdge<Int64>> {
        let g: Graph<Int64, DefaultWeightedEdge<Int64>> = SimpleWeightedGraph<Int64, DefaultWeightedEdge<Int64>>(
            {=> DefaultWeightedEdge<Int64>()})

        let bias: Float64 = 1.0

        g.addVertex(A)
        g.addVertex(B)
        g.addVertex(C)
        g.addVertex(D)
        g.addVertex(E)

        ab = Graphs.addEdge(g, A, B, bias * 2.0)
        ac = Graphs.addEdge(g, A, C, bias * 3.0)
        bd = Graphs.addEdge(g, B, D, bias * 5.0)
        Graphs.addEdge(g, C, D, bias * 20.0)
        de = Graphs.addEdge(g, D, E, bias * 5.0)
        Graphs.addEdge(g, A, E, bias * 100.0)

        return g
    }

    public static func compareSpanningTreeWeights(
        alg1: SpanningTreeAlgorithm<DefaultWeightedEdge<Int64>>,
        alg2: SpanningTreeAlgorithm<DefaultWeightedEdge<Int64>>,
        tolerance: Float64
    ): Bool {
        // 比较两种最小生成树的权重是否相等，容差为 tolerance
        return abs(alg1.getSpanningTree().getWeight() - alg2.getSpanningTree().getWeight()) <= tolerance
    }
}
