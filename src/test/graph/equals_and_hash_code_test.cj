package cjgrapht.test.graph

import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.graph.*

@Test
public class EqualsAndHashCodeTest {
    private var v1: String = "v1";
    private var v2: String = "v2";
    private var v3: String = "v3";
    private var v4: String = "v4";

    @TestCase
    public func testDefaultDirectedGraph(): Unit {
        var g1: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()});
        g1.addVertex(v1);
        g1.addVertex(v2);
        g1.addVertex(v3);
        g1.addVertex(v4);
        var e12: DefaultEdge<String> = g1.addEdge(v1, v2).getOrThrow();
        var e23: DefaultEdge<String> = g1.addEdge(v2, v3).getOrThrow();
        var e31: DefaultEdge<String> = g1.addEdge(v3, v1).getOrThrow();

        var g2: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()});
        g2.addVertex(v4);
        g2.addVertex(v3);
        g2.addVertex(v2);
        g2.addVertex(v1);
        g2.addEdge(v3, v1, e31);
        g2.addEdge(v2, v3, e23);
        g2.addEdge(v1, v2, e12);

        var g3: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()});
        g3.addVertex(v4);
        g3.addVertex(v3);
        g3.addVertex(v2);
        g3.addVertex(v1);
        g3.addEdge(v3, v1, e31);
        g3.addEdge(v2, v3, e23);

        //TODO
    }
}
