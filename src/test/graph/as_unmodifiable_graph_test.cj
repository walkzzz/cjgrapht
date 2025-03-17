package cjgrapht.test.graph

import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.graph.*

@Test
public class AsUnmodifiableGraphTest {
    private var loop: ?DefaultWeightedEdge<String> = unsafe { zeroValue<?DefaultWeightedEdge<String>>() }
    private var e12: ?DefaultWeightedEdge<String> = unsafe { zeroValue<?DefaultWeightedEdge<String>>() }
    private var e23: ?DefaultWeightedEdge<String> = unsafe { zeroValue<?DefaultWeightedEdge<String>>() }
    private var e24: ?DefaultWeightedEdge<String> = unsafe { zeroValue<?DefaultWeightedEdge<String>>() }
    private var v1: String = "v1";
    private var v2: String = "v2";
    private var v3: String = "v3";
    private var v4: String = "v4";
    private var baseGraph: Graph<String, DefaultWeightedEdge<String>> = unsafe {
        zeroValue<Graph<String, DefaultWeightedEdge<String>>>()
    }
    private var unmodifiableGraph: Graph<String, DefaultWeightedEdge<String>> = unsafe {
        zeroValue<Graph<String, DefaultWeightedEdge<String>>>()
    }

    @BeforeEach
    public func setUp(): Unit {
        baseGraph = DefaultUndirectedWeightedGraph<String, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})
        baseGraph.addVertex(v1);
        baseGraph.addVertex(v2);
        baseGraph.addVertex(v3);
        baseGraph.addVertex(v4);
        e12 = Graphs<String, DefaultWeightedEdge<String>>.addEdge(baseGraph, v1, v2, 6.0)
        e23 = Graphs<String, DefaultWeightedEdge<String>>.addEdge(baseGraph, v2, v3, 456.0)
        e24 = Graphs<String, DefaultWeightedEdge<String>>.addEdge(baseGraph, v2, v4, 0.587)
        loop = Graphs<String, DefaultWeightedEdge<String>>.addEdge(baseGraph, v4, v4, 6781234453486.0)
        this.unmodifiableGraph = AsUnmodifiableGraph<String, DefaultWeightedEdge<String>>(this.baseGraph)
    }

    // 空值测试，仓颉默认不空
    @TestCase
    public func testAddEdge(): Unit {
        let _ = @ExpectThrows[UnsupportedException](unmodifiableGraph.addEdge(v3, v4))
        let e34 = DefaultWeightedEdge<String>();
        e34.source = v3
        e34.target = v4
        e34.weight = 2.0
        let _ = @ExpectThrows[UnsupportedException](unmodifiableGraph.addEdge(v3, v4, e34))
    }

    @TestCase
    public func testAddVertex(): Unit {
        let _ = @ExpectThrows[UnsupportedException](unmodifiableGraph.addVertex())
        let _ = @ExpectThrows[UnsupportedException](unmodifiableGraph.addVertex("v5"))
    }

    @TestCase
    public func testSetEdgeWeight(): Unit {
        let _ = @ExpectThrows[UnsupportedException](unmodifiableGraph.setEdgeWeight(v1, v2, 0.0))
        @Expect(6.0, baseGraph.getEdgeWeight(e12.getOrThrow()))
    }
}
