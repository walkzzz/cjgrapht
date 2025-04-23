package cjgrapht.test.alg.clustering

import cjgrapht.alg.clustering.*
import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class KSpanningTreeClusteringTest {
    @TestCase
    public func test1(): Unit
    {
        let g: Graph<Int64, DefaultWeightedEdge<Float64>> = GraphTypeBuilder<Int64, DefaultWeightedEdge<Float64>>
                .unDirected<Int64, DefaultWeightedEdge<Float64>>().allowingMultipleEdges(true).allowingSelfLoops(true).weighted(true)
                .edgeSupplier(SupplierUtil.createDefaultWeightedEdgeSupplier())
                .vertexSupplier(SupplierUtil<Int>.createIntegerSupplier()).buildGraph()

        for (_ in 0..9){ g.addVertex() }

        g.setEdgeWeight(g.addEdge(0, 1).getOrThrow(), 2.0)
        g.setEdgeWeight(g.addEdge(0, 5).getOrThrow(), 1.0)
        g.setEdgeWeight(g.addEdge(1, 2).getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge(1, 4).getOrThrow(), 11.0)
        g.setEdgeWeight(g.addEdge(2, 3).getOrThrow(), 4.0)
        g.setEdgeWeight(g.addEdge(3, 4).getOrThrow(), 5.0)
        g.setEdgeWeight(g.addEdge(3, 8).getOrThrow(), 10.0)
        g.setEdgeWeight(g.addEdge(4, 5).getOrThrow(), 6.0)
        g.setEdgeWeight(g.addEdge(4, 7).getOrThrow(), 12.0)
        g.setEdgeWeight(g.addEdge(5, 6).getOrThrow(), 7.0)
        g.setEdgeWeight(g.addEdge(6, 7).getOrThrow(), 8.0)
        g.setEdgeWeight(g.addEdge(7, 8).getOrThrow(), 9.0)

        let k: Int = 3
        let alg: KSpanningTreeClustering<Int64, DefaultWeightedEdge<Float64>> = KSpanningTreeClustering<Int64, DefaultWeightedEdge<Float64>>(g, k)
        let clustering: Clustering<Int64> = alg.getClustering()

        @Expect(clustering.getNumberClusters(), k)
        let clusters: ArrayList<Set<Int64>> = clustering.getClusters()

        @Expect(clusters[0].containsAll([0, 1, 2, 3, 4, 5, 6]))
        @Expect(clusters[1].containsAll([7]))
        @Expect(clusters[2].containsAll([8]))
    }

    @TestCase
    public func test2(): Unit
    {
        let g: Graph<Int64, DefaultWeightedEdge<Float64>> = GraphTypeBuilder<Int64, DefaultWeightedEdge<Float64>>
                .unDirected<Int64, DefaultWeightedEdge<Float64>>().allowingMultipleEdges(true).allowingSelfLoops(true).weighted(true)
                .edgeSupplier(SupplierUtil.createDefaultWeightedEdgeSupplier())
                .vertexSupplier(SupplierUtil<Int>.createIntegerSupplier()).buildGraph()

        for (_ in 0..9){ g.addVertex() }

        g.setEdgeWeight(g.addEdge(0, 1).getOrThrow(), 2.0)
        g.setEdgeWeight(g.addEdge(0, 5).getOrThrow(), 1.0)
        g.setEdgeWeight(g.addEdge(1, 2).getOrThrow(), 9.0)
        g.setEdgeWeight(g.addEdge(1, 4).getOrThrow(), 11.0)
        g.setEdgeWeight(g.addEdge(2, 3).getOrThrow(), 4.0)
        g.setEdgeWeight(g.addEdge(3, 4).getOrThrow(), 5.0)
        g.setEdgeWeight(g.addEdge(3, 8).getOrThrow(), 10.0)
        g.setEdgeWeight(g.addEdge(4, 5).getOrThrow(), 6.0)
        g.setEdgeWeight(g.addEdge(4, 7).getOrThrow(), 12.0)
        g.setEdgeWeight(g.addEdge(5, 6).getOrThrow(), 7.0)
        g.setEdgeWeight(g.addEdge(6, 7).getOrThrow(), 8.0)
        g.setEdgeWeight(g.addEdge(7, 8).getOrThrow(), 3.0)

        let k: Int = 4
        let alg: KSpanningTreeClustering<Int64, DefaultWeightedEdge<Float64>> = KSpanningTreeClustering<Int64, DefaultWeightedEdge<Float64>>(g, k)
        let clustering: Clustering<Int64> = alg.getClustering()

        @Expect(clustering.getNumberClusters(), k)
        let clusters: ArrayList<Set<Int64>> = clustering.getClusters()

        @Expect(clusters[0].containsAll([0, 1, 5]))
        @Expect(clusters[1].containsAll([2, 3, 4]))
        @Expect(clusters[2].containsAll([6]))
        @Expect(clusters[3].containsAll([7, 8]))
    }

    @TestCase
    public func testOneCluster(): Unit
    {
        let g: Graph<Int64, DefaultWeightedEdge<Float64>> = GraphTypeBuilder<Int64, DefaultWeightedEdge<Float64>>
                .unDirected<Int64, DefaultWeightedEdge<Float64>>().allowingMultipleEdges(true).allowingSelfLoops(true).weighted(true)
                .edgeSupplier(SupplierUtil.createDefaultWeightedEdgeSupplier())
                .vertexSupplier(SupplierUtil<Int>.createIntegerSupplier()).buildGraph()

        for (_ in 0..9){ g.addVertex() }

        g.setEdgeWeight(g.addEdge(0, 1).getOrThrow(), 2.0)
        g.setEdgeWeight(g.addEdge(0, 5).getOrThrow(), 1.0)
        g.setEdgeWeight(g.addEdge(1, 2).getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge(1, 4).getOrThrow(), 11.0)
        g.setEdgeWeight(g.addEdge(2, 3).getOrThrow(), 4.0)
        g.setEdgeWeight(g.addEdge(3, 4).getOrThrow(), 5.0)
        g.setEdgeWeight(g.addEdge(3, 8).getOrThrow(), 10.0)
        g.setEdgeWeight(g.addEdge(4, 5).getOrThrow(), 6.0)
        g.setEdgeWeight(g.addEdge(4, 7).getOrThrow(), 12.0)
        g.setEdgeWeight(g.addEdge(5, 6).getOrThrow(), 7.0)
        g.setEdgeWeight(g.addEdge(6, 7).getOrThrow(), 8.0)
        g.setEdgeWeight(g.addEdge(7, 8).getOrThrow(), 9.0)

        let k: Int = 1
        let alg: KSpanningTreeClustering<Int64, DefaultWeightedEdge<Float64>> = KSpanningTreeClustering<Int64, DefaultWeightedEdge<Float64>>(g, k)
        let clustering: Clustering<Int64> = alg.getClustering()

        @Expect(clustering.getNumberClusters(), k)
    }

    @TestCase
    public func testNClusters(): Unit
    {
        let g: Graph<Int64, DefaultWeightedEdge<Float64>> = GraphTypeBuilder<Int64, DefaultWeightedEdge<Float64>>
                .unDirected<Int64, DefaultWeightedEdge<Float64>>().allowingMultipleEdges(true).allowingSelfLoops(true).weighted(true)
                .edgeSupplier(SupplierUtil.createDefaultWeightedEdgeSupplier())
                .vertexSupplier(SupplierUtil<Int>.createIntegerSupplier()).buildGraph()

        for (_ in 0..9){ g.addVertex() }
            
        g.setEdgeWeight(g.addEdge(0, 1).getOrThrow(), 2.0)
        g.setEdgeWeight(g.addEdge(0, 5).getOrThrow(), 1.0)
        g.setEdgeWeight(g.addEdge(1, 2).getOrThrow(), 3.0)
        g.setEdgeWeight(g.addEdge(1, 4).getOrThrow(), 11.0)
        g.setEdgeWeight(g.addEdge(2, 3).getOrThrow(), 4.0)
        g.setEdgeWeight(g.addEdge(3, 4).getOrThrow(), 5.0)
        g.setEdgeWeight(g.addEdge(3, 8).getOrThrow(), 10.0)
        g.setEdgeWeight(g.addEdge(4, 5).getOrThrow(), 6.0)
        g.setEdgeWeight(g.addEdge(4, 7).getOrThrow(), 12.0)
        g.setEdgeWeight(g.addEdge(5, 6).getOrThrow(), 7.0)
        g.setEdgeWeight(g.addEdge(6, 7).getOrThrow(), 8.0)
        g.setEdgeWeight(g.addEdge(7, 8).getOrThrow(), 9.0)

        let k: Int = 9
        let alg: KSpanningTreeClustering<Int64, DefaultWeightedEdge<Float64>> = KSpanningTreeClustering<Int64, DefaultWeightedEdge<Float64>>(g, k)
        let clustering: Clustering<Int64> = alg.getClustering()
        @Expect(clustering.getNumberClusters(), k)
    }
}
