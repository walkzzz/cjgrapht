package cjgrapht.test.graph

import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*

@Test
public class AsGraphUnionTest {
    private let v0: String = "v0"
    private let v1: String = "v1"
    private let v2: String = "v2"
    private let v3: String = "v3"
    private let v4: String = "v4"

    private let e1: DefaultWeightedEdge<String> = DefaultWeightedEdge<String>()
    private let e2: DefaultWeightedEdge<String> = DefaultWeightedEdge<String>()
    private let e3: DefaultWeightedEdge<String> = DefaultWeightedEdge<String>()
    private let e4: DefaultWeightedEdge<String> = DefaultWeightedEdge<String>()
    private let e5: DefaultWeightedEdge<String> = DefaultWeightedEdge<String>()
    private let e6: DefaultWeightedEdge<String> = DefaultWeightedEdge<String>()
    private let e7: DefaultWeightedEdge<String> = DefaultWeightedEdge<String>()
    private let e8: DefaultWeightedEdge<String> = DefaultWeightedEdge<String>()

    private let undirectedGraph1: Graph<String, DefaultWeightedEdge<String>> = WeightedPseudograph<String, DefaultWeightedEdge<String>>(
        {=> DefaultWeightedEdge<String>()})
    private let undirectedGraph2: Graph<String, DefaultWeightedEdge<String>> = WeightedPseudograph<String, DefaultWeightedEdge<String>>(
        {=> DefaultWeightedEdge<String>()})

    private let directedGraph1: Graph<String, DefaultWeightedEdge<String>> = DirectedPseudograph<String, DefaultWeightedEdge<String>>(
        {=> DefaultWeightedEdge<String>()})
    private let directedGraph2: Graph<String, DefaultWeightedEdge<String>> = DirectedPseudograph<String, DefaultWeightedEdge<String>>(
        {=> DefaultWeightedEdge<String>()})

    @BeforeEach
    public func setUp() {
        Graphs.addAllVertices(undirectedGraph1, ArrayList<String>([v0, v1, v4]))
        Graphs.addAllVertices(undirectedGraph2, ArrayList<String>([v1, v2, v3, v4]))
        Graphs.addAllVertices(directedGraph1, ArrayList<String>([v0, v1, v4]))
        Graphs.addAllVertices(directedGraph2, ArrayList<String>([v1, v2, v3, v4]))

        undirectedGraph1.addEdge(v0, v1, e1)
        undirectedGraph1.addEdge(v1, v4, e2)
        undirectedGraph1.addEdge(v4, v0, e3)
        undirectedGraph1.addEdge(v4, v4, e8)

        directedGraph1.addEdge(v0, v1, e1)
        directedGraph1.addEdge(v1, v4, e2)
        directedGraph1.addEdge(v4, v0, e3)
        directedGraph1.addEdge(v4, v4, e8)

        undirectedGraph2.addEdge(v4, v1, e7)
        undirectedGraph2.addEdge(v1, v2, e4)
        undirectedGraph2.addEdge(v2, v3, e5)
        undirectedGraph2.addEdge(v3, v4, e6)

        directedGraph2.addEdge(v4, v1, e7)
        directedGraph2.addEdge(v1, v2, e4)
        directedGraph2.addEdge(v2, v3, e5)
        directedGraph2.addEdge(v3, v4, e6)
    }

    @TestCase
    public func testUndirectedGraphUnion(): Unit {
        let graphUnion: Graph<String, DefaultWeightedEdge<String>> = AsGraphUnion<String, DefaultWeightedEdge<String>>(
            undirectedGraph1, undirectedGraph2)

        @Expect(graphUnion.getType().isUndirected())
        @Expect(graphUnion.getType().isWeighted())
        @Expect(!graphUnion.getType().isModifiable())

        @Expect(graphUnion.vertexSet().containsAll([v0, v1, v2, v3, v4]))
        @Expect(graphUnion.edgeSet().containsAll([e1, e2, e3, e4, e5, e6, e7, e8]))

        @Expect(graphUnion.edgesOf(v0).containsAll([e1, e3]))
        @Expect(graphUnion.edgesOf(v1).containsAll([e1, e2, e4, e7]))
        @Expect(graphUnion.edgesOf(v2).containsAll([e4, e5]))
        @Expect(graphUnion.edgesOf(v3).containsAll([e5, e6]))
        @Expect(graphUnion.edgesOf(v4).containsAll([e2, e3, e6, e7, e8]))

        @Expect(2, graphUnion.degreeOf(v0))
        @Expect(4, graphUnion.degreeOf(v1))
        @Expect(2, graphUnion.degreeOf(v2))
        @Expect(2, graphUnion.degreeOf(v3))
        @Expect(6, graphUnion.degreeOf(v4))

        @Expect(graphUnion.incomingEdgesOf(v0).containsAll([e1, e3]))
        @Expect(graphUnion.incomingEdgesOf(v1).containsAll([e1, e2, e4, e7]))
        @Expect(graphUnion.incomingEdgesOf(v2).containsAll([e4, e5]))
        @Expect(graphUnion.incomingEdgesOf(v3).containsAll([e5, e6]))
        @Expect(graphUnion.incomingEdgesOf(v4).containsAll([e2, e3, e6, e7, e8]))

        @Expect(2, graphUnion.inDegreeOf(v0))
        @Expect(4, graphUnion.inDegreeOf(v1))
        @Expect(2, graphUnion.inDegreeOf(v2))
        @Expect(2, graphUnion.inDegreeOf(v3))
        @Expect(6, graphUnion.inDegreeOf(v4))

        @Expect(graphUnion.outgoingEdgesOf(v0).containsAll([e1, e3]))
        @Expect(graphUnion.outgoingEdgesOf(v1).containsAll([e1, e2, e4, e7]))
        @Expect(graphUnion.outgoingEdgesOf(v2).containsAll([e4, e5]))
        @Expect(graphUnion.outgoingEdgesOf(v3).containsAll([e5, e6]))
        @Expect(graphUnion.outgoingEdgesOf(v4).containsAll([e2, e3, e6, e7, e8]))

        @Expect(2, graphUnion.outDegreeOf(v0))
        @Expect(4, graphUnion.outDegreeOf(v1))
        @Expect(2, graphUnion.outDegreeOf(v2))
        @Expect(2, graphUnion.outDegreeOf(v3))
        @Expect(6, graphUnion.outDegreeOf(v4))

        @Expect(graphUnion.getEdge(v1, v4) == e2)
        @Expect(graphUnion.getEdge(v4, v1) == e2)
    }

    @TestCase
    public func testDirectedGraphUnion(): Unit {
        let graphUnion: Graph<String, DefaultWeightedEdge<String>> = AsGraphUnion<String, DefaultWeightedEdge<String>>(
            directedGraph1, directedGraph2);

        @Expect(graphUnion.getType().isDirected())
        @Expect(graphUnion.getType().isWeighted())
        @Expect(!graphUnion.getType().isModifiable())

        @Expect(graphUnion.vertexSet().containsAll([v0, v1, v2, v3, v4]))
        @Expect(graphUnion.edgeSet().containsAll([e1, e2, e3, e4, e5, e6, e7, e8]))

        @Expect(graphUnion.edgesOf(v0).containsAll([e1, e3]))
        @Expect(graphUnion.edgesOf(v1).containsAll([e1, e2, e4, e7]))
        @Expect(graphUnion.edgesOf(v2).containsAll([e4, e5]))
        @Expect(graphUnion.edgesOf(v3).containsAll([e5, e6]))
        @Expect(graphUnion.edgesOf(v4).containsAll([e2, e3, e6, e7, e8]))

        @Expect(2, graphUnion.degreeOf(v0))
        @Expect(4, graphUnion.degreeOf(v1))
        @Expect(2, graphUnion.degreeOf(v2))
        @Expect(2, graphUnion.degreeOf(v3))
        @Expect(6, graphUnion.degreeOf(v4))

        @Expect(graphUnion.incomingEdgesOf(v0).contains(e3))
        @Expect(graphUnion.incomingEdgesOf(v1).containsAll([e1, e7]))
        @Expect(graphUnion.incomingEdgesOf(v2).contains(e4))
        @Expect(graphUnion.incomingEdgesOf(v3).contains(e5))
        @Expect(graphUnion.incomingEdgesOf(v4).containsAll([e2, e6, e8]))

        @Expect(1, graphUnion.inDegreeOf(v0))
        @Expect(2, graphUnion.inDegreeOf(v1))
        @Expect(1, graphUnion.inDegreeOf(v2))
        @Expect(1, graphUnion.inDegreeOf(v3))
        @Expect(3, graphUnion.inDegreeOf(v4))

        @Expect(graphUnion.outgoingEdgesOf(v0).contains(e1))
        @Expect(graphUnion.outgoingEdgesOf(v1).containsAll([e2, e4]))
        @Expect(graphUnion.outgoingEdgesOf(v2).contains(e5))
        @Expect(graphUnion.outgoingEdgesOf(v3).contains(e6))
        @Expect(graphUnion.outgoingEdgesOf(v4).containsAll([e3, e7, e8]))

        @Expect(1, graphUnion.outDegreeOf(v0))
        @Expect(2, graphUnion.outDegreeOf(v1))
        @Expect(1, graphUnion.outDegreeOf(v2))
        @Expect(1, graphUnion.outDegreeOf(v3))
        @Expect(3, graphUnion.outDegreeOf(v4))

        @Expect(!directedGraph1.containsEdge(v4, v1))
        @Expect(!directedGraph2.containsEdge(v1, v4))
        @Expect(graphUnion.getEdge(v1, v4) == e2)
        @Expect(graphUnion.getEdge(v4, v1) == e7)
    }

    @TestCase
    public func testMixedGraphUnion(): Unit {
        let graphUnion: Graph<String, DefaultWeightedEdge<String>> = AsGraphUnion<String, DefaultWeightedEdge<String>>(
            undirectedGraph1, directedGraph2)

        @Expect(graphUnion.getType().isMixed())
        @Expect(graphUnion.getType().isWeighted())
        @Expect(!graphUnion.getType().isModifiable())

        @Expect(graphUnion.vertexSet().containsAll([v0, v1, v2, v3, v4]))
        @Expect(graphUnion.edgeSet().containsAll([e1, e2, e3, e4, e5, e6, e7, e8]))

        @Expect(graphUnion.edgesOf(v0).containsAll([e1, e3]))
        @Expect(graphUnion.edgesOf(v1).containsAll([e1, e2, e4, e7]))
        @Expect(graphUnion.edgesOf(v2).containsAll([e4, e5]))
        @Expect(graphUnion.edgesOf(v3).containsAll([e5, e6]))
        @Expect(graphUnion.edgesOf(v4).containsAll([e2, e3, e6, e7, e8]))

        @Expect(2, graphUnion.degreeOf(v0))
        @Expect(4, graphUnion.degreeOf(v1))
        @Expect(2, graphUnion.degreeOf(v2))
        @Expect(2, graphUnion.degreeOf(v3))
        @Expect(6, graphUnion.degreeOf(v4))

        @Expect(graphUnion.incomingEdgesOf(v0).containsAll([e1, e3]))
        @Expect(graphUnion.incomingEdgesOf(v1).containsAll([e1, e2, e7]))
        @Expect(graphUnion.incomingEdgesOf(v2).contains(e4))
        @Expect(graphUnion.incomingEdgesOf(v3).contains(e5))
        @Expect(graphUnion.incomingEdgesOf(v4).containsAll([e2, e3, e6, e8]))

        @Expect(2, graphUnion.inDegreeOf(v0))
        @Expect(3, graphUnion.inDegreeOf(v1))
        @Expect(1, graphUnion.inDegreeOf(v2))
        @Expect(1, graphUnion.inDegreeOf(v3))
        @Expect(5, graphUnion.inDegreeOf(v4))

        @Expect(graphUnion.outgoingEdgesOf(v0).containsAll([e1, e3]))
        @Expect(graphUnion.outgoingEdgesOf(v1).containsAll([e1, e2, e4]))
        @Expect(graphUnion.outgoingEdgesOf(v2).contains(e5))
        @Expect(graphUnion.outgoingEdgesOf(v3).contains(e6))
        @Expect(graphUnion.outgoingEdgesOf(v4).containsAll([e2, e3, e7, e8]))

        @Expect(2, graphUnion.outDegreeOf(v0))
        @Expect(3, graphUnion.outDegreeOf(v1))
        @Expect(1, graphUnion.outDegreeOf(v2))
        @Expect(1, graphUnion.outDegreeOf(v3))
        @Expect(5, graphUnion.outDegreeOf(v4))

        @Expect(graphUnion.containsEdge(v0, v1))
        @Expect(graphUnion.containsEdge(v1, v0))
        @Expect(graphUnion.containsEdge(v3, v4))
        @Expect(!graphUnion.containsEdge(v4, v3))
    }

    @TestCase
    public func testWeightCombiner(): Unit {
        let g1: SimpleWeightedGraph<Int64, DefaultWeightedEdge<Int64>> = SimpleWeightedGraph<Int64, DefaultWeightedEdge<Int64>>(
            {=> DefaultWeightedEdge<Int64>()})

        Graphs.addAllVertices(g1, ArrayList<Int64>([0, 1]))
        let edge: DefaultWeightedEdge<Int64> = g1.addEdge(0, 1).getOrThrow()
        g1.setEdgeWeight(edge, 10.0)

        let g2: SimpleWeightedGraph<Int64, DefaultWeightedEdge<Int64>> = SimpleWeightedGraph<Int64, DefaultWeightedEdge<Int64>>(
            {=> DefaultWeightedEdge<Int64>()})

        Graphs.addAllVertices(g2, ArrayList<Int64>([0, 1]))
        g2.addEdge(0, 1, edge)

        let weightMap: Map<DefaultWeightedEdge<Int64>, Float64> = HashMap<DefaultWeightedEdge<Int64>, Float64>()
        weightMap.put(edge, 20.0)
        let g2Masked: Graph<Int64, DefaultWeightedEdge<Int64>> = AsWeightedGraph<Int64, DefaultWeightedEdge<Int64>>(g2,
            weightMap)

        let graphUnionSum: Graph<Int64, DefaultWeightedEdge<Int64>> = AsGraphUnion<Int64, DefaultWeightedEdge<Int64>>(
            g1, g2Masked, WeightCombiner.SUM)
        @Expect(30.0, graphUnionSum.getEdgeWeight(edge))

        let graphUnionFirst: Graph<Int64, DefaultWeightedEdge<Int64>> = AsGraphUnion<Int64, DefaultWeightedEdge<Int64>>(
            g1, g2Masked, WeightCombiner.FIRST)
        @Expect(10.0, graphUnionFirst.getEdgeWeight(edge))

        let graphUnionSecond: Graph<Int64, DefaultWeightedEdge<Int64>> = AsGraphUnion<Int64, DefaultWeightedEdge<Int64>>(
            g1, g2Masked, WeightCombiner.SECOND)
        @Expect(20.0, graphUnionSecond.getEdgeWeight(edge))

        let graphUnionMax: Graph<Int64, DefaultWeightedEdge<Int64>> = AsGraphUnion<Int64, DefaultWeightedEdge<Int64>>(
            g1, g2Masked, WeightCombiner.MAX)
        @Expect(20.0, graphUnionMax.getEdgeWeight(edge))

        let graphUnionMin: Graph<Int64, DefaultWeightedEdge<Int64>> = AsGraphUnion<Int64, DefaultWeightedEdge<Int64>>(
            g1, g2Masked, WeightCombiner.MIN)
        @Expect(10.0, graphUnionMin.getEdgeWeight(edge))

        let graphUnionMult: Graph<Int64, DefaultWeightedEdge<Int64>> = AsGraphUnion<Int64, DefaultWeightedEdge<Int64>>(
            g1, g2Masked, WeightCombiner.MULT)
        @Expect(200.0, graphUnionMult.getEdgeWeight(edge))

        @Expect(10.0, g1.getEdgeWeight(edge))
        @Expect(10.0, g2.getEdgeWeight(edge))
        @Expect(20.0, g2Masked.getEdgeWeight(edge))
    }
}
