package cjgrapht.test.alg.shortestpath

import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.mock.*
import std.unittest.mock.mockmacro.*
import std.unittest.testmacro.*
import cjgrapht.alg.shortestpath.*
import cjgrapht.alg.interfaces.*

public class ForTestingBaseMultiObjectiveShortestPathAlgorithm<V, E> <: BaseMultiObjectiveShortestPathAlogithm<V, E> where V <: Equatable<V> & Hashable & ToString,
    E <: Equatable<E> & ToString & Hashable {
    
    init(graph: Graph<V, E>) {
        super(graph);
    }

    public override func getPaths(source: V, sink: V): ArrayList<GraphPath<V, E>> {
        let edgeCollection = graph.getAllEdges(source, sink).getOrThrow();
        let arr = ArrayList(edgeCollection);
        let path: GraphPath<V, E> = GraphWalk<V, E>(graph, source, sink, arr, Float64(1));
        return ArrayList([path]);
    }
}

@Test
public class BaseMultiObjectiveShortestPathAlgorithmTest {
    static let v1 = "v1";
    static let v2 = "v2";
    static let v3 = "v3";
    static let v4 = "v4";
    
    private func createGraph(): DefaultDirectedGraph<String, DefaultEdge<String>> {
        let g = DefaultDirectedGraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()});
        g.addVertex(v1);
        g.addVertex(v2);
        g.addVertex(v3);
        return g;
    }

    @TestCase
    public func testGetPaths(): Unit {
        let graph = createGraph();
        Graphs.addEdgeWithVertices(graph, v1, v2).getOrThrow();
        Graphs.addEdgeWithVertices(graph, v1, v3).getOrThrow();
        Graphs.addEdgeWithVertices(graph, v2, v3).getOrThrow();
        let bm = ForTestingBaseMultiObjectiveShortestPathAlgorithm<String, DefaultEdge<String>>(graph);
        let result = bm.getPaths(v1);
        let _ = @ExpectThrows[IllegalArgumentException](bm.getPaths(v4))
        @Expect(result is MultiObjectiveSingleSourcePaths<String, DefaultEdge<String>>)
    }
    
    @TestCase
    public func createEmptyPathTest(): Unit {
        let graph = createGraph();
        let bm = ForTestingBaseMultiObjectiveShortestPathAlgorithm<String, DefaultEdge<String>>(graph);
        let result1 = bm.createEmptyPath(v1, v1);
        let result2 = bm.createEmptyPath(v2, v2);
        let result3 = bm.createEmptyPath(v3, v3);
        let _ = @ExpectThrows[IllegalArgumentException](bm.createEmptyPath(v1,v2))
        @Expect(result1.getStartVertex() == v1 && result1.getWeight() == Float64(0))
        @Expect(result2.getStartVertex() == v2 && result2.getWeight() == Float64(0))
        @Expect(result3.getStartVertex() == v3 && result3.getWeight() == Float64(0))
    }
}
