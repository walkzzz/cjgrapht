package cjgrapht.test.alg.cycle

import cjgrapht.alg.interfaces.*
import cjgrapht.generate.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class PatonCycleBaseTest {
    static const MAX_SIZE: Int64 = 10
    let RESULT: Array<Int64> = [0, 0, 0, 1, 3, 6, 10, 15, 21, 28, 36]

    @TestCase
    public func testAlgorithm() {
        let g: Graph<Int64, DefaultEdge<Int64>> = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        var i = 0
        while (i < 7) {
            g.addVertex(i)
            i++
        }

        var finder: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>> = PatonCycleBase<Int64, DefaultEdge<Int64>>(g)
        g.addEdge(0, 1)
        g.addEdge(1, 2)
        g.addEdge(2, 0)
        checkResult(finder, 1)
        g.addEdge(2, 3)
        g.addEdge(3, 0)
        checkResult(finder, 2)
        g.addEdge(3, 1)
        checkResult(finder, 3)
        g.addEdge(3, 4)
        g.addEdge(4, 2)
        checkResult(finder, 4)
        g.addEdge(4, 5)
        checkResult(finder, 4)
        g.addEdge(5, 2)
        checkResult(finder, 5)
        g.addEdge(5, 6)
        g.addEdge(6, 4)
        checkResult(finder, 6)

        for (size in 1..MAX_SIZE) {
            let g = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
            for (i in 0..size) {
                g.addVertex(i)
            }
            for (i in 0..size) {
                for (j in 0..size) {
                    if (i != j) {
                        g.addEdge(i, j)
                    }
                }
            }
            finder = PatonCycleBase<Int64, DefaultEdge<Int64>>(g)
            checkResult(finder, RESULT[size])
        }
    }

    private func checkResult(finder: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>>, size: Int64) {
        var cb: CycleBasis<Int64, DefaultEdge<Int64>> = finder.getCycleBasis()
        @Expect(cb.getCycles().size == size)
    }

    @TestCase
    public func testPatonCycleBasis() {
        let g: Graph<Int64, DefaultEdge<Int64>> = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        let L: LinkedList<Int64> = LinkedList<Int64>(1, 2, 3, 4, 5, 6, 7)
        Graphs.addAllVertices(g, L)
        g.addEdge(1, 2)
        g.addEdge(1, 3)
        g.addEdge(2, 4)
        g.addEdge(2, 5)
        g.addEdge(3, 6)
        g.addEdge(3, 7)

        g.addEdge(4, 5)
        g.addEdge(6, 7)
        g.addEdge(4, 6)

        // @formatter:off
        //
        //        1
        //       /  \
        //      2     3
        //           |  \
        //   4 - 5   6   7
        //   |       |
        //   ---------
        // 
        // @formatter:on

        let ucb = PatonCycleBase<Int64, DefaultEdge<Int64>>(g).getCycleBasis().getCycles()
        let cyclesSizes = [3, 5, 3]
        let it = ucb.iterator()
        for (i in 0..3) {
            let cycle = it.next().getOrThrow()
            @Expect(cyclesSizes[i], cycle.arr.size)
        }
    }

    @TestCase
    public func testPatonCycleBasis1() {
        let g: Graph<Int64, DefaultEdge<Int64>> = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        let L: LinkedList<Int64> = LinkedList<Int64>(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15)
        Graphs.addAllVertices(g, L)
        g.addEdge(1, 2)
        g.addEdge(1, 3)
        g.addEdge(1, 4)
        g.addEdge(1, 12)
        g.addEdge(3, 5)
        g.addEdge(3, 6)
        g.addEdge(12, 13)
        g.addEdge(6, 7)
        g.addEdge(6, 8)
        g.addEdge(13, 14)
        g.addEdge(7, 9)
        g.addEdge(8, 10)
        g.addEdge(14, 15)
        g.addEdge(10, 11)
        g.addEdge(2, 11)
        g.addEdge(5, 4)
        g.addEdge(5, 9)
        g.addEdge(9, 10)
        g.addEdge(9, 11)
        g.addEdge(10, 14)
        g.addEdge(11, 15)

        let ucb: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>> = PatonCycleBase<Int64, DefaultEdge<Int64>>(g)
        let cb: CycleBasis<Int64, DefaultEdge<Int64>> = ucb.getCycleBasis()
        let cyclesSizes = [3, 8, 8, 9, 5, 7, 4]
        let it = cb.getCycles().iterator()
        for (i in 0..7) {
            let cycle = it.next().getOrThrow()
            @Expect(cyclesSizes[i], cycle.arr.size)
            assertCycle(g, cycle.arr)
        }
        @Expect(44, cb.getLength())
        @Expect(44.0, cb.getWeight())
    }

    @TestCase
    public func testPatonCycleBasis2() {
        let graph: Graph<Int64, DefaultEdge<Int64>> = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        var i = 0
        while (i < 7) {
            graph.addVertex(i)
            i++
        }

        let finder: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>> = PatonCycleBase<Int64, DefaultEdge<Int64>>(graph)
        var basis: CycleBasis<Int64, DefaultEdge<Int64>>

        graph.addEdge(0, 1)
        graph.addEdge(1, 2)
        graph.addEdge(2, 0)
        basis = finder.getCycleBasis()
        @Expect(1, basis.getCycles().size)
        @Expect(3, basis.getLength())
        graph.addEdge(2, 3)
        graph.addEdge(3, 0)
        basis = finder.getCycleBasis()
        @Expect(2, basis.getCycles().size)
        @Expect(6, basis.getLength())
        graph.addEdge(3, 1)
        basis = finder.getCycleBasis()
        @Expect(3, basis.getCycles().size)
        @Expect(9, basis.getLength())
        graph.addEdge(3, 4)
        graph.addEdge(4, 2)
        basis = finder.getCycleBasis()
        @Expect(4, basis.getCycles().size)
        @Expect(12, basis.getLength())
        graph.addEdge(4, 5)
        basis = finder.getCycleBasis()
        @Expect(4, basis.getCycles().size)
        @Expect(12, basis.getLength())
        graph.addEdge(5, 2)
        basis = finder.getCycleBasis()
        @Expect(5, basis.getCycles().size)
        @Expect(15, basis.getLength())
        graph.addEdge(5, 6)
        graph.addEdge(6, 4)
        basis = finder.getCycleBasis()
        @Expect(6, basis.getCycles().size)
        @Expect(18, basis.getLength())

        for (size in 1..MAX_SIZE) {
            let graph: Graph<Int64, DefaultEdge<Int64>> = SimpleGraph<Int64, DefaultEdge<Int64>>(
                {=> DefaultEdge<Int64>()})
            let finder: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>> = PatonCycleBase<Int64, DefaultEdge<Int64>>(
                graph)
            for (i in 0..size) {
                graph.addVertex(i)
            }
            for (i in 0..size) {
                for (j in 0..size) {
                    if (i != j) {
                        graph.addEdge(i, j)
                    }
                }
            }
            basis = finder.getCycleBasis()
            @Expect(RESULT[size], basis.getCycles().size)
            @Expect(3 * RESULT[size], basis.getLength())
            @Expect(3.0 * Float64(RESULT[size]), basis.getWeight())
            for (c in basis.getCycles()) {
                assertCycle(graph, c.arr)
            }
        }
    }

    @TestCase
    public func testPatonCycleBasis3() {
        let g: Graph<Int64, DefaultEdge<Int64>> = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        let L: LinkedList<Int64> = LinkedList<Int64>(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15)
        Graphs.addAllVertices(g, L)
        g.addEdge(1, 2)
        g.addEdge(1, 3)
        g.addEdge(2, 4)
        g.addEdge(2, 5)
        g.addEdge(3, 6)
        g.addEdge(3, 7)
        g.addEdge(4, 8)
        g.addEdge(4, 9)
        g.addEdge(5, 10)
        g.addEdge(5, 11)
        g.addEdge(6, 12)
        g.addEdge(6, 13)
        g.addEdge(7, 14)
        g.addEdge(7, 15)

        g.addEdge(8, 9)
        g.addEdge(10, 11)
        g.addEdge(12, 13)
        g.addEdge(14, 15)
        g.addEdge(8, 10)
        g.addEdge(9, 11)
        g.addEdge(10, 12)
        g.addEdge(11, 13)
        g.addEdge(12, 14)
        g.addEdge(8, 11)
        g.addEdge(9, 12)
        g.addEdge(10, 13)
        g.addEdge(11, 14)
        g.addEdge(12, 15)
        g.addEdge(8, 12)
        g.addEdge(9, 13)
        g.addEdge(10, 14)
        g.addEdge(11, 15)
        g.addEdge(8, 13)
        g.addEdge(9, 14)
        g.addEdge(10, 15)
        g.addEdge(8, 14)
        g.addEdge(9, 15)
        g.addEdge(8, 15)

        let ucb: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>> = PatonCycleBase<Int64, DefaultEdge<Int64>>(g)
        let cb: CycleBasis<Int64, DefaultEdge<Int64>> = ucb.getCycleBasis()
        let it = cb.getCycles().iterator()
        var i = 0
        while (i < 3) {
            let cycle = it.next().getOrThrow()
            assertCycle(g, cycle.arr)
            i++
        }
        @Expect(85, cb.getLength())
        @Expect(85.0, cb.getWeight())
    }

    @TestCase
    public func testPatonCycleBasis4() {
        let g: Graph<Int64, DefaultEdge<Int64>> = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        let L: LinkedList<Int64> = LinkedList<Int64>(1, 2, 3, 4, 5, 6, 7)
        Graphs.addAllVertices(g, L)
        g.addEdge(1, 2)
        g.addEdge(1, 3)
        g.addEdge(2, 4)
        g.addEdge(2, 5)
        g.addEdge(3, 6)
        g.addEdge(3, 7)

        g.addEdge(4, 5)
        g.addEdge(6, 7)
        g.addEdge(4, 6)

        // @formatter:off
        //
        //        1
        //       /  \
        //      2     3
        //           |  \
        //   4 - 5   6   7
        //   |       |
        //   ---------
        //
        // @formatter:on

        let ucb: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>> = PatonCycleBase<Int64, DefaultEdge<Int64>>(g)
        let cb: CycleBasis<Int64, DefaultEdge<Int64>> = ucb.getCycleBasis()
        let it = cb.getCycles().iterator()
        var i = 0
        while (i < 3) {
            let cycle = it.next().getOrThrow()
            assertCycle(g, cycle.arr)
            i++
        }
        @Expect(11, cb.getLength())
        @Expect(11.0, cb.getWeight())
    }

    @TestCase
    public func testPatonCycleBasis5() {
        let g: Graph<Int64, DefaultEdge<Int64>> = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        let L: LinkedList<Int64> = LinkedList<Int64>(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15)
        Graphs.addAllVertices(g, L)
        g.addEdge(1, 2)
        g.addEdge(1, 3)
        g.addEdge(2, 4)
        g.addEdge(2, 5)
        g.addEdge(3, 6)
        g.addEdge(3, 7)
        g.addEdge(4, 8)
        g.addEdge(4, 9)
        g.addEdge(5, 10)
        g.addEdge(5, 11)
        g.addEdge(6, 12)
        g.addEdge(6, 13)
        g.addEdge(7, 14)
        g.addEdge(7, 15)

        g.addEdge(8, 9)
        g.addEdge(10, 11)
        g.addEdge(12, 13)
        g.addEdge(14, 15)
        g.addEdge(8, 10)

        let ucb: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>> = PatonCycleBase<Int64, DefaultEdge<Int64>>(g)
        let cb: CycleBasis<Int64, DefaultEdge<Int64>> = ucb.getCycleBasis()
        let it = cb.getCycles().iterator()
        let cyclesSizes = [3, 3, 3, 5, 3]
        for (i in 0..5) {
            let cycle = it.next().getOrThrow()
            @Expect(cyclesSizes[i], cycle.arr.size)
            assertCycle(g, cycle.arr)
        }
        @Expect(17, cb.getLength())
        @Expect(17.0, cb.getWeight())
    }

    @TestCase
    public func testPatonCycleBasis6() {
        let g: Graph<Int64, DefaultEdge<Int64>> = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        let L: LinkedList<Int64> = LinkedList<Int64>(1, 2, 3, 4, 5, 6, 7)
        Graphs.addAllVertices(g, L)
        g.addEdge(1, 2)
        g.addEdge(1, 3)
        g.addEdge(2, 4)
        g.addEdge(2, 5)
        g.addEdge(2, 3)
        g.addEdge(3, 6)
        g.addEdge(3, 7)

        g.addEdge(4, 6)
        g.addEdge(5, 7)

        let ucb: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>> = PatonCycleBase<Int64, DefaultEdge<Int64>>(g)
        let cb: CycleBasis<Int64, DefaultEdge<Int64>> = ucb.getCycleBasis()
        let it = cb.getCycles().iterator()
        let cyclesSizes = [3, 4, 4]
        for (i in 0..2) {
            let cycle = it.next().getOrThrow()
            @Expect(cyclesSizes[i], cycle.arr.size)
            assertCycle(g, cycle.arr)
        }
    }

    @TestCase
    public func testPatonCycleBasis7() {
        let g: Graph<Int64, DefaultEdge<Int64>> = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        let L: LinkedList<Int64> = LinkedList<Int64>(1, 2, 3, 4, 5, 6, 7)
        Graphs.addAllVertices(g, L)
        g.addEdge(1, 2)
        g.addEdge(1, 3)
        g.addEdge(2, 4)
        g.addEdge(2, 5)

        g.addEdge(4, 5)
        g.addEdge(4, 3)

        // @formatter:off
        //
        //        1
        //       /  \
        //      2    3
        //           |
        //   4 - 5   |
        //   |       |
        //   ---------
        //
        // @formatter:on

        let ucb: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>> = PatonCycleBase<Int64, DefaultEdge<Int64>>(g)
        let cb: CycleBasis<Int64, DefaultEdge<Int64>> = ucb.getCycleBasis()
        let it = cb.getCycles().iterator()
        var i = 0
        while (i < 2) {
            let cycle = it.next().getOrThrow()
            assertCycle(g, cycle.arr)
            i++
        }
        @Expect(7, cb.getLength())
        @Expect(7.0, cb.getWeight())
    }

    @TestCase
    public func testPatonCycleBasis8() {
        const n = 200
        const p = 0.7
        const graphs = 10
        let gen: GraphGenerator<Int64, DefaultEdge<Int64>, Int64> = GnpRandomGraphGenerator<Int64, DefaultEdge<Int64>>(
            n, p)
        var i = 0
        while (i < graphs) {
            let g: Graph<Int64, DefaultEdge<Int64>> = DefaultUndirectedGraph<Int64, DefaultEdge<Int64>>(
                SupplierUtil<Int64>.createIntegerSupplier(),
                SupplierUtil<Int64>.createDefaultEdgeSupplier(),
                false
            )
            gen.generateGraph(g)
            let ucb: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>> = PatonCycleBase<Int64, DefaultEdge<Int64>>(g)
            let cb: CycleBasis<Int64, DefaultEdge<Int64>> = ucb.getCycleBasis()

            //TODO 依赖于ConnectivityInspector，GraphListener及VertexSetListener等类，暂时无法完成
            for (cycle in cb.getCycles()) {
                assertCycle(g, cycle.arr)
            }
            i++
        }
    }

    @TestCase
    public func testZeroCycleSpaceDimension() {
        let graph: Graph<Int64, DefaultEdge<Int64>> = Pseudograph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        graph.addVertex(0)
        graph.addVertex(1)
        graph.addVertex(2)
        graph.addVertex(3)
        graph.addEdge(0, 1)
        graph.addEdge(2, 3)

        let fcb: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>> = PatonCycleBase<Int64, DefaultEdge<Int64>>(graph)
        let cb: CycleBasis<Int64, DefaultEdge<Int64>> = fcb.getCycleBasis()
        @Expect(0, cb.getCycles().size)
        @Expect(0, cb.getLength())
        @Expect(0.0, cb.getWeight())
    }

    @TestCase
    public func testWithLoops() {
        let graph: Graph<Int64, DefaultEdge<Int64>> = Pseudograph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        let L: LinkedList<Int64> = LinkedList<Int64>(0, 1, 2, 3)
        Graphs.addAllVertices(graph, L)
        let e01 = graph.addEdge(0, 1).getOrThrow()
        let e12 = graph.addEdge(1, 2).getOrThrow()
        let e23 = graph.addEdge(2, 3).getOrThrow()
        let e30 = graph.addEdge(3, 0).getOrThrow()
        let e00 = graph.addEdge(0, 0).getOrThrow()
        let e11 = graph.addEdge(1, 1).getOrThrow()
        let e22 = graph.addEdge(2, 2).getOrThrow()
        let e33 = graph.addEdge(3, 3).getOrThrow()

        let fcb: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>> = PatonCycleBase<Int64, DefaultEdge<Int64>>(graph)
        let cb: CycleBasis<Int64, DefaultEdge<Int64>> = fcb.getCycleBasis()

        let dimension = 5
        let it = cb.getCycles().iterator()
        for (i in 0..dimension) {
            let c = it.next().getOrThrow()
            assertCycle(graph, c.arr)
            if (i == 0) {
                @Expect(ArrayList(e00), c.arr)
            } else if (i == 1) {
                @Expect(ArrayList(e33), c.arr)
            } else if (i == 2) {
                @Expect(ArrayList(e12, e23, e30, e01), c.arr)
            } else if (i == 3) {
                @Expect(ArrayList(e22), c.arr)
            } else if (i == 4) {
                @Expect(ArrayList(e11), c.arr)
            }
            @Expect(5, cb.getCycles().size)
            @Expect(8, cb.getLength())
            @Expect(8.0, cb.getWeight())
        }
    }

    @TestCase
    public func testSingleLoops() {
        let graph: Graph<Int64, DefaultEdge<Int64>> = Pseudograph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        let L: LinkedList<Int64> = LinkedList<Int64>(0)
        Graphs.addAllVertices(graph, L)
        let e1 = graph.addEdge(0, 0).getOrThrow()

        let fcb: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>> = PatonCycleBase<Int64, DefaultEdge<Int64>>(graph)
        let cb: CycleBasis<Int64, DefaultEdge<Int64>> = fcb.getCycleBasis()

        let dimension = 1
        let it = cb.getCycles().iterator()
        for (i in 0..dimension) {
            let c = it.next().getOrThrow()
            assertCycle(graph, c.arr)
            if (i == 0) {
                @Expect(ArrayList(e1), c.arr)
            }
            @Expect(1, cb.getCycles().size)
            @Expect(1, cb.getLength())
            @Expect(1.0, cb.getWeight())
        }
    }

    @TestCase
    public func testDisconnectedAndWeights() {
        let graph: Graph<Int64, DefaultEdge<Int64>> = WeightedPseudograph<Int64, DefaultEdge<Int64>>(
            {=> DefaultEdge<Int64>()})
        let L: LinkedList<Int64> = LinkedList<Int64>(0, 1, 2, 3, 4, 5)
        Graphs.addAllVertices(graph, L)
        graph.setEdgeWeight(graph.addEdge(0, 1).getOrThrow(), 2.0)
        graph.setEdgeWeight(graph.addEdge(1, 2).getOrThrow(), 7.0)
        graph.setEdgeWeight(graph.addEdge(2, 0).getOrThrow(), 13.0)
        graph.setEdgeWeight(graph.addEdge(3, 4).getOrThrow(), 102.0)
        graph.setEdgeWeight(graph.addEdge(4, 5).getOrThrow(), 107.0)
        graph.setEdgeWeight(graph.addEdge(5, 3).getOrThrow(), 113.0)
        let fcb: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>> = PatonCycleBase<Int64, DefaultEdge<Int64>>(graph)
        let cb: CycleBasis<Int64, DefaultEdge<Int64>> = fcb.getCycleBasis()
        @Expect(2, cb.getCycles().size)
        @Expect(6, cb.getLength())
        @Expect(344.0, cb.getWeight())
    }

    // assert that a list of edges is a cycle
    public func assertCycle(g: Graph<Int64, DefaultEdge<Int64>>, edges: ArrayList<DefaultEdge<Int64>>): Unit {
        let isDirected: Bool = g.getType().isDirected()
        let dupCheck: HashSet<DefaultEdge<Int64>> = HashSet()
        var prev: DefaultEdge<Int64> = DefaultEdge()
        var first: DefaultEdge<Int64> = DefaultEdge()
        let last: DefaultEdge<Int64> = edges.iterator().last().getOrThrow()

        var num: Int64 = 1
        for (cur in edges) {
            @Expect(dupCheck.put(cur))
            if (num == 1) {
                first = cur
                num--
            } else {
                if (isDirected) {
                    @Expect((g.getEdgeSource(cur)) == (g.getEdgeTarget(prev)))
                } else {
                    @Expect(
                        (g.getEdgeSource(cur) == g.getEdgeSource(prev))
                        || (g.getEdgeSource(cur) == g.getEdgeTarget(prev))
                        || (g.getEdgeTarget(cur) == g.getEdgeSource(prev))
                        || (g.getEdgeTarget(cur) == g.getEdgeTarget(prev))
                    )
                }
            }
            prev = cur
        }

        if (edges.size > 1) {
            if (isDirected) {
                @Expect((g.getEdgeSource(first)) == (g.getEdgeTarget(last)))
            } else {
                @Expect(
                    (g.getEdgeSource(first) == g.getEdgeSource(last))
                    || (g.getEdgeSource(first) == g.getEdgeTarget(last))
                    || (g.getEdgeTarget(first) == g.getEdgeSource(last))
                    || (g.getEdgeTarget(first) == g.getEdgeTarget(last))
                )
            }
        }
    }
}
