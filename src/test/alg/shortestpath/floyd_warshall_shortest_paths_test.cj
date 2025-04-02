package cjgrapht.test.alg.shortestpath

import cjgrapht.alg.shortestpath.*
import cjgrapht.generate.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class FloydWarshallShortestPathsTest {
    @TestCase
    public func testCompareWithDijkstra() {
        let gen = GnmRandomGraphGenerator<Int64, DefaultWeightedEdge<Int64>>(10, 15)

        for (_ in 0..10) {
            let directed = SimpleDirectedGraph<Int64, DefaultWeightedEdge<Int64>>(
                SupplierUtil<Int64>.createIntegerSupplier(), SupplierUtil<Int64>.DEFAULT_WEIGHTED_EDGE_SUPPLIER, false);
            gen.generateGraph(directed);

            // setup our shortest path measurer
            let fw = FloydWarshallShortestPaths<Int64, DefaultWeightedEdge<Int64>>(directed)

            for (v1 in directed.vertexSet()) {
                for (v2 in directed.vertexSet()) {
                    let dPath = DijkstraShortestPath<Int64, DefaultWeightedEdge<Int64>>(directed, 1e-9).getPath(v1, v2)
                    if (dPath.isNone()) {
                        @Expect(fw.getPath(v1, v2).isNone())
                    } else {
                        let fwSp = fw.getPathWeight(v1, v2)
                        let dijSp = dPath.getOrThrow().getWeight()
                        @Expect((fwSp == dijSp) || (fwSp == Float64.Inf && dijSp == Float64.Inf))

                        let path = fw.getPath(v1, v2).getOrThrow()
                        if (!path.getEdgeList().isEmpty()) {
                            this.verifyPath(directed, path, fw.getPathWeight(v1, v2))
                        }
                    }
                }
            }
        }
    }

    private func verifyPath(graph: Graph<Int64, DefaultWeightedEdge<Int64>>,
        path: GraphPath<Int64, DefaultWeightedEdge<Int64>>, pathCost: Float64) {
        @Expect(pathCost, path.getWeight())
        var verifiedEdgeCost = 0.0;
        let vertexList = ArrayList<Int64>();
        vertexList.append(path.getStartVertex().getOrThrow())

        var v = path.getStartVertex().getOrThrow()
        for (e in path.getEdgeList()) {
            verifiedEdgeCost += graph.getEdgeWeight(e)
            try {
                v = Graphs.getOppositeVertex(graph, e, v)
            } catch (ex: IllegalArgumentException) {
                fail("Invalid path encountered: the sequence of edges does not present a valid path through the graph");
            }
        }

        @Expect(pathCost, verifiedEdgeCost)
        @Expect(path.getStartVertex(), path.getVertexList()[0])
        @Expect(path.getEndVertex(), path.getVertexList()[path.getLength()])
    }

    @TestCase
    public func testWeightedEdges() {
        let weighted = SimpleDirectedWeightedGraph<String, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()});
        weighted.addVertex("a");
        weighted.addVertex("b");

        let edge = weighted.addEdge("a", "b").getOrThrow();
        weighted.setEdgeWeight(edge, 5.0);

        let fw = FloydWarshallShortestPaths<String, DefaultWeightedEdge<String>>(weighted);
        let sD = fw.getPathWeight("a", "b");
        @Expect(5.0, sD)

        let path = fw.getPath("a", "b")
        @Expect( !path.isNone() )

        let pathUnWrap = path.getOrThrow();
        @Expect(ArrayList<DefaultWeightedEdge<String>>([edge]), pathUnWrap.getEdgeList())
        @Expect("a", pathUnWrap.getStartVertex())
        @Expect("b", pathUnWrap.getEndVertex())
        @Expect(5.0, pathUnWrap.getWeight())

        let vertexPath = pathUnWrap.getVertexList()
        @Expect(fw.getFirstHop("a", "b"), vertexPath[1])
        @Expect(fw.getLastHop("a", "b"), vertexPath[vertexPath.size - 2])
        @Expect(fw.getPath("b", "a").isNone())
    }
}
