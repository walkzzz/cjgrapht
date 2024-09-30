package cjgrapht.test.graph

import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.graph.*

@Test
public class WeightedGraphTest {
    @TestCase
    public func testDefaultWeightedEdge(): Unit {
        var g: WeightedPseudograph<Int64, DefaultWeightedEdge<String>> = WeightedPseudograph<Int64, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()})
        g.addVertex(1);
        g.addVertex(2);
        var eOption: ?DefaultWeightedEdge<String> = g.addEdge(1, 2);
        var e = eOption.getOrThrow();
        @Expect(g.getEdgeWeight(e),1.0)
        g.setEdgeWeight(e, 3.0);
        @Expect(g.getEdgeWeight(e),3.0)
    }
    @TestCase
    public func testStringAsWeightedEdge(): Unit {
        var g: WeightedPseudograph<Int64, String> = WeightedPseudograph<Int64, String>({=> String()})
        g.addVertex(1);
        g.addVertex(2);
        var eOption: ?String = g.addEdge(1, 2);
        var e = eOption.getOrThrow();
        @Expect(g.addEdge(1, 2, "1-2"))
        @Expect(g.getEdgeWeight("1-2"), 1.0)
        g.setEdgeWeight("1-2", 3.0);
        @Expect(g.getEdgeWeight("1-2"), 3.0)
        @Expect(g.containsEdge("1-2"))
        g.removeEdge("1-2");
        @Expect(g.containsEdge("1-2"),false)
    }
    @TestCase
    public func testInvalidEdgeOnWeightedGraph(): Unit {
        var g: WeightedPseudograph<Int64, String> = WeightedPseudograph<Int64, String>({=> String()})
        @ExpectThrows(
            g.getEdgeWeight("1-2");
        )
    }
    @TestCase
    public func testInvalidEdgeOnWeightedGraphSet(): Unit {
        var g: WeightedPseudograph<Int64, String> = WeightedPseudograph<Int64, String>({=> String()})
        @ExpectThrows(
            g.setEdgeWeight("1-2", 2.0);
        )
    }

    //这个原代码没做测试
    public func testInvalidEdgeOnUnweightedGraph(): Unit
    {
        var g: WeightedPseudograph<Int64, String> = WeightedPseudograph<Int64, String>({=> String()})
        @Expect(1.0, g.getEdgeWeight("1-2"));
    }
    @TestCase
    public func testDefaultEdgeOnWeightedGraphs(): Unit
    {
        var g: WeightedPseudograph<Int64, DefaultEdge<String>> = WeightedPseudograph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        g.addVertex(1);
        g.addVertex(2);
        var eOption: ?DefaultEdge<String> = g.addEdge(1, 2);
        var e = eOption.getOrThrow();
        @Expect(g.getEdgeWeight(e), 1.0);
        g.setEdgeWeight(e, 3.0);
        @Expect(g.getEdgeWeight(e), 3.0);
        @Expect(1, g.getEdgeSource(e));
        @Expect(2, g.getEdgeTarget(e));
    }
}
