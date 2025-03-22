package cjgrapht.test.alg.shortestpath

import cjgrapht.alg.shortestpath.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.mock.*
import std.unittest.mock.mockmacro.*
import std.unittest.testmacro.*

@Test
public class ListMuListMultiObjectiveSingleSourcePathsImplTest {
    
    static let v1 = "v1";
    static let v2 = "v2";
    static let v3 = "v3";
    let paths = HashMap<String, ArrayList<GraphPath<String, DefaultEdge<String>>>>();
    
    private func createGraph(): DefaultDirectedGraph<String, DefaultEdge<String>> {
        let g = DefaultDirectedGraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()});
        g.addVertex(v1);
        g.addVertex(v2);
        g.addVertex(v3);
        return g;
    }
    
    @TestCase
    public func testGetGraph(): Unit {
        let graph = createGraph();
        let lm = ListMuListMultiObjectiveSingleSourcePathsImpl<String, DefaultEdge<String>>(graph, v1, paths);
        let result = lm.getGraph();
        @Expect(result is Graph<String, DefaultEdge<String>>)
    }

    @TestCase
    public func testGetSourceVertex(): Unit {
        let graph = createGraph();
        let lm = ListMuListMultiObjectiveSingleSourcePathsImpl<String, DefaultEdge<String>>(graph, v1, paths);
        let result = lm.getSourceVertex();
        @Expect(result == "v1")
    }
    
    @TestCase
    public func testGetPaths() {
        let graph = createGraph();
        let e12 = Graphs.addEdgeWithVertices(graph, v1, v2).getOrThrow();
        let e13 = Graphs.addEdgeWithVertices(graph, v1, v3).getOrThrow();
        let e23 = Graphs.addEdgeWithVertices(graph, v2, v3).getOrThrow();
        let source = Some(v1);
        let end = Some(v3);
        let edgeList = Some(ArrayList<DefaultEdge<String>>([e12, e13, e23]));
        let path: GraphPath<String, DefaultEdge<String>> = GraphWalk<String, DefaultEdge<String>>(graph, source, end,
            edgeList, Float64(1));
        paths[v3] = ArrayList([path])
        let lm = ListMuListMultiObjectiveSingleSourcePathsImpl<String, DefaultEdge<String>>(graph, v1, paths);
        let result1 = lm.getPaths(v1);
        let result2 = lm.getPaths(v2);
        let result3 = lm.getPaths(v3);
        @Expect(result1[0].getStartVertex() == v1 && result1[0].getWeight() == Float64(0))
        @Expect(result2.isEmpty())
        @Expect(result3[0].getStartVertex() == v1 && result3[0].getWeight() == Float64(1))
    }
}
