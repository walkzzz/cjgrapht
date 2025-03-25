package cjgrapht.test.alg.cycle

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class QueueBFSFundamentalCycleBasisTest {
    @TestCase
    public func testSimple()
    {
        let graph: Graph<Int64, DefaultEdge<Int64>> = SimpleGraph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        Graphs.addEdgeWithVertices(graph, 0, 1)
        Graphs.addEdgeWithVertices(graph, 1, 2)
        Graphs.addEdgeWithVertices(graph, 2, 0)

        let fcb: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>> = QueueBFSFundamentalCycleBasis<Int64, DefaultEdge<Int64>>(graph)
        var cb: CycleBasis<Int64, DefaultEdge<Int64>> = fcb.getCycleBasis()
        var cycles: ArrayList<HashArrayList<DefaultEdge<Int64>>> = ArrayList<HashArrayList<DefaultEdge<Int64>>>(cb.getCycles().toArray())
        @Expect(1, cb.getCycles().size)
        var c1: ArrayList<DefaultEdge<Int64>> = cycles[0].arr
        @Expect(c1.contains(graph.getEdge(0, 1).getOrThrow()))
        @Expect(c1.contains(graph.getEdge(1, 2).getOrThrow()))
        @Expect(c1.contains(graph.getEdge(2, 0).getOrThrow()))
        @Expect(3, c1.size)
        @Expect(3, cb.getLength())
        @Expect(3.0, cb.getWeight())

        Graphs.addEdgeWithVertices(graph, 2, 3)
        Graphs.addEdgeWithVertices(graph, 3, 0)

        cb = fcb.getCycleBasis()
        cycles = ArrayList<HashArrayList<DefaultEdge<Int64>>>(cb.getCycles().toArray())
        @Expect(2, cb.getCycles().size)
        c1 = cycles[0].arr
        @Expect(c1.contains(graph.getEdge(1, 2).getOrThrow()))
        @Expect(c1.contains(graph.getEdge(2, 0).getOrThrow()))
        @Expect(c1.contains(graph.getEdge(1, 0).getOrThrow()))
        @Expect(3, c1.size)

        var c2: ArrayList<DefaultEdge<Int64>> = cycles[1].arr
        @Expect(c2.contains(graph.getEdge(2, 3).getOrThrow()))
        @Expect(c2.contains(graph.getEdge(0, 2).getOrThrow()))
        @Expect(c2.contains(graph.getEdge(0, 3).getOrThrow()))
        @Expect(3, c2.size)
        @Expect(6, cb.getLength())
        @Expect(6.0, cb.getWeight())

        Graphs.addEdgeWithVertices(graph, 3, 1)

        cb = fcb.getCycleBasis()
        cycles = ArrayList<HashArrayList<DefaultEdge<Int64>>>(cb.getCycles().toArray())
        @Expect(3, cb.getCycles().size)
        c1 = cycles[0].arr
        @Expect(c1.contains(graph.getEdge(1, 2).getOrThrow()))
        @Expect(c1.contains(graph.getEdge(2, 0).getOrThrow()))
        @Expect(c1.contains(graph.getEdge(1, 0).getOrThrow()))
        @Expect(3, c1.size)

        c2 = cycles[1].arr
        @Expect(c2.contains(graph.getEdge(2, 3).getOrThrow()))
        @Expect(c2.contains(graph.getEdge(0, 2).getOrThrow()))
        @Expect(c2.contains(graph.getEdge(0, 3).getOrThrow()))
        @Expect(3, c2.size)

        var c3: ArrayList<DefaultEdge<Int64>> = cycles[2].arr
        @Expect(c3.contains(graph.getEdge(1, 3).getOrThrow()))
        @Expect(c3.contains(graph.getEdge(0, 1).getOrThrow()))
        @Expect(c3.contains(graph.getEdge(0, 3).getOrThrow()))
        @Expect(3, c3.size)

        @Expect(9, cb.getLength())
        @Expect(9.0, cb.getWeight())

        Graphs.addEdgeWithVertices(graph, 3, 4)
        Graphs.addEdgeWithVertices(graph, 4, 2)

        cb = fcb.getCycleBasis()
        cycles = ArrayList<HashArrayList<DefaultEdge<Int64>>>(cb.getCycles().toArray())
        @Expect(4, cb.getCycles().size)

        c1 = cycles[0].arr
        @Expect(c1.contains(graph.getEdge(1, 2).getOrThrow()))
        @Expect(c1.contains(graph.getEdge(2, 0).getOrThrow()))
        @Expect(c1.contains(graph.getEdge(1, 0).getOrThrow()))
        @Expect(3, c1.size)

        c2 = cycles[1].arr
        @Expect(c2.contains(graph.getEdge(2, 3).getOrThrow()))
        @Expect(c2.contains(graph.getEdge(0, 2).getOrThrow()))
        @Expect(c2.contains(graph.getEdge(0, 3).getOrThrow()))
        @Expect(3, c2.size)

        c3 = cycles[2].arr
        @Expect(c3.contains(graph.getEdge(1, 3).getOrThrow()))
        @Expect(c3.contains(graph.getEdge(0, 1).getOrThrow()))
        @Expect(c3.contains(graph.getEdge(0, 3).getOrThrow()))
        @Expect(3, c3.size)

        var c4: ArrayList<DefaultEdge<Int64>> = cycles[3].arr
        @Expect(c4.contains(graph.getEdge(3, 4).getOrThrow()))
        @Expect(c4.contains(graph.getEdge(0, 3).getOrThrow()))
        @Expect(c4.contains(graph.getEdge(0, 2).getOrThrow()))
        @Expect(c4.contains(graph.getEdge(2, 4).getOrThrow()))
        @Expect(4, c4.size)

        @Expect(13, cb.getLength())
        @Expect(13.0, cb.getWeight())

        Graphs.addEdgeWithVertices(graph, 4, 5)

        cb = fcb.getCycleBasis()
        cycles = ArrayList<HashArrayList<DefaultEdge<Int64>>>(cb.getCycles().toArray())
        @Expect(4, cb.getCycles().size)

        c1 = cycles[0].arr
        @Expect(c1.contains(graph.getEdge(1, 2).getOrThrow()))
        @Expect(c1.contains(graph.getEdge(2, 0).getOrThrow()))
        @Expect(c1.contains(graph.getEdge(1, 0).getOrThrow()))
        @Expect(3, c1.size)

        c2 = cycles[1].arr
        @Expect(c2.contains(graph.getEdge(2, 3).getOrThrow()))
        @Expect(c2.contains(graph.getEdge(0, 2).getOrThrow()))
        @Expect(c2.contains(graph.getEdge(0, 3).getOrThrow()))
        @Expect(3, c2.size)

        c3 = cycles[2].arr
        @Expect(c3.contains(graph.getEdge(1, 3).getOrThrow()))
        @Expect(c3.contains(graph.getEdge(0, 1).getOrThrow()))
        @Expect(c3.contains(graph.getEdge(0, 3).getOrThrow()))
        @Expect(3, c3.size)

        c4 = cycles[3].arr
        @Expect(c4.contains(graph.getEdge(3, 4).getOrThrow()))
        @Expect(c4.contains(graph.getEdge(0, 3).getOrThrow()))
        @Expect(c4.contains(graph.getEdge(0, 2).getOrThrow()))
        @Expect(c4.contains(graph.getEdge(2, 4).getOrThrow()))
        @Expect(4, c4.size)

        @Expect(13, cb.getLength())
        @Expect(13.0, cb.getWeight())

        Graphs.addEdgeWithVertices(graph, 5, 2)

        cb = fcb.getCycleBasis()
        cycles = ArrayList<HashArrayList<DefaultEdge<Int64>>>(cb.getCycles().toArray())
        @Expect(5, cb.getCycles().size)

        c1 = cycles[0].arr
        @Expect(c1.contains(graph.getEdge(1, 2).getOrThrow()))
        @Expect(c1.contains(graph.getEdge(2, 0).getOrThrow()))
        @Expect(c1.contains(graph.getEdge(1, 0).getOrThrow()))
        @Expect(3, c1.size)

        c2 = cycles[1].arr
        @Expect(c2.contains(graph.getEdge(2, 3).getOrThrow()))
        @Expect(c2.contains(graph.getEdge(0, 2).getOrThrow()))
        @Expect(c2.contains(graph.getEdge(0, 3).getOrThrow()))
        @Expect(3, c2.size)

        c3 = cycles[2].arr
        @Expect(c3.contains(graph.getEdge(1, 3).getOrThrow()))
        @Expect(c3.contains(graph.getEdge(0, 1).getOrThrow()))
        @Expect(c3.contains(graph.getEdge(0, 3).getOrThrow()))
        @Expect(3, c3.size)

        c4 = cycles[3].arr
        @Expect(c4.contains(graph.getEdge(3, 4).getOrThrow()))
        @Expect(c4.contains(graph.getEdge(0, 3).getOrThrow()))
        @Expect(c4.contains(graph.getEdge(0, 2).getOrThrow()))
        @Expect(c4.contains(graph.getEdge(2, 4).getOrThrow()))
        @Expect(4, c4.size)

        var c5: ArrayList<DefaultEdge<Int64>> = cycles[4].arr
        @Expect(c5.contains(graph.getEdge(4, 5).getOrThrow()))
        @Expect(c5.contains(graph.getEdge(2, 4).getOrThrow()))
        @Expect(c5.contains(graph.getEdge(2, 5).getOrThrow()))
        @Expect(3, c5.size)

        @Expect(16, cb.getLength())
        @Expect(16.0, cb.getWeight())

        Graphs.addEdgeWithVertices(graph, 5, 6)
        Graphs.addEdgeWithVertices(graph, 6, 4)

        cb = fcb.getCycleBasis()
        cycles = ArrayList<HashArrayList<DefaultEdge<Int64>>>(cb.getCycles().toArray())
        @Expect(6, cb.getCycles().size)

        c1 = cycles[0].arr
        @Expect(c1.contains(graph.getEdge(1, 2).getOrThrow()))
        @Expect(c1.contains(graph.getEdge(2, 0).getOrThrow()))
        @Expect(c1.contains(graph.getEdge(1, 0).getOrThrow()))
        @Expect(3, c1.size)

        c2 = cycles[1].arr
        @Expect(c2.contains(graph.getEdge(2, 3).getOrThrow()))
        @Expect(c2.contains(graph.getEdge(0, 2).getOrThrow()))
        @Expect(c2.contains(graph.getEdge(0, 3).getOrThrow()))
        @Expect(3, c2.size)

        c3 = cycles[2].arr
        @Expect(c3.contains(graph.getEdge(1, 3).getOrThrow()))
        @Expect(c3.contains(graph.getEdge(0, 1).getOrThrow()))
        @Expect(c3.contains(graph.getEdge(0, 3).getOrThrow()))
        @Expect(3, c3.size)

        c4 = cycles[3].arr
        @Expect(c4.contains(graph.getEdge(3, 4).getOrThrow()))
        @Expect(c4.contains(graph.getEdge(0, 3).getOrThrow()))
        @Expect(c4.contains(graph.getEdge(0, 2).getOrThrow()))
        @Expect(c4.contains(graph.getEdge(2, 4).getOrThrow()))
        @Expect(4, c4.size)

        c5 = cycles[4].arr
        @Expect(c5.contains(graph.getEdge(4, 5).getOrThrow()))
        @Expect(c5.contains(graph.getEdge(2, 4).getOrThrow()))
        @Expect(c5.contains(graph.getEdge(2, 5).getOrThrow()))
        @Expect(3, c5.size)

        let c6: ArrayList<DefaultEdge<Int64>> = cycles[5].arr
        @Expect(c6.contains(graph.getEdge(5, 6).getOrThrow()))
        @Expect(c6.contains(graph.getEdge(5, 2).getOrThrow()))
        @Expect(c6.contains(graph.getEdge(2, 4).getOrThrow()))
        @Expect(c6.contains(graph.getEdge(4, 6).getOrThrow()))
        @Expect(4, c6.size)

        @Expect(20, cb.getLength())
        @Expect(20.0, cb.getWeight())

    }

    @TestCase
    public func testMultigraphsWithLoops()
    {
        let graph: Graph<Int64, DefaultEdge<Int64>> = Pseudograph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        Graphs.addEdgeWithVertices(graph, 0, 1)
        Graphs.addEdgeWithVertices(graph, 0, 2)
        Graphs.addEdgeWithVertices(graph, 0, 3)
        Graphs.addEdgeWithVertices(graph, 1, 2)
        Graphs.addEdgeWithVertices(graph, 2, 3)
        Graphs.addEdgeWithVertices(graph, 1, 4)
        Graphs.addEdgeWithVertices(graph, 2, 5)
        Graphs.addEdgeWithVertices(graph, 3, 6)
        Graphs.addEdgeWithVertices(graph, 4, 5)
        Graphs.addEdgeWithVertices(graph, 5, 6)
        Graphs.addEdgeWithVertices(graph, 4, 7)
        Graphs.addEdgeWithVertices(graph, 5, 8)
        Graphs.addEdgeWithVertices(graph, 6, 9)
        Graphs.addEdgeWithVertices(graph, 7, 8)
        Graphs.addEdgeWithVertices(graph, 7, 9)
        let e89_1: DefaultEdge<Int64> = graph.addEdge(8, 9).getOrThrow()
        let e89_2: DefaultEdge<Int64> = graph.addEdge(8, 9).getOrThrow()
        let e89_3: DefaultEdge<Int64> = graph.addEdge(8, 9).getOrThrow()
        let e89_4: DefaultEdge<Int64> = graph.addEdge(8, 9).getOrThrow()
        let e77_1: DefaultEdge<Int64> = graph.addEdge(7, 7).getOrThrow()
        let e77_2: DefaultEdge<Int64> = graph.addEdge(7, 7).getOrThrow()
        let e77_3: DefaultEdge<Int64> = graph.addEdge(7, 7).getOrThrow()

        let fcb: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>> = QueueBFSFundamentalCycleBasis<Int64, DefaultEdge<Int64>>(graph)
        let cb: CycleBasis<Int64, DefaultEdge<Int64>> = fcb.getCycleBasis()
        var cycles: ArrayList<HashArrayList<DefaultEdge<Int64>>> = ArrayList<HashArrayList<DefaultEdge<Int64>>>(cb.getCycles().toArray())
        @Expect(13, cb.getCycles().size)

        let c1: ArrayList<DefaultEdge<Int64>> = cycles[0].arr
        @Expect(c1.contains(graph.getEdge(0, 1).getOrThrow()))
        @Expect(c1.contains(graph.getEdge(1, 2).getOrThrow()))
        @Expect(c1.contains(graph.getEdge(2, 0).getOrThrow()))
        @Expect(3, c1.size)

        let c2: ArrayList<DefaultEdge<Int64>> = cycles[1].arr
        @Expect(c2.contains(graph.getEdge(0, 2).getOrThrow()))
        @Expect(c2.contains(graph.getEdge(0, 3).getOrThrow()))
        @Expect(c2.contains(graph.getEdge(2, 3).getOrThrow()))
        @Expect(3, c2.size)

        let c3: ArrayList<DefaultEdge<Int64>> = cycles[2].arr
        @Expect(c3.contains(graph.getEdge(0, 1).getOrThrow()))
        @Expect(c3.contains(graph.getEdge(1, 4).getOrThrow()))
        @Expect(c3.contains(graph.getEdge(4, 5).getOrThrow()))
        @Expect(c3.contains(graph.getEdge(5, 2).getOrThrow()))
        @Expect(c3.contains(graph.getEdge(2, 0).getOrThrow()))
        @Expect(5, c3.size)

        let c4: ArrayList<DefaultEdge<Int64>> = cycles[3].arr
        @Expect(c4.contains(graph.getEdge(0, 2).getOrThrow()))
        @Expect(c4.contains(graph.getEdge(2, 5).getOrThrow()))
        @Expect(c4.contains(graph.getEdge(5, 6).getOrThrow()))
        @Expect(c4.contains(graph.getEdge(6, 3).getOrThrow()))
        @Expect(c4.contains(graph.getEdge(3, 0).getOrThrow()))
        @Expect(5, c4.size)

        let c5: ArrayList<DefaultEdge<Int64>> = cycles[4].arr
        @Expect(c5.contains(graph.getEdge(0, 1).getOrThrow()))
        @Expect(c5.contains(graph.getEdge(1, 4).getOrThrow()))
        @Expect(c5.contains(graph.getEdge(4, 7).getOrThrow()))
        @Expect(c5.contains(graph.getEdge(7, 8).getOrThrow()))
        @Expect(c5.contains(graph.getEdge(8, 5).getOrThrow()))
        @Expect(c5.contains(graph.getEdge(5, 2).getOrThrow()))
        @Expect(c5.contains(graph.getEdge(2, 0).getOrThrow()))
        @Expect(7, c5.size)

        let c6: ArrayList<DefaultEdge<Int64>> = cycles[5].arr
        println(c6)
        @Expect(c6.contains(graph.getEdge(0, 1).getOrThrow()))
        @Expect(c6.contains(graph.getEdge(1, 4).getOrThrow()))
        @Expect(c6.contains(graph.getEdge(4, 7).getOrThrow()))
        @Expect(c6.contains(graph.getEdge(7, 9).getOrThrow()))
        @Expect(c6.contains(graph.getEdge(9, 6).getOrThrow()))
        @Expect(c6.contains(graph.getEdge(6, 3).getOrThrow()))
        @Expect(c6.contains(graph.getEdge(3, 0).getOrThrow()))
        @Expect(7, c6.size)

        let c7: ArrayList<DefaultEdge<Int64>> = cycles[6].arr
        println(c7)
        @Expect(c7.contains(graph.getEdge(0, 2).getOrThrow()))
        @Expect(c7.contains(graph.getEdge(2, 5).getOrThrow()))
        @Expect(c7.contains(graph.getEdge(5, 8).getOrThrow()))
        @Expect(c7.contains(e89_1))
        @Expect(c7.contains(graph.getEdge(9, 6).getOrThrow()))
        @Expect(c7.contains(graph.getEdge(6, 3).getOrThrow()))
        @Expect(c7.contains(graph.getEdge(3, 0).getOrThrow()))
        @Expect(7, c7.size)

        let c8: ArrayList<DefaultEdge<Int64>> = cycles[7].arr
        @Expect(c8.contains(graph.getEdge(0, 2).getOrThrow()))
        @Expect(c8.contains(graph.getEdge(2, 5).getOrThrow()))
        @Expect(c8.contains(graph.getEdge(5, 8).getOrThrow()))
        @Expect(c8.contains(e89_2))
        @Expect(c8.contains(graph.getEdge(9, 6).getOrThrow()))
        @Expect(c8.contains(graph.getEdge(6, 3).getOrThrow()))
        @Expect(c8.contains(graph.getEdge(3, 0).getOrThrow()))
        @Expect(7, c8.size)

        let c9: ArrayList<DefaultEdge<Int64>> = cycles[8].arr
        @Expect(c9.contains(graph.getEdge(0, 2).getOrThrow()))
        @Expect(c9.contains(graph.getEdge(2, 5).getOrThrow()))
        @Expect(c9.contains(graph.getEdge(5, 8).getOrThrow()))
        @Expect(c9.contains(e89_3))
        @Expect(c9.contains(graph.getEdge(9, 6).getOrThrow()))
        @Expect(c9.contains(graph.getEdge(6, 3).getOrThrow()))
        @Expect(c9.contains(graph.getEdge(3, 0).getOrThrow()))
        @Expect(7, c9.size)

        let c10: ArrayList<DefaultEdge<Int64>> = cycles[9].arr
        @Expect(c10.contains(graph.getEdge(0, 2).getOrThrow()))
        @Expect(c10.contains(graph.getEdge(2, 5).getOrThrow()))
        @Expect(c10.contains(graph.getEdge(5, 8).getOrThrow()))
        @Expect(c10.contains(e89_4))
        @Expect(c10.contains(graph.getEdge(9, 6).getOrThrow()))
        @Expect(c10.contains(graph.getEdge(6, 3).getOrThrow()))
        @Expect(c10.contains(graph.getEdge(3, 0).getOrThrow()))
        @Expect(7, c10.size)

        let c11: ArrayList<DefaultEdge<Int64>> = cycles[10].arr
        @Expect(c11.contains(e77_1))
        @Expect(1, c11.size)

        let c12: ArrayList<DefaultEdge<Int64>> = cycles[11].arr
        @Expect(c12.contains(e77_2))
        @Expect(1, c12.size)

        let c13: ArrayList<DefaultEdge<Int64>> = cycles[12].arr
        @Expect(c13.contains(e77_3))
        @Expect(1, c13.size)

        @Expect(61, cb.getLength())
        @Expect(61.0, cb.getWeight())

    }

    @TestCase
    public func testMultiGraphWithMultipleComponentsWithLoops()
    {
        let graph: Graph<Int64, DefaultEdge<Int64>> = Pseudograph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        graph.addVertex(0)
        graph.addVertex(1)
        graph.addVertex(2)
        graph.addEdge(0, 1)
        graph.addEdge(0, 2)
        let e12_1: DefaultEdge<Int64> = graph.addEdge(1, 2).getOrThrow()
        let e12_2: DefaultEdge<Int64> = graph.addEdge(1, 2).getOrThrow()
        let e11_1: DefaultEdge<Int64> = graph.addEdge(1, 1).getOrThrow()
        let e11_2: DefaultEdge<Int64> = graph.addEdge(1, 1).getOrThrow()
        graph.addVertex(3)
        graph.addVertex(4)
        graph.addVertex(5)
        graph.addEdge(3, 4)
        graph.addEdge(3, 5)
        let e45_1: DefaultEdge<Int64> = graph.addEdge(4, 5).getOrThrow()
        let e45_2: DefaultEdge<Int64> = graph.addEdge(4, 5).getOrThrow()
        let e55_1: DefaultEdge<Int64> = graph.addEdge(5, 5).getOrThrow()
        let e55_2: DefaultEdge<Int64> = graph.addEdge(5, 5).getOrThrow()

        let fcb: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>> = QueueBFSFundamentalCycleBasis<Int64, DefaultEdge<Int64>>(graph)
        let cb: CycleBasis<Int64, DefaultEdge<Int64>> = fcb.getCycleBasis()
        var cycles: ArrayList<HashArrayList<DefaultEdge<Int64>>> = ArrayList<HashArrayList<DefaultEdge<Int64>>>(cb.getCycles().toArray())
        @Expect(8, cb.getCycles().size)

        let c1: ArrayList<DefaultEdge<Int64>> = cycles[0].arr
        @Expect(c1.contains(graph.getEdge(0, 1).getOrThrow()))
        @Expect(c1.contains(e12_1))
        @Expect(c1.contains(graph.getEdge(2, 0).getOrThrow()))
        @Expect(3, c1.size)

        let c2: ArrayList<DefaultEdge<Int64>> = cycles[1].arr
        @Expect(c2.contains(graph.getEdge(0, 1).getOrThrow()))
        @Expect(c2.contains(e12_2))
        @Expect(c2.contains(graph.getEdge(2, 0).getOrThrow()))
        @Expect(3, c2.size)

        let c3: ArrayList<DefaultEdge<Int64>> = cycles[2].arr
        @Expect(c3.contains(e11_1))
        @Expect(1, c3.size)

        let c4: ArrayList<DefaultEdge<Int64>> = cycles[3].arr
        @Expect(c4.contains(e11_2))
        @Expect(1, c4.size)

        let c5: ArrayList<DefaultEdge<Int64>> = cycles[4].arr
        @Expect(c5.contains(graph.getEdge(3, 4).getOrThrow()))
        @Expect(c5.contains(e45_1))
        @Expect(c5.contains(graph.getEdge(5, 3).getOrThrow()))
        @Expect(3, c5.size)

        let c6: ArrayList<DefaultEdge<Int64>> = cycles[5].arr
        @Expect(c6.contains(graph.getEdge(3, 4).getOrThrow()))
        @Expect(c6.contains(e45_2))
        @Expect(c6.contains(graph.getEdge(5, 3).getOrThrow()))
        @Expect(3, c6.size)

        let c7: ArrayList<DefaultEdge<Int64>> = cycles[6].arr
        @Expect(c7.contains(e55_1))
        @Expect(1, c7.size)

        let c8: ArrayList<DefaultEdge<Int64>> = cycles[7].arr
        @Expect(c8.contains(e55_2))
        @Expect(1, c8.size)

        @Expect(16, cb.getLength())
        @Expect(16.0, cb.getWeight())

    }

    @TestCase
    public func testTwoParallelEdges()
    {
        let graph: Graph<Int64, DefaultEdge<Int64>> = Pseudograph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        graph.addVertex(0)
        graph.addVertex(1)
        let e1: DefaultEdge<Int64> = graph.addEdge(0, 1).getOrThrow()
        let e2: DefaultEdge<Int64> = graph.addEdge(0, 1).getOrThrow()

        let fcb: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>> = QueueBFSFundamentalCycleBasis<Int64, DefaultEdge<Int64>>(graph)
        let cb: CycleBasis<Int64, DefaultEdge<Int64>> = fcb.getCycleBasis()
        var cycles: ArrayList<HashArrayList<DefaultEdge<Int64>>> = ArrayList<HashArrayList<DefaultEdge<Int64>>>(cb.getCycles().toArray())
        @Expect(1, cb.getCycles().size)

        let c1: ArrayList<DefaultEdge<Int64>> = cycles[0].arr
        @Expect(c1.contains(e1))
        @Expect(c1.contains(e2))
        @Expect(2, c1.size)

        @Expect(2, cb.getLength())
        @Expect(2.0, cb.getWeight())
    }

    @TestCase
    public func testMoreParallelEdges()
    {
        let graph: Graph<Int64, DefaultEdge<Int64>> = Pseudograph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        graph.addVertex(0)
        graph.addVertex(1)
        graph.addVertex(2)
        graph.addVertex(3)
        let e01_1: DefaultEdge<Int64> = graph.addEdge(0, 1).getOrThrow()
        let e01_2: DefaultEdge<Int64> = graph.addEdge(0, 1).getOrThrow()
        let e12: DefaultEdge<Int64> = graph.addEdge(1, 2).getOrThrow()
        let e23_1: DefaultEdge<Int64> = graph.addEdge(2, 3).getOrThrow()
        let e23_2: DefaultEdge<Int64> = graph.addEdge(2, 3).getOrThrow()
        let e30: DefaultEdge<Int64> = graph.addEdge(3, 0).getOrThrow()

        let fcb: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>> = QueueBFSFundamentalCycleBasis<Int64, DefaultEdge<Int64>>(graph)
        let cb: CycleBasis<Int64, DefaultEdge<Int64>> = fcb.getCycleBasis()
        var cycles: ArrayList<HashArrayList<DefaultEdge<Int64>>> = ArrayList<HashArrayList<DefaultEdge<Int64>>>(cb.getCycles().toArray())
        @Expect(3, cb.getCycles().size)

        let c1: ArrayList<DefaultEdge<Int64>> = cycles[0].arr
        @Expect(c1.contains(e01_2))
        @Expect(c1.contains(e01_1))
        @Expect(2, c1.size)

        let c2: ArrayList<DefaultEdge<Int64>> = cycles[1].arr
        @Expect(c2.contains(e23_1))
        @Expect(c2.contains(e30))
        @Expect(c2.contains(e01_1))
        @Expect(c2.contains(e12))
        @Expect(4, c2.size)

        let c3: ArrayList<DefaultEdge<Int64>> = cycles[2].arr
        @Expect(c3.contains(e23_2))
        @Expect(c3.contains(e30))
        @Expect(c3.contains(e01_1))
        @Expect(c3.contains(e12))
        @Expect(4, c3.size)

        @Expect(10, cb.getLength())
        @Expect(10.0, cb.getWeight())
    }

    @TestCase
    public func testZeroCycleSpaceDimension()
    {
        let graph: Graph<Int64, DefaultEdge<Int64>> = Pseudograph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        graph.addVertex(0)
        graph.addVertex(1)
        graph.addVertex(2)
        graph.addVertex(3)
        graph.addEdge(0, 1)
        graph.addEdge(2, 3)

        let fcb: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>> = QueueBFSFundamentalCycleBasis<Int64, DefaultEdge<Int64>>(graph)
        let cb: CycleBasis<Int64, DefaultEdge<Int64>> = fcb.getCycleBasis()
        @Expect(0, cb.getCycles().size)
        @Expect(0, cb.getLength())
        @Expect(0.0, cb.getWeight())
    }

    @TestCase
    public func testEmptyGraph()
    {
        let graph: Graph<Int64, DefaultEdge<Int64>> = Pseudograph<Int64, DefaultEdge<Int64>>({=> DefaultEdge<Int64>()})
        let fcb: CycleBasisAlgorithm<Int64, DefaultEdge<Int64>> = QueueBFSFundamentalCycleBasis<Int64, DefaultEdge<Int64>>(graph)
        let cb: CycleBasis<Int64, DefaultEdge<Int64>> = fcb.getCycleBasis()
        @Expect(0, cb.getCycles().size)
        @Expect(0, cb.getLength())
        @Expect(0.0, cb.getWeight())
    }
}