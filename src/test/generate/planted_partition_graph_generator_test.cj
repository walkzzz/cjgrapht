package cjgrapht.test.generate

import cjgrapht.graph.*
import cjgrapht.generate.*
import cjgrapht.util.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class PlantedPartitionGraphGeneratorTest {
    private let SEED: UInt64 = 5

    /* bad inputs */
    @TestCase
    public func testNegativeL() {
        let _ = @ExpectThrows[IllegalArgumentException](PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(-5, 10, 0.5, 0.1))
    }

    @TestCase
    public func testNegativeK() {
        let _ = @ExpectThrows[IllegalArgumentException](PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(5, -10, 0.5, 0.1))
    }

    @TestCase
    public func testNegativeP() {
        let _ = @ExpectThrows[IllegalArgumentException](PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(5, 10, -0.5, 0.1))
    }

    @TestCase
    public func testNegativeQ() {
        let _ = @ExpectThrows[IllegalArgumentException](PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(5, 10, 0.5, -0.1))
    }

    @TestCase
    public func testTooLargeP() {
        let _ = @ExpectThrows[IllegalArgumentException](PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(5, 10, 1.5, 0.1))
    }

    @TestCase
    public func testTooLargeQ() {
        let _ = @ExpectThrows[IllegalArgumentException](PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(5, 10, 0.5, 1.1))
    }

    @TestCase
    public func testSelfLoopContradiction() {
        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(
            5, 10, 0.5, 0.1, true)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        let _ = @ExpectThrows[IllegalArgumentException](gen.generateGraph(g))
    }

    /* empty graphs */
    @TestCase
    public func testZeroL() {
        let l: Int = 0
        let k: Int = 10
        let p: Float64 = 0.5
        let q: Float64 = 0.1

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(
            l, k, p, q, SEED)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(0, g.vertexSet().size)
        @Expect(0, g.edgeSet().size)
    }

    @TestCase
    public func testZeroK() {
        let l: Int = 5
        let k: Int = 0
        let p: Float64 = 0.5
        let q: Float64 = 0.1

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(
            l, k, p, q, SEED)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(0, g.vertexSet().size)
        @Expect(0, g.edgeSet().size)
    }

    /* simple graphs */
    @TestCase
    public func testZeroPSimple() {
        let l: Int = 5
        let k: Int = 10
        let p: Float64 = 0.0
        let q: Float64 = 0.1
        let edges: Int = k * k * l * (l - 1) / 2

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(
            l, k, p, q, SEED)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(l * k, g.vertexSet().size)
        @Expect(true, g.edgeSet().size <= edges)
    }

    @TestCase
    public func testZeroQSimple() {
        let l: Int = 5
        let k: Int = 10
        let p: Float64 = 0.5
        let q: Float64 = 0.0
        let edges: Int = l * k * (k - 1) / 2

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(
            l, k, p, q, SEED)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(l * k, g.vertexSet().size)
        @Expect(true, g.edgeSet().size <= edges)
    }

    @TestCase
    public func testOnePSimple() {
        let l: Int = 5
        let k: Int = 10
        let p: Float64 = 1.0
        let q: Float64 = 0.1
        let edges: Int = l * k * (k - 1) / 2

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(
            l, k, p, q, SEED)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(l * k, g.vertexSet().size)
        @Expect(true, g.edgeSet().size >= edges)
    }

    @TestCase
    public func testOneQSimple() {
        let l: Int = 5
        let k: Int = 10
        let p: Float64 = 0.5
        let q: Float64 = 1.0
        let edges: Int = k * k * l * (l - 1) / 2

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(
            l, k, p, q, SEED)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(l * k, g.vertexSet().size)
        @Expect(true, g.edgeSet().size >= edges)
    }

    /* directed graphs */
    @TestCase
    public func testZeroPDefault() {
        let l: Int = 5
        let k: Int = 10
        let p: Float64 = 0.0
        let q: Float64 = 0.1
        let edges: Int = k * k * l * (l - 1)

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(
            l, k, p, q, SEED)
        let g: Graph<Int, DefaultEdge<String>> = DefaultDirectedGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(l * k, g.vertexSet().size)
        @Expect(true, g.edgeSet().size <= edges)
    }

    @TestCase
    public func testZeroQDefault() {
        let l: Int = 5
        let k: Int = 10
        let p: Float64 = 0.5
        let q: Float64 = 0.0
        let edges: Int = l * k * (k - 1)

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(
            l, k, p, q, SEED)
        let g: Graph<Int, DefaultEdge<String>> = DefaultDirectedGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(l * k, g.vertexSet().size)
        @Expect(true, g.edgeSet().size <= edges)
    }

    @TestCase
    public func testOnePDefault() {
        let l: Int = 5
        let k: Int = 10
        let p: Float64 = 1.0
        let q: Float64 = 0.1
        let edges: Int = l * k * (l - 1)

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(
            l, k, p, q, SEED)
        let g: Graph<Int, DefaultEdge<String>> = DefaultDirectedGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(l * k, g.vertexSet().size)
        @Expect(true, g.edgeSet().size >= edges)
    }

    @TestCase
    public func testOneQDefault() {
        let l: Int = 5
        let k: Int = 10
        let p: Float64 = 0.5
        let q: Float64 = 1.0
        let edges: Int = k * k * l * (l - 1)

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(
            l, k, p, q, SEED)
        let g: Graph<Int, DefaultEdge<String>> = DefaultDirectedGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(l * k, g.vertexSet().size)
        @Expect(true, g.edgeSet().size >= edges)
    }

    /* complete graphs */
    @TestCase
    public func testCompleteSimpleGraph() {
        let l: Int = 5
        let k: Int = 10
        let p: Float64 = 1.0
        let q: Float64 = 1.0
        let d: Int = l * k - 1

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(
            l, k, p, q, SEED)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(l * k, g.vertexSet().size)
        for (v in g.vertexSet()) {
            @Expect(d, g.degreeOf(v))
        }
    }

    @TestCase
    public func testCompleteDefaultDirectedGraph() {
        let l: Int = 5
        let k: Int = 10
        let p: Float64 = 1.0
        let q: Float64 = 1.0
        let d: Int = 2 * (l * k - 1)

        let gen: GraphGenerator<Int, DefaultEdge<String>, Int> = PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(
            l, k, p, q, SEED)
        let g: Graph<Int, DefaultEdge<String>> = DefaultDirectedGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(l * k, g.vertexSet().size)
        for (v in g.vertexSet()) {
            @Expect(d, g.degreeOf(v))
        }
    }

    /* test getCommunities() */
    @TestCase
    public func testGetCommunities() {
        let l: Int = 5
        let k: Int = 10
        let p: Float64 = 0.5
        let q: Float64 = 0.1

        let groundTruthCommunities: ArrayList<HashSet<Int>> = ArrayList<HashSet<Int>>(l)
        for (i in 0..l) {
            groundTruthCommunities.append(CollectionUtil.newHashSetWithExpectedSize(k))
            for (j in 0..k) {
                groundTruthCommunities[i].put(i * k + j)
            }
        }

        let gen: PlantedPartitionGraphGenerator<Int, DefaultEdge<String>> = PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(
            l, k, p, q, SEED)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)

        @Expect(groundTruthCommunities, gen.getCommunities())
    }

    @TestCase
    public func testCallGetCommunitiesBeforeGenerateGraph() {
        let l: Int = 5
        let k: Int = 10
        let p: Float64 = 0.5
        let q: Float64 = 0.1

        let gen: PlantedPartitionGraphGenerator<Int, DefaultEdge<String>> = PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(
            l, k, p, q, SEED)

        let _ = @ExpectThrows[IllegalStateException](gen.getCommunities())
    }

    @TestCase
    public func testCallGetCommunitiesMoreThanOnce() {
        let l: Int = 5
        let k: Int = 10
        let p: Float64 = 0.5
        let q: Float64 = 0.1

        let gen: PlantedPartitionGraphGenerator<Int, DefaultEdge<String>> = PlantedPartitionGraphGenerator<Int, DefaultEdge<String>>(
            l, k, p, q, SEED)
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        gen.generateGraph(g)
        let f: Graph<Int, DefaultEdge<String>> = SimpleGraph(SupplierUtil<String>.createIntegerSupplier(),
            SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)

        let _ = @ExpectThrows[IllegalStateException](gen.generateGraph(f))
    }
}
