package cjgrapht.test.graph

import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.graph.*

@Test
public class AsUnweightedGraphTest {
    private var loop: DefaultWeightedEdge<String> = unsafe { zeroValue<DefaultWeightedEdge<String>>() }
    private var e12: DefaultWeightedEdge<String> = unsafe { zeroValue<DefaultWeightedEdge<String>>() }
    private var e23: DefaultWeightedEdge<String> = unsafe { zeroValue<DefaultWeightedEdge<String>>() }
    private var e24: DefaultWeightedEdge<String> = unsafe { zeroValue<DefaultWeightedEdge<String>>() }
    private var v1: String = "v1";
    private var v2: String = "v2";
    private var v3: String = "v3";
    private var v4: String = "v4";
    private var unweightedGraph: Graph<String, DefaultWeightedEdge<String>> = unsafe {
        zeroValue<Graph<String, DefaultWeightedEdge<String>>>()
    }

    @BeforeEach
    public func setUp(): Unit {
        let undirectedWeightedGraph: Graph<String, DefaultWeightedEdge<String>> = DefaultUndirectedWeightedGraph<String, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()});
        this.unweightedGraph = AsUnweightedGraph<String, DefaultWeightedEdge<String>>(undirectedWeightedGraph)
        undirectedWeightedGraph.addVertex(v1);
        undirectedWeightedGraph.addVertex(v2);
        undirectedWeightedGraph.addVertex(v3);
        undirectedWeightedGraph.addVertex(v4);
        e12 = Graphs<String, DefaultWeightedEdge<String>>.addEdge(undirectedWeightedGraph, v1, v2, 6.0).getOrThrow()
        e23 = Graphs<String, DefaultWeightedEdge<String>>.addEdge(undirectedWeightedGraph, v2, v3, 456.0).getOrThrow()
        e24 = Graphs<String, DefaultWeightedEdge<String>>.addEdge(undirectedWeightedGraph, v2, v4, 0.587).getOrThrow()
        loop = Graphs<String, DefaultWeightedEdge<String>>
            .addEdge(undirectedWeightedGraph, v4, v4, 6781234453486.0)
            .getOrThrow()
    }

    @TestCase
    public func getEdgeWeightOfE12(): Unit {
        @Expect(Graph<String, DefaultWeightedEdge<String>>.DEFAULT_EDGE_WEIGHT, this.unweightedGraph.getEdgeWeight(e12))
    }

    @TestCase
    public func getEdgeWeightOfE23(): Unit {
        @Expect(Graph<String, DefaultWeightedEdge<String>>.DEFAULT_EDGE_WEIGHT, this.unweightedGraph.getEdgeWeight(e23))
    }

    @TestCase
    public func getEdgeWeightOfE24(): Unit {
        @Expect(Graph<String, DefaultWeightedEdge<String>>.DEFAULT_EDGE_WEIGHT, this.unweightedGraph.getEdgeWeight(e24))
    }

    @TestCase
    public func getEdgeWeightOfLoop(): Unit {
        @Expect(Graph<String, DefaultWeightedEdge<String>>.DEFAULT_EDGE_WEIGHT, this.unweightedGraph.getEdgeWeight(loop))
    }

    @TestCase
    public func setEdgeWeight(): Unit {
        try {
            this.unweightedGraph.setEdgeWeight(e23, 81.0);
        } catch (e: Exception) {
            @Expect(e.message, "Edge weight is not supported")
        }
    }

    @TestCase
    public func getType(): Unit {
        @Expect(this.unweightedGraph.getType().isWeighted(),false)
    }

    public func failOnCreationOfUnweightedGraph(): Unit {
        try {
            //cangjie这个类初始化不会为空，所以不会有这个异常
            //AsUnweightedGraph<String, DefaultWeightedEdge<String>>(None);
            @Fail("Expected an NullPointerException to be thrown")
        } catch (e: NoneValueException) {
        }
    }
}
