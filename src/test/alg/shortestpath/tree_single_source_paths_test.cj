package cjgrapht.test.alg.shortestpath

import cjgrapht.alg.shortestpath.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class TreeSingleSourcePathsTest {
    @TestCase
    public func test() {
        let g = DirectedWeightedPseudograph<Int64, DefaultWeightedEdge<Int64>>({=> DefaultWeightedEdge<Int64>()});

        let list = ArrayList<Int64>([1, 2, 3, 4]);
        Graphs.addAllVertices(g, list);

        let e12_1 = g.addEdge(1, 2).getOrThrow();
        g.setEdgeWeight(e12_1, -5.0);
        let e12_2 = g.addEdge(1, 2).getOrThrow();
        g.setEdgeWeight(e12_2, -2.0);
        let e12_3 = g.addEdge(1, 2).getOrThrow();
        g.setEdgeWeight(e12_3, 1.0);

        let e23_1 = g.addEdge(2, 3).getOrThrow();
        g.setEdgeWeight(e23_1, 0.0);
        let e23_2 = g.addEdge(2, 3).getOrThrow();
        g.setEdgeWeight(e23_2, -2.0);
        let e23_3 = g.addEdge(2, 3).getOrThrow();
        g.setEdgeWeight(e23_3, -5.0);

        let e34_1 = g.addEdge(3, 4).getOrThrow();
        g.setEdgeWeight(e34_1, -100.0);
        let e34_2 = g.addEdge(3, 4).getOrThrow();
        g.setEdgeWeight(e34_2, 100.0);
        let e34_3 = g.addEdge(3, 4).getOrThrow();
        g.setEdgeWeight(e34_3, 1.0);

        let map = HashMap<Int64, (Float64, ?DefaultWeightedEdge<Int64>)>();
        map.put(2, (-5.0, e12_1));
        map.put(3, (-10.0, e23_3));
        map.put(4, (-110.0, e34_1));

        let t1 = TreeSingleSourcePathsImpl<Int64, DefaultWeightedEdge<Int64>>(g, 1, map);

        @Expect(1, t1.getSourceVertex())
        @Expect(0.0, t1.getWeight(1))
        @Expect(t1.getPath(1).getOrThrow().getEdgeList().isEmpty())

        @Expect(ArrayList<Int64>([g.getEdgeSource(e12_1)]), 
            t1.getPath(1).getOrThrow().getVertexList())

        @Expect(-5.0, t1.getWeight(2))
        @Expect(ArrayList<DefaultWeightedEdge<Int64>>([e12_1]), 
            t1.getPath(2).getOrThrow().getEdgeList())
        @Expect(-10.0, t1.getWeight(3))
        @Expect(ArrayList<DefaultWeightedEdge<Int64>>([e12_1, e23_3]), 
            t1.getPath(3).getOrThrow().getEdgeList())
        @Expect(-110.0, t1.getWeight(4))
        @Expect(ArrayList<DefaultWeightedEdge<Int64>>([e12_1, e23_3, e34_1]), 
            t1.getPath(4).getOrThrow().getEdgeList())
    }
}
