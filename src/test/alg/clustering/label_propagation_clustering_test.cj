package cjgrapht.test.alg.clustering

import cjgrapht.alg.clustering.*
import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*
import std.random.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class LabelPropagationClusteringTest {
    @TestCase
    public func test1(): Unit {
        let g = GraphTypeBuilder<Int64, DefaultEdge<Int64>>
            .unDirected<Int64, DefaultEdge<Int64>>()
            .allowingMultipleEdges(true)
            .allowingSelfLoops(true)
            .weighted(false)
            .edgeSupplier(SupplierUtil.createDefaultEdgeSupplier())
            .vertexSupplier(SupplierUtil<Int64>.createIntegerSupplier())
            .buildGraph()

        for (_ in 0..9) {
            g.addVertex()
        }

        g.addEdge(0, 1);
        g.addEdge(0, 5);
        g.addEdge(1, 2);
        g.addEdge(1, 4);
        g.addEdge(2, 3);
        g.addEdge(3, 4);
        g.addEdge(3, 8);
        g.addEdge(4, 5);
        g.addEdge(4, 7);
        g.addEdge(5, 6);
        g.addEdge(6, 7);
        g.addEdge(7, 8);

        let alg = LabelPropagationClustering<Int64, DefaultEdge<Int64>>(g, 0, Random(13))

        let clustering: Clustering<Int64> = alg.getClustering()
        @Expect(1, clustering.getNumberClusters())

        let clusters = clustering.getClusters()
        @Expect(HashSet<Int64>([0, 1, 2, 3, 4, 5, 6, 7, 8]), HashSet<Int64>(clusters[0]))
    }

    @TestCase
    public func test2(): Unit {
        let g = GraphTypeBuilder<Int64, DefaultEdge<Int64>>
            .unDirected<Int64, DefaultEdge<Int64>>()
            .allowingMultipleEdges(true)
            .allowingSelfLoops(true)
            .weighted(false)
            .edgeSupplier(SupplierUtil.createDefaultEdgeSupplier())
            .vertexSupplier(SupplierUtil<Int64>.createIntegerSupplier())
            .buildGraph()

        for (_ in 0..8) {
            g.addVertex()
        }

        // clique1
        g.addEdge(0, 1);
        g.addEdge(0, 2);
        g.addEdge(0, 3);
        g.addEdge(1, 2);
        g.addEdge(1, 3);
        g.addEdge(2, 3);

        // clique2
        g.addEdge(4, 5);
        g.addEdge(4, 6);
        g.addEdge(4, 7);
        g.addEdge(5, 6);
        g.addEdge(5, 7);
        g.addEdge(6, 7);

        // one edge between them
        g.addEdge(3, 4);

        let alg = LabelPropagationClustering<Int64, DefaultEdge<Int64>>(g, 0, Random(13))

        let clustering: Clustering<Int64> = alg.getClustering()
        @Expect(2, clustering.getNumberClusters())

        let clusters: ArrayList<Set<Int64>> = clustering.getClusters()
        @Expect(HashSet<Int64>([0, 1, 2, 3]), HashSet<Int64>(clusters[0]))
        @Expect(HashSet<Int64>([4, 5, 6, 7]), HashSet<Int64>(clusters[1]))
    }

    @TestCase
    public func test3(): Unit {
        let g = GraphTypeBuilder<Int64, DefaultEdge<Int64>>
            .unDirected<Int64, DefaultEdge<Int64>>()
            .allowingMultipleEdges(true)
            .allowingSelfLoops(true)
            .weighted(false)
            .edgeSupplier(SupplierUtil.createDefaultEdgeSupplier())
            .vertexSupplier(SupplierUtil<Int64>.createIntegerSupplier())
            .buildGraph()

        for (_ in 0..12) {
            g.addVertex()
        }

        // clique1
        g.addEdge(0, 1);
        g.addEdge(0, 2);
        g.addEdge(0, 3);
        g.addEdge(1, 2);
        g.addEdge(1, 3);
        g.addEdge(2, 3);

        // clique2
        g.addEdge(4, 5);
        g.addEdge(4, 6);
        g.addEdge(4, 7);
        g.addEdge(5, 6);
        g.addEdge(5, 7);
        g.addEdge(6, 7);

        // clique3
        g.addEdge(8, 9);
        g.addEdge(8, 10);
        g.addEdge(8, 11);
        g.addEdge(9, 10);
        g.addEdge(9, 11);
        g.addEdge(10, 11);

        // one edge between them
        g.addEdge(3, 4);
        g.addEdge(7, 8);

        let alg = LabelPropagationClustering<Int64, DefaultEdge<Int64>>(g, 0, Random(13))

        let clustering: Clustering<Int64> = alg.getClustering()
        @Expect(3, clustering.getNumberClusters())

        let clusters: ArrayList<Set<Int64>> = clustering.getClusters()
        @Expect(HashSet<Int64>([0, 1, 2, 3]), HashSet<Int64>(clusters[0]))
        @Expect(HashSet<Int64>([4, 5, 6, 7]), HashSet<Int64>(clusters[1]))
        @Expect(HashSet<Int64>([8, 9, 10, 11]), HashSet<Int64>(clusters[2]))
    }

    @TestCase
    public func testWithIsolatedVertex(): Unit {
        let graph = GraphTypeBuilder<Int64, DefaultEdge<Int64>>
            .unDirected<Int64, DefaultEdge<Int64>>()
            .allowingMultipleEdges(true)
            .allowingSelfLoops(true)
            .weighted(false)
            .edgeSupplier(SupplierUtil.createDefaultEdgeSupplier())
            .vertexSupplier(SupplierUtil<Int64>.createIntegerSupplier())
            .buildGraph()

        graph.addVertex(0);
        graph.addVertex(1);
        graph.addVertex(2);
        graph.addVertex(3);
        graph.addEdge(0, 1);
        graph.addEdge(1, 2);
        graph.addEdge(0, 2);

        let alg = LabelPropagationClustering<Int64, DefaultEdge<Int64>>(graph, 0, Random(31))

        let clustering: Clustering<Int64> = alg.getClustering()
        @Expect(2, clustering.getNumberClusters())

        let clusters: ArrayList<Set<Int64>> = clustering.getClusters()
        @Expect(HashSet<Int64>([0, 1, 2]), HashSet<Int64>(clusters[0]))
        @Expect(HashSet<Int64>([3]), HashSet<Int64>(clusters[1]))
    }
}
