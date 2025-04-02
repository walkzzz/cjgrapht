package cjgrapht.test.alg.shortestpath

import cjgrapht.alg.shortestpath.*
import cjgrapht.graph.*
import cjgrapht.generate.*
import std.collection.*
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class ListSingleSourcePathsTest {
    @TestCase
    public func test() {
        let n = 50
        let g = DirectedPseudograph<Int64, DefaultWeightedEdge<Int64>>(SupplierUtil<Int64>.createIntegerSupplier(),
            SupplierUtil<Int64>.DEFAULT_WEIGHTED_EDGE_SUPPLIER, false);
        let gen: GraphGenerator<Int64, DefaultWeightedEdge<Int64>, Int64> = GnpRandomGraphGenerator<Int64, DefaultWeightedEdge<Int64>>(
            n, 0.7);
        gen.generateGraph(g);

        let p = ArrayList<GraphPath<Int64, DefaultWeightedEdge<Int64>>>()
        let map = HashMap<Int64, ?GraphPath<Int64, DefaultWeightedEdge<Int64>>>()
        for (i in 1..n) {
            let path = DijkstraShortestPath<Int64, DefaultWeightedEdge<Int64>>(g, 1e-9).getPath(0, i)
            p.append(path.getOrThrow());
            map[i] = path
        }

        let paths = ListSingleSourcePathsImpl<Int64, DefaultWeightedEdge<Int64>>(g, 0, map)
        @Expect(0, paths.getSourceVertex())
        @Expect(0.0, paths.getWeight(0))
        for (i in 1..n) {
            @Expect(p[i-1].getWeight(), paths.getWeight(i))
            @Expect(p[i-1].getEdgeList(), paths.getPath(i).getOrThrow().getEdgeList())
        }
        @Expect(Float64.Inf, paths.getWeight(n))
    }
}
