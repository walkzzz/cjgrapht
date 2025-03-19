package cjgrapht.test.alg.shortestpath

import cjgrapht.alg.shortestpath.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class BFSShortestPathTest {
    static const V1: String = "v1";
    static const V2: String = "v2";
    static const V3: String = "v3";
    static const V4: String = "v4";
    static const V5: String = "v5";

    var e12: ?DefaultEdge<String>
    var e13: ?DefaultEdge<String>
    var e35: ?DefaultEdge<String>
    var e24: ?DefaultEdge<String>
    var e45: ?DefaultEdge<String>

    protected BFSShortestPathTest() {
        e12 = None
        e13 = None
        e35 = None
        e24 = None
        e45 = None
    }

    protected func create(): Graph<String, DefaultEdge<String>> {
        let g = DefaultDirectedGraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()});
        g.addVertex(V1);
        g.addVertex(V2);
        g.addVertex(V3);
        g.addVertex(V4);
        g.addVertex(V5);

        e12 = Graphs.addEdgeWithVertices(g, V1, V2)

        e13 = Graphs.addEdgeWithVertices(g, V1, V3)

        e24 = Graphs.addEdgeWithVertices(g, V2, V4)

        e35 = Graphs.addEdgeWithVertices(g, V3, V5)

        e45 = Graphs.addEdgeWithVertices(g, V4, V5)

        return g;
    }

    @TestCase
    public func testPathBetween() {
        let g: Graph<String, DefaultEdge<String>> = create();

        let list = ArrayList<DefaultEdge<String>>();

        let path1 = BFSShortestPath<String, DefaultEdge<String>>.findPathBetween(g, V1, V2);
        list.append(e12.getOrThrow());
        @Expect(path1.getOrThrow().getEdgeList(), list) // [e12]

        let path2 = BFSShortestPath<String, DefaultEdge<String>>.findPathBetween(g, V1, V4);
        list.append(e24.getOrThrow());
        @Expect(path2.getOrThrow().getEdgeList(), list) // [e12, e24]

        list.clear();
        let path3 = BFSShortestPath<String, DefaultEdge<String>>.findPathBetween(g, V1, V5);
        list.append(e13.getOrThrow());
        list.append(e35.getOrThrow());
        @Expect(path3.getOrThrow().getEdgeList(), list) // [e13, e35]

        list.clear();
        let path4 = BFSShortestPath<String, DefaultEdge<String>>.findPathBetween(g, V4, V3);
        @Expect(path4.isNone()) // null

    }

    @TestCase
    public func testAllPaths() {
        let g: Graph<String, DefaultEdge<String>> = create();

        // V1作为起点，寻找到其他点的最短路径
        let tree = BFSShortestPath<String, DefaultEdge<String>>(g).getPaths(V1);
        let list = ArrayList<DefaultEdge<String>>();

        let path1 = tree.getPath(V1).getOrThrow().getEdgeList();
        @Expect(path1, list) // []

        let path2 = tree.getPath(V2).getOrThrow().getEdgeList();
        list.append(e12.getOrThrow());
        @Expect(path2, list) // [e12]

        let path3 = tree.getPath(V3).getOrThrow().getEdgeList();
        list.clear();
        list.append(e13.getOrThrow());
        @Expect(path3, list) // [e13]

        let path4 = tree.getPath(V4).getOrThrow().getEdgeList();
        list.clear();
        list.append(e12.getOrThrow());
        list.append(e24.getOrThrow());
        @Expect(path4, list) // [e12, e24]

        let path5 = tree.getPath(V5).getOrThrow().getEdgeList();
        list.clear();
        list.append(e13.getOrThrow());
        list.append(e35.getOrThrow());
        @Expect(path5, list) // [e13, e35]

    }
}
