package cjgrapht.test.alg.shortestpath

import cjgrapht.alg.shortestpath.*
import cjgrapht.generate.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*
import std.random.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class JohnsonShortestPathsTest {
    @TestCase
    public func testIssue408() {
        // Create a graph builder and set it as a directed graph
        let builder: GraphTypeBuilder<Int64, DefaultEdge<Int64>> = GraphTypeBuilder<Int64, DefaultEdge<Int64>>.directed()
        // Set the suppliers of the vertices
        builder.vertexSupplier(SupplierUtil<Int64>.createIntegerSupplier())
        // Set the suppliers of the edges
        builder.edgeSupplier(SupplierUtil.createDefaultEdgeSupplier())
        // Disable multiple edges
        builder.allowingMultipleEdges(false)
        // Disable self-loop
        builder.allowingSelfLoops(false)
        // build the graph
        let graph: Graph<Int64, DefaultEdge<Int64>> = builder.buildGraph()

        for (i in 0..7) {
            graph.addVertex()
        }
        graph.addEdge(0, 1)
        graph.addEdge(1, 2)
        graph.addEdge(2, 3)
        graph.addEdge(3, 0)

        graph.addEdge(4, 5)
        graph.addEdge(5, 6)
        graph.addEdge(6, 4)

        let sp: JohnsonShortestPaths<Int64, DefaultEdge<Int64>> = JohnsonShortestPaths<Int64, DefaultEdge<Int64>>(graph)

        let difference1 = 2.0 - sp.getPathWeight(0, 2)
        @Expect(difference1 == 0.0)
        let difference2 = 1.0 - sp.getPathWeight(4, 5)
        @Expect(difference2 == 0.0)
        @Expect(sp.getPathWeight(3, 4), Float64.Inf)
    }

    @TestCase
    public func testWikipediaExample() {
        // Create a graph builder and set it as a directed graph
        let builder: GraphTypeBuilder<String, DefaultWeightedEdge<Int64>> = GraphTypeBuilder<String, DefaultWeightedEdge<Int64>>.directed()
        // Set the suppliers of the vertices
        builder.vertexSupplier(SupplierUtil<Int64>.createStringSupplier()).weighted(true)
        // Set the suppliers of the edges
        builder.edgeSupplier(SupplierUtil.createDefaultWeightedEdgeSupplier())
        // Allow multiple edges
        builder.allowingMultipleEdges(true)
        // Allow self-loop
        builder.allowingSelfLoops(true)
        // build the graph
        let g: Graph<String, DefaultWeightedEdge<Int64>> = builder.buildGraph()

        g.addVertex("w")
        g.addVertex("y")
        g.addVertex("x")
        g.addVertex("z")
        g.setEdgeWeight(g.addEdge("w", "z").getOrThrow(), 2.0)
        g.setEdgeWeight(g.addEdge("y", "w").getOrThrow(), 4.0)
        g.setEdgeWeight(g.addEdge("x", "w").getOrThrow(), 6.0)
        g.setEdgeWeight(g.addEdge("x", "y").getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge("z", "x").getOrThrow(), -7.0)
        g.setEdgeWeight(g.addEdge("y", "z").getOrThrow(), 5.0)
        g.setEdgeWeight(g.addEdge("z", "y").getOrThrow(), -3.0)

        let alg: JohnsonShortestPaths<String, DefaultWeightedEdge<Int64>> = JohnsonShortestPaths<String, DefaultWeightedEdge<Int64>>(g)

        let difference1 = -1.0 - alg.getPathWeight("z", "w")
        @Expect(difference1 <= 1e-9)
        let difference2 = -4.0 - alg.getPathWeight("z", "y")
        @Expect(difference2 <= 1e-9)
        let difference3 = 0.0 - alg.getPathWeight("z", "z")
        @Expect(difference3 <= 1e-9)
        let difference4 = -7.0 - alg.getPathWeight("z", "x")
        @Expect(difference4 <= 1e-9)
    }

    @TestCase
    public func testRandomGraphsCompareWithFloydWarshall() {
        let tests = 20
        let n = 50
        let p = 0.55

        let rng = Random()

        // List to hold graph generators
        let graphs: ArrayList<GraphGenerator<Int64, DefaultWeightedEdge<Int64>, Int64>> = 
            ArrayList<GraphGenerator<Int64, DefaultWeightedEdge<Int64>, Int64>>()
        
        graphs.append(GnpRandomGraphGenerator<Int64, DefaultWeightedEdge<Int64>>(n, p, rng, false))

        for (gen in graphs) {
            for (i in 0..tests) {
                // Create a new graph instance
                let graphTypeBuilder: GraphTypeBuilder<Int64, DefaultWeightedEdge<Int64>> = GraphTypeBuilder<Int64, DefaultWeightedEdge<Int64>>.directed()
                // Set the suppliers of the vertices
                graphTypeBuilder.vertexSupplier(SupplierUtil<Int64>.createIntegerSupplier()).weighted(true)
                // Set the suppliers of the edges
                graphTypeBuilder.edgeSupplier(SupplierUtil.createDefaultWeightedEdgeSupplier())
                // Allow multiple edges
                graphTypeBuilder.allowingMultipleEdges(true)
                // Allow self-loop
                graphTypeBuilder.allowingSelfLoops(true)
                // build the graph
                let g: Graph<Int64, DefaultWeightedEdge<Int64>> = graphTypeBuilder.buildGraph()

                // Generate the graph
                gen.generateGraph(g)

                // Assign weights
                for (e in g.edgeSet()) {
                    let u = g.getEdgeSource(e)
                    let v = g.getEdgeTarget(e)
                    var rWeight: Float64 = 0.0
                    if (u >= v) {
                        rWeight = (Float64(n) + 1.0) + 2.0 * (Float64(n) + 1.0) * rng.nextFloat64()
                    } else {
                        rWeight = rng.nextFloat64()
                        if (rng.nextFloat64() < 0.5) {
                            rWeight *= -1.0
                        }
                    }
                    g.setEdgeWeight(e, rWeight)
                }

                try {
                    // run Johnson algorithm
                    let fw: JohnsonShortestPaths<Int64, DefaultWeightedEdge<Int64>> =
                        JohnsonShortestPaths<Int64, DefaultWeightedEdge<Int64>>(g)

                    // run Floyd-Warshall algorithm
                    let fw1: FloydWarshallShortestPaths<Int64, DefaultWeightedEdge<Int64>> =
                        FloydWarshallShortestPaths<Int64, DefaultWeightedEdge<Int64>>(g)

                    for (v in g.vertexSet()) {
                        for (u in g.vertexSet()) {
                            // compare with Dijkstra
                            let difference1 = fw1.getPath(v, u).getOrThrow().getWeight() - fw.getPath(v, u).getOrThrow().getWeight()
                            @Expect(difference1 <= 1e-9)
                        }
                    }
                } catch (e: Exception) {
                    // negative weight cycle, skip test
                    @Expect("Graph contains a negative-weight cycle", e.message)
                }
            }
        }
    }
}