package cjgrapht.test.alg.matching

import cjgrapht.alg.interfaces.*
import cjgrapht.alg.matching.*
import cjgrapht.generate.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.* 

@Test
public class NoHeuristicsPathGrowingWeightedMatchingTest {
    public func getApproximationAlgorithm(graph: Graph<Int64, DefaultWeightedEdge<String>>): 
        MatchingAlgorithm<Int64, DefaultWeightedEdge<String>> {
        return PathGrowingWeightedMatching(graph, false)
    }

    @TestCase
    public func testPath1(): Unit {
        let g: WeightedPseudograph<Int64, DefaultWeightedEdge<String>> = WeightedPseudograph<Int64, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})
        Graphs.addAllVertices(g, [0, 1, 2, 3, 4, 5])
        Graphs.addEdge(g, 0, 1, 1.0)
        Graphs.addEdge(g, 1, 2, 1.0)
        Graphs.addEdge(g, 2, 3, 1.0)
        Graphs.addEdge(g, 3, 4, 1.0)
        Graphs.addEdge(g, 4, 5, 1.0)

        let mm: MatchingAlgorithm<Int64, DefaultWeightedEdge<String>> = getApproximationAlgorithm(g)

        let m: Matching<Int64, DefaultWeightedEdge<String>> = mm.getMatching()
        @Expect(3,m.getEdges().size)
        @Expect(3.0,m.getWeight())
        @Expect(m.getEdges().contains(g.getEdge(0, 1).getOrThrow()))
        @Expect(m.getEdges().contains(g.getEdge(2, 3).getOrThrow()))
        @Expect(m.getEdges().contains(g.getEdge(4, 5).getOrThrow()))
        @Expect(isMatching(g, m))
    }

    @TestCase
    public func testPath2(): Unit {
        let g: WeightedPseudograph<Int64, DefaultWeightedEdge<String>> = WeightedPseudograph<Int64, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        Graphs.addAllVertices(g, [0, 1, 2, 3, 4, 5])
        Graphs.addEdge(g, 0, 1, 1.0)
        Graphs.addEdge(g, 1, 2, 5.0)
        Graphs.addEdge(g, 2, 3, 1.0)
        Graphs.addEdge(g, 3, 4, 5.0)
        Graphs.addEdge(g, 4, 5, 1.0)

        let mm: MatchingAlgorithm<Int64, DefaultWeightedEdge<String>> = getApproximationAlgorithm(g)
        let m: Matching<Int64, DefaultWeightedEdge<String>> = mm.getMatching()

        @Expect(2,m.getEdges().size)
        @Expect(10.0,m.getWeight())
        @Expect(m.getEdges().contains(g.getEdge(1, 2).getOrThrow()))
        @Expect(m.getEdges().contains(g.getEdge(3, 4).getOrThrow()))
        @Expect(isMatching(g, m))
    }

    @TestCase
    public func testNegativeAndZeroEdges(): Unit {
        let g: WeightedPseudograph<Int64, DefaultWeightedEdge<String>> = WeightedPseudograph<Int64, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        Graphs.addAllVertices(g, [0, 1, 2, 3])
        Graphs.addEdge(g, 0, 1, -1.0)
        Graphs.addEdge(g, 1, 2, -5.0)
        Graphs.addEdge(g, 2, 3, -1.0)
        Graphs.addEdge(g, 3, 0, -1.0)
        Graphs.addEdge(g, 3, 1, 0.0)
        Graphs.addEdge(g, 0, 2, 0.0)

        let mm: MatchingAlgorithm<Int64, DefaultWeightedEdge<String>> = getApproximationAlgorithm(g)
        let m: Matching<Int64, DefaultWeightedEdge<String>> = mm.getMatching()

        @Expect(0,m.getEdges().size)
        @Expect(0.0,m.getWeight())
        @Expect(isMatching(g, m))
    }

    @TestCase
    public func testNegativeAndZeroEdges1(): Unit {
        let g: WeightedPseudograph<Int64, DefaultWeightedEdge<String>> = WeightedPseudograph<Int64, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        Graphs.addAllVertices(g, [0, 1, 2, 3])
        Graphs.addEdge(g, 0, 1, -1.0)
        Graphs.addEdge(g, 1, 2, -5.0)
        Graphs.addEdge(g, 2, 3, -1.0)
        Graphs.addEdge(g, 3, 0, -1.0)
        Graphs.addEdge(g, 3, 1, -1.0)
        Graphs.addEdge(g, 0, 2, -1.0)

        let mm: MatchingAlgorithm<Int64, DefaultWeightedEdge<String>> = getApproximationAlgorithm(g)
        let m: Matching<Int64, DefaultWeightedEdge<String>> = mm.getMatching()

        @Expect(0,m.getEdges().size)
        @Expect(0.0,m.getWeight())
        @Expect(isMatching(g, m))
    }

    @TestCase
    public func testNegativeAndZeroEdges2(): Unit {
        let g: WeightedPseudograph<Int64, DefaultWeightedEdge<String>> = WeightedPseudograph<Int64, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        Graphs.addAllVertices(g, [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12])
        Graphs.addEdge(g, 0, 1, 1.0)
        Graphs.addEdge(g, 1, 3, 5.0)
        Graphs.addEdge(g, 2, 4, -1.0)
        Graphs.addEdge(g, 3, 5, -1.0)
        Graphs.addEdge(g, 4, 6, -1.0)
        Graphs.addEdge(g, 5, 7, -1.0)
        Graphs.addEdge(g, 6, 8, -1.0)
        Graphs.addEdge(g, 7, 9, -1.0)
        Graphs.addEdge(g, 8, 10, -1.0)
        Graphs.addEdge(g, 9, 11, 1.0)
        Graphs.addEdge(g, 10, 12, 1.0)

        let mm: MatchingAlgorithm<Int64, DefaultWeightedEdge<String>> = getApproximationAlgorithm(g)
        let m: Matching<Int64, DefaultWeightedEdge<String>> = mm.getMatching()

        @Expect(isMatching(g, m))
        @Expect(m.getWeight() >= 2.0)
        @Expect(m.getEdges().size >=2)
    }

    @TestCase
    public func testDisconnectedAndIsolatedVertices(): Unit {
        let g: WeightedPseudograph<Int64, DefaultWeightedEdge<String>> = WeightedPseudograph<Int64, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        Graphs.addAllVertices(g, [0, 1, 2, 3]);
        Graphs.addEdge(g, 0, 1, 1.0);
        Graphs.addEdge(g, 1, 2, 1.0);
        Graphs.addEdge(g, 2, 3, 1.0);
        Graphs.addEdge(g, 3, 0, 1.0);
        Graphs.addAllVertices(g, [4, 5, 6, 7]);
        Graphs.addEdge(g, 4, 5, 1.0);
        Graphs.addEdge(g, 5, 6, 1.0);
        Graphs.addEdge(g, 6, 7, 1.0);
        Graphs.addEdge(g, 7, 4, 1.0);
        Graphs.addAllVertices(g, [8, 9, 10, 11]);

        let mm: MatchingAlgorithm<Int64, DefaultWeightedEdge<String>> = getApproximationAlgorithm(g)
        let m: Matching<Int64, DefaultWeightedEdge<String>> = mm.getMatching()

        @Expect(m.getWeight() >= 2.0)
        @Expect(isMatching(g, m))
    }

    @TestCase
    public func testSelfLoop(): Unit {
        let g: WeightedPseudograph<Int64, DefaultWeightedEdge<String>> = WeightedPseudograph<Int64, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})

        Graphs.addAllVertices(g, [0, 1, 2, 3]);
        Graphs.addEdge(g, 0, 1, 4.0);
        Graphs.addEdge(g, 1, 2, 1.0);
        Graphs.addEdge(g, 2, 3, 8.0);
        Graphs.addEdge(g, 3, 0, 3.0);
        Graphs.addEdge(g, 3, 3, 100.0);

        let mm: MatchingAlgorithm<Int64, DefaultWeightedEdge<String>> = getApproximationAlgorithm(g)
        let m: Matching<Int64, DefaultWeightedEdge<String>> = mm.getMatching()

        @Expect(isMatching(g, m))
    }

    @TestCase
    public func testBnGraph(): Unit {
        // create graphs which have a perfect matching

        for (size in 1..100) {
            let graph: SimpleGraph<Int64, DefaultWeightedEdge<String>> = 
            SimpleGraph<Int64, DefaultWeightedEdge<String>>({=> DefaultWeightedEdge<String>()})

            for (i in 0..size) {
                graph.addVertex(i)
            }

            for (i in 0..size) {
                graph.addVertex(i + size)
                graph.addEdge(i, i + size)
            }

            for (i in 0..size) {
                for (j in i + 1..size) {
                    graph.addEdge(i, j)
                }
            }

            let maxAlg: MatchingAlgorithm<Int64, DefaultWeightedEdge<String>> = getApproximationAlgorithm(graph)
            let matching: Matching<Int64, DefaultWeightedEdge<String>> = maxAlg.getMatching()
            let weight: Float64 = matching.getWeight()

            @Expect(isMatching(graph, matching))
            @Expect(weight >= Float64(size) / 2.0)
        }
    }

    @TestCase
    public func testDynamicProgrammingOnPaths(): Unit {
        let g: WeightedPseudograph<Int64, DefaultWeightedEdge<String>> =
            WeightedPseudograph<Int64, DefaultWeightedEdge<String>>({=>DefaultWeightedEdge<String>()})
        let pathGrowingAlgo: PathGrowingWeightedMatching<Int64, DefaultWeightedEdge<String>> =
            PathGrowingWeightedMatching<Int64, DefaultWeightedEdge<String>>(g)

        Graphs.addAllVertices(g, Array<Int64>([0, 1, 2, 3, 4, 5, 6]))
        let path: LinkedList<DefaultWeightedEdge<String>> = LinkedList<DefaultWeightedEdge<String>>()
        path.append(Graphs.addEdge(g, 0, 1, 5.0).getOrThrow())
        path.append(Graphs.addEdge(g, 1, 2, 2.5).getOrThrow())
        path.append(Graphs.addEdge(g, 2, 3, 5.0).getOrThrow())
        path.append(Graphs.addEdge(g, 3, 4, 2.5).getOrThrow())
        path.append(Graphs.addEdge(g, 4, 5, 2.5).getOrThrow())
        path.append(Graphs.addEdge(g, 5, 6, 5.0).getOrThrow())

        let pathSolver: DynamicProgrammingPathSolver = DynamicProgrammingPathSolver(pathGrowingAlgo.getComparator())
        let result: (Float64, Set<DefaultWeightedEdge<String>>) = pathSolver.getMaximumWeightMatching(g, path)
        let weight: Float64 = result[0]
        @Expect(15.0, weight)
        let matching: Set<DefaultWeightedEdge<String>> = result[1]
        @Expect(3, matching.size)
        @Expect(matching.contains(g.getEdge(0, 1).getOrThrow()))
        @Expect(matching.contains(g.getEdge(2, 3).getOrThrow()))
        @Expect(matching.contains(g.getEdge(5, 6).getOrThrow()))

        // test 1 (empty path)
        let path1: LinkedList<DefaultWeightedEdge<String>> = LinkedList<DefaultWeightedEdge<String>>()
        let result1: (Float64, Set<DefaultWeightedEdge<String>>) = pathSolver.getMaximumWeightMatching(g, path1)
        let weight1: Float64 = result1[0]
        @Expect(0.0, weight1)
        let matching1: Set<DefaultWeightedEdge<String>> = result1[1]
        @Expect(0, matching1.size)

        // test 2 (single edge)
        Graphs.addAllVertices(g, Array<Int64>([7, 8]))
        let path2: LinkedList<DefaultWeightedEdge<String>> = LinkedList<DefaultWeightedEdge<String>>()
        path2.append(Graphs.addEdge(g, 7, 8, 100.0).getOrThrow())
        let result2: (Float64, Set<DefaultWeightedEdge<String>>) = pathSolver.getMaximumWeightMatching(g, path2)
        let weight2: Float64 = result2[0]
        @Expect(100.0, weight2)
        let matching2: Set<DefaultWeightedEdge<String>> = result2[1]
        @Expect(1, matching2.size)
        @Expect(matching2.contains(g.getEdge(7, 8).getOrThrow()))

        // test 3 (two edges)
        Graphs.addAllVertices(g, Array<Int64>([9, 10, 11]))
        let path3: LinkedList<DefaultWeightedEdge<String>> = LinkedList<DefaultWeightedEdge<String>>()
        path3.append(Graphs.addEdge(g, 9, 10, 10.0).getOrThrow())
        path3.append(Graphs.addEdge(g, 10, 11, 15.0).getOrThrow())
        let result3: (Float64, Set<DefaultWeightedEdge<String>>) = pathSolver.getMaximumWeightMatching(g, path3)
        let weight3: Float64 = result3[0]
        @Expect(15.0, weight3)
        let matching3: Set<DefaultWeightedEdge<String>> = result3[1]
        @Expect(1, matching3.size)
        @Expect(matching3.contains(g.getEdge(10, 11).getOrThrow()))
    }

    @TestCase
    public func testApproximationFactorOnRandomInstances(): Unit {
        let seed: UInt64 = 33
        let edgeProbability: Float64 = 0.7
        let numberVertices: Int64 = 100
        let repeat:Int64 = 10

        let gg:GraphGenerator<Int64, DefaultWeightedEdge<String>, Int64> = 
            GnpRandomGraphGenerator<Int64, DefaultWeightedEdge<String> >(numberVertices, edgeProbability, seed, false)
        var i: Int64 = 0
        while (i < repeat) {
            i++
            
            let g: WeightedPseudograph<Int64, DefaultWeightedEdge<String>> =
                WeightedPseudograph<Int64, DefaultWeightedEdge<String>>(SupplierUtil<String>.createIntegerSupplier(),
                    SupplierUtil<String>.DEFAULT_WEIGHTED_EDGE_SUPPLIER)
            gg.generateGraph(g)

            let alg1: MatchingAlgorithm<Int64, DefaultWeightedEdge<String>> = 
            PathGrowingWeightedMatching<Int64, DefaultWeightedEdge<String>>(g)
            let m1 = alg1.getMatching()
            let alg2: MatchingAlgorithm<Int64, DefaultWeightedEdge<String>> = 
                PathGrowingWeightedMatching<Int64, DefaultWeightedEdge<String>>(g, false)
            let m2 = alg2.getMatching()

            // TODO: 需要使用未完成的SparseEdmondsMaximumCardinalityMatching
            // let alg3: MatchingAlgorithm<Int64, DefaultWeightedEdge<String>> = 
            //     SparseEdmondsMaximumCardinalityMatching<Int64, DefaultWeightedEdge<String>>(g)
            // let m3 = alg3.getMatching()

            let alg4: MatchingAlgorithm<Int64, DefaultWeightedEdge<String>> = 
                GreedyWeightedMatching<Int64, DefaultWeightedEdge<String>>(g, false)
            let m4 = alg4.getMatching()

            @Expect(isMatching(g, m1))
            @Expect(isMatching(g, m2))
            // @Expect(isMatching(g, m3))
            @Expect(isMatching(g, m4))

            // TODO: 需要使用未完成的SparseEdmondsMaximumCardinalityMatching
            
        }
    }

    @TestCase
    public func testGraph1():Unit {
        let g: WeightedPseudograph<Int64, DefaultWeightedEdge<String>> =
            WeightedPseudograph<Int64, DefaultWeightedEdge<String>>({=>DefaultWeightedEdge<String>()})
        
        Graphs.addAllVertices(g, Array<Int64>(15, {i => i}))
        Graphs.addEdge(g, 0, 1, 5.0)
        Graphs.addEdge(g, 1, 2, 2.5)
        Graphs.addEdge(g, 2, 3, 5.0)
        Graphs.addEdge(g, 3, 4, 2.5)
        Graphs.addEdge(g, 4, 0, 2.5)
        Graphs.addEdge(g, 0, 13, 2.5)
        Graphs.addEdge(g, 13, 14, 5.0)
        Graphs.addEdge(g, 1, 11, 2.5)
        Graphs.addEdge(g, 11, 12, 5.0)
        Graphs.addEdge(g, 2, 9, 2.5)
        Graphs.addEdge(g, 9, 10, 5.0)
        Graphs.addEdge(g, 3, 7, 2.5)
        Graphs.addEdge(g, 7, 8, 5.0)
        Graphs.addEdge(g, 4, 5, 2.5)
        Graphs.addEdge(g, 5, 6, 5.0)

        let mm: MatchingAlgorithm<Int64, DefaultWeightedEdge<String>> = getApproximationAlgorithm(g)
        let m: Matching<Int64, DefaultWeightedEdge<String>> = mm.getMatching()

        @Expect(5, m.getEdges().size)
        @Expect(22.5, m.getWeight())
        @Expect(isMatching(g, m))
    }

    @TestCase
    public func testSelfLoops():Unit {
        let g: WeightedPseudograph<Int64, DefaultWeightedEdge<String>> =
            WeightedPseudograph<Int64, DefaultWeightedEdge<String>>({=>DefaultWeightedEdge<String>()})
        
        Graphs.addAllVertices(g, Array<Int64>([0, 1, 2, 3]))
        Graphs.addEdge(g, 0, 1, 1.0)
        Graphs.addEdge(g, 1, 2, 1.0)
        Graphs.addEdge(g, 2, 3, 1.0)
        Graphs.addEdge(g, 3, 0, 1.0)
        Graphs.addAllVertices(g, Array<Int64>([4, 5, 6, 7]))
        Graphs.addEdge(g, 4, 5, 1.0)
        Graphs.addEdge(g, 5, 6, 1.0)
        Graphs.addEdge(g, 6, 7, 1.0)
        Graphs.addEdge(g, 7, 4, 1.0)

        // add self loops
        Graphs.addEdge(g, 0, 0, 100.0)
        Graphs.addEdge(g, 1, 1, 200.0)
        Graphs.addEdge(g, 2, 2, -200.0)
        Graphs.addEdge(g, 3, 3, -100.0)
        Graphs.addEdge(g, 4, 4, 0.0)

        let mm: MatchingAlgorithm<Int64, DefaultWeightedEdge<String>> = getApproximationAlgorithm(g)
        let m: Matching<Int64, DefaultWeightedEdge<String>> = mm.getMatching()

        @Expect(3, m.getEdges().size)
        @Expect(3.0, m.getWeight())
        @Expect(isMatching(g, m))
    }

    @TestCase
    public func test3over4Approximation() {
        let g: WeightedPseudograph<Int64, DefaultWeightedEdge<String>> =
            WeightedPseudograph<Int64, DefaultWeightedEdge<String>>({=>DefaultWeightedEdge<String>()})
        
        Graphs.addAllVertices(g, Array<Int64>([0, 1, 2, 3]))
        Graphs.addEdge(g, 0, 1, 1.0)
        Graphs.addEdge(g, 1, 2, 1.0)
        Graphs.addEdge(g, 2, 3, 1.0)
        Graphs.addEdge(g, 3, 0, 1.0)
        Graphs.addAllVertices(g, Array<Int64>([4, 5, 6, 7]))
        Graphs.addEdge(g, 4, 5, 1.0)
        Graphs.addEdge(g, 5, 6, 1.0)
        Graphs.addEdge(g, 6, 7, 1.0)
        Graphs.addEdge(g, 7, 4, 1.0)

        let mm: MatchingAlgorithm<Int64, DefaultWeightedEdge<String>> = 
            PathGrowingWeightedMatching<Int64, DefaultWeightedEdge<String>>(g, false)
        let m: Matching<Int64, DefaultWeightedEdge<String>> = mm.getMatching()

        @Expect(3, m.getEdges().size)
        @Expect(3.0, m.getWeight())
        @Expect(isMatching(g, m))
    }

    @TestCase
    public func testMultiGraph():Unit {
        let g: WeightedPseudograph<Int64, DefaultWeightedEdge<String>> =
            WeightedPseudograph<Int64, DefaultWeightedEdge<String>>({=>DefaultWeightedEdge<String>()})
        
        Graphs.addAllVertices(g, Array<Int64>([0, 1, 2, 3]))
        Graphs.addEdge(g, 0, 1, 1.0)
        Graphs.addEdge(g, 1, 2, 1.0)
        Graphs.addEdge(g, 2, 3, 1.0)
        Graphs.addEdge(g, 3, 0, 1.0)
        Graphs.addAllVertices(g, Array<Int64>([4, 5, 6, 7]))
        Graphs.addEdge(g, 4, 5, 1.0)
        Graphs.addEdge(g, 5, 6, 1.0)
        Graphs.addEdge(g, 6, 7, 1.0)
        Graphs.addEdge(g, 7, 4, 1.0)

        // add multiple edges
        Graphs.addEdge(g, 0, 1, 2.0)
        Graphs.addEdge(g, 1, 2, 2.0)
        Graphs.addEdge(g, 2, 3, 2.0)
        Graphs.addEdge(g, 3, 0, 2.0)
        Graphs.addEdge(g, 4, 5, 2.0)
        Graphs.addEdge(g, 5, 6, 2.0)
        Graphs.addEdge(g, 6, 7, 2.0)
        Graphs.addEdge(g, 7, 4, 2.0)

        let mm: MatchingAlgorithm<Int64, DefaultWeightedEdge<String>> = 
            PathGrowingWeightedMatching<Int64, DefaultWeightedEdge<String>>(g, false)
        let m: Matching<Int64, DefaultWeightedEdge<String>> = mm.getMatching()

        @Expect(3, m.getEdges().size)
        @Expect(6.0 , m.getWeight())
        @Expect(isMatching(g, m))
    }

    @TestCase
    public func testDirected():Unit {
        let g: DirectedWeightedPseudograph<Int64, DefaultWeightedEdge<String>> =
            DirectedWeightedPseudograph<Int64, DefaultWeightedEdge<String>>({=>DefaultWeightedEdge<String>()})
        
        Graphs.addAllVertices(g, Array<Int64>([0, 1, 2, 3]))
        Graphs.addEdge(g, 0, 1, 1.0)
        Graphs.addEdge(g, 1, 2, 1.0)
        Graphs.addEdge(g, 2, 3, 1.0)
        Graphs.addEdge(g, 3, 0, 1.0)
        Graphs.addAllVertices(g, Array<Int64>([4, 5, 6, 7]))
        Graphs.addEdge(g, 4, 5, 1.0)
        Graphs.addEdge(g, 5, 6, 1.0)
        Graphs.addEdge(g, 6, 7, 1.0)
        Graphs.addEdge(g, 7, 4, 1.0)

        // add multiple edges
        Graphs.addEdge(g, 0, 1, 2.0)
        Graphs.addEdge(g, 1, 2, 2.0)
        Graphs.addEdge(g, 2, 3, 2.0)
        Graphs.addEdge(g, 3, 0, 2.0)
        Graphs.addEdge(g, 4, 5, 2.0)
        Graphs.addEdge(g, 5, 6, 2.0)
        Graphs.addEdge(g, 6, 7, 2.0)
        Graphs.addEdge(g, 7, 4, 2.0)

        let mm: MatchingAlgorithm<Int64, DefaultWeightedEdge<String>> =
            PathGrowingWeightedMatching<Int64, DefaultWeightedEdge<String>>(g, false)
        let m: Matching<Int64, DefaultWeightedEdge<String>> = mm.getMatching()

        @Expect(3, m.getEdges().size)
        @Expect(6.0 , m.getWeight())
        @Expect(isMatching(g, m))
    }

    public func isMatching<V, E>(g: Graph<V, E>, m: Matching<V, E>): Bool where E <: Equatable<E> & ToString,
        V <: Equatable<V> & Hashable & ToString {
        let matched = HashSet<V>()
        for (e in m.getEdges()) {
            let source = g.getEdgeSource(e)
            let target = g.getEdgeTarget(e)
            if (matched.contains(source)) {
                return false
            }
            matched.put(source)
            if (matched.contains(target)) {
                return false
            }
            matched.put(target)
        }
        return matched.size == m.getEdges().size * 2
    }
}