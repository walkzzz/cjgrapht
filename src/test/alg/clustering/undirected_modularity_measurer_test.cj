package cjgrapht.test.alg.clustering

import cjgrapht.alg.clustering.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class UndirectedModularityMeasurerTest {
    
    @TestCase
    public func testOptimalPartition(): Unit {
        let g: Graph<Int64, DefaultWeightedEdge<Int64>> = GraphTypeBuilder<Int64, DefaultWeightedEdge<Int64>>
                .unDirected<Int64, DefaultWeightedEdge<Int64>>().allowingMultipleEdges(true).allowingSelfLoops(true).weighted(true)
                .edgeSupplier(SupplierUtil.createDefaultWeightedEdgeSupplier())
                .vertexSupplier(SupplierUtil<Int64>.createIntegerSupplier()).buildGraph()

        g.addVertex(0)
        g.addVertex(1)
        g.addVertex(2)
        g.addVertex(3)
        g.addVertex(4)

        g.addVertex(5)
        g.addVertex(6)
        g.addVertex(7)
        g.addVertex(8)

        g.addEdge(0, 1)
        g.addEdge(0, 4)
        g.addEdge(1, 2)
        g.addEdge(1, 3)
        g.addEdge(1, 5)
        g.addEdge(2, 3)
        g.addEdge(2, 4)
        g.addEdge(3, 4)

        g.addEdge(5, 6)
        g.addEdge(5, 7)
        g.addEdge(5, 8)
        g.addEdge(6, 7)
        g.addEdge(7, 8)

        let measurer: UndirectedModularityMeasurer<Int64, DefaultWeightedEdge<Int64>> = UndirectedModularityMeasurer<Int64, DefaultWeightedEdge<Int64>>(g)

        let partitions: ArrayList<Set<Int64>> = ArrayList<Set<Int64>>([
            HashSet<Int64>([0, 1, 2, 3, 4]), 
            HashSet<Int64>([5, 6, 7, 8])])

        let mod: Float64 = measurer.modularity(partitions)

        @Expect(abs(mod - 0.4112426) <= 1e-6)
    }

    @TestCase
    public func testSingle(): Unit {
        let g: Graph<Int64, DefaultWeightedEdge<Int64>> = GraphTypeBuilder<Int64, DefaultWeightedEdge<Int64>>
                .unDirected<Int64, DefaultWeightedEdge<Int64>>().allowingMultipleEdges(true).allowingSelfLoops(true).weighted(true)
                .edgeSupplier(SupplierUtil.createDefaultWeightedEdgeSupplier())
                .vertexSupplier(SupplierUtil<Int64>.createIntegerSupplier()).buildGraph()

        g.addVertex(0)
        g.addVertex(1)
        g.addVertex(2)
        g.addVertex(3)
        g.addVertex(4)

        g.addVertex(5)
        g.addVertex(6)
        g.addVertex(7)
        g.addVertex(8)

        g.addEdge(0, 1)
        g.addEdge(0, 4)
        g.addEdge(1, 2)
        g.addEdge(1, 3)
        g.addEdge(1, 5)
        g.addEdge(2, 3)
        g.addEdge(2, 4)
        g.addEdge(3, 4)

        g.addEdge(5, 6)
        g.addEdge(5, 7)
        g.addEdge(5, 8)
        g.addEdge(6, 7)
        g.addEdge(7, 8)

        let measurer: UndirectedModularityMeasurer<Int64, DefaultWeightedEdge<Int64>> = UndirectedModularityMeasurer<Int64, DefaultWeightedEdge<Int64>>(g)

        let partitions: ArrayList<Set<Int64>> = ArrayList<Set<Int64>>([
            HashSet<Int64>([0, 1, 2, 3, 4, 5, 6, 7, 8])])
        let mod: Float64 = measurer.modularity(partitions)

        @Expect(abs(mod) <= 1e-6)
    }

    @TestCase
    public func testSuboptimal(): Unit {
        let g: Graph<Int64, DefaultWeightedEdge<Int64>> = GraphTypeBuilder<Int64, DefaultWeightedEdge<Int64>>
                .unDirected<Int64, DefaultWeightedEdge<Int64>>().allowingMultipleEdges(true).allowingSelfLoops(true).weighted(true)
                .edgeSupplier(SupplierUtil.createDefaultWeightedEdgeSupplier())
                .vertexSupplier(SupplierUtil<Int64>.createIntegerSupplier()).buildGraph()

        g.addVertex(0)
        g.addVertex(1)
        g.addVertex(2)
        g.addVertex(3)
        g.addVertex(4)

        g.addVertex(5)
        g.addVertex(6)
        g.addVertex(7)
        g.addVertex(8)

        g.addEdge(0, 1)
        g.addEdge(0, 4)
        g.addEdge(1, 2)
        g.addEdge(1, 3)
        g.addEdge(1, 5)
        g.addEdge(2, 3)
        g.addEdge(2, 4)
        g.addEdge(3, 4)

        g.addEdge(5, 6)
        g.addEdge(5, 7)
        g.addEdge(5, 8)
        g.addEdge(6, 7)
        g.addEdge(7, 8)

        let measurer: UndirectedModularityMeasurer<Int64, DefaultWeightedEdge<Int64>> = UndirectedModularityMeasurer<Int64, DefaultWeightedEdge<Int64>>(g)

        let partitions: ArrayList<Set<Int64>> = ArrayList<Set<Int64>>([
            HashSet<Int64>([0, 3, 4]), 
            HashSet<Int64>([1, 2, 5, 6, 7, 8])])
        let mod: Float64 = measurer.modularity(partitions)

        @Expect(abs(mod - 0.118343) <= 1e-6)

    }

    @TestCase
    public func testNegative(): Unit {
        let g: Graph<Int64, DefaultWeightedEdge<Int64>> = GraphTypeBuilder<Int64, DefaultWeightedEdge<Int64>>
                .unDirected<Int64, DefaultWeightedEdge<Int64>>().allowingMultipleEdges(true).allowingSelfLoops(true).weighted(true)
                .edgeSupplier(SupplierUtil.createDefaultWeightedEdgeSupplier())
                .vertexSupplier(SupplierUtil<Int64>.createIntegerSupplier()).buildGraph()

        g.addVertex(0)
        g.addVertex(1)
        g.addVertex(2)
        g.addVertex(3)
        g.addVertex(4)

        g.addVertex(5)
        g.addVertex(6)
        g.addVertex(7)
        g.addVertex(8)

        g.addEdge(0, 1)
        g.addEdge(0, 4)
        g.addEdge(1, 2)
        g.addEdge(1, 3)
        g.addEdge(1, 5)
        g.addEdge(2, 3)
        g.addEdge(2, 4)
        g.addEdge(3, 4)

        g.addEdge(5, 6)
        g.addEdge(5, 7)
        g.addEdge(5, 8)
        g.addEdge(6, 7)
        g.addEdge(7, 8)

        let measurer: UndirectedModularityMeasurer<Int64, DefaultWeightedEdge<Int64>> = UndirectedModularityMeasurer<Int64, DefaultWeightedEdge<Int64>>(g)

        let partitions: ArrayList<Set<Int64>> = ArrayList<Set<Int64>>([
            HashSet<Int64>([0]), 
            HashSet<Int64>([3]), 
            HashSet<Int64>([4]), 
            HashSet<Int64>([1]), 
            HashSet<Int64>([2]), 
            HashSet<Int64>([5]), 
            HashSet<Int64>([6]), 
            HashSet<Int64>([7]), 
            HashSet<Int64>([8])])
        let mod: Float64 = measurer.modularity(partitions)

        @Expect(abs(mod + 0.118343) <= 1e-6)
    }

    @TestCase
    public func test24(): Unit {
        let g: Graph<Int64, DefaultWeightedEdge<Int64>> = GraphTypeBuilder<Int64, DefaultWeightedEdge<Int64>>
                .unDirected<Int64, DefaultWeightedEdge<Int64>>().allowingMultipleEdges(true).allowingSelfLoops(true).weighted(true)
                .edgeSupplier(SupplierUtil.createDefaultWeightedEdgeSupplier())
                .vertexSupplier(SupplierUtil<Int64>.createIntegerSupplier()).buildGraph()

        for (i in 0..16) {
            g.addVertex(i)
        }

        g.addEdge(0, 1)
        g.addEdge(0, 2)
        g.addEdge(0, 4)
        g.addEdge(1, 2)
        g.addEdge(2, 3)
        g.addEdge(2, 4)
        g.addEdge(2, 5)
        g.addEdge(2, 8)
        g.addEdge(3, 4)
        g.addEdge(3, 6)
        g.addEdge(5, 6)
        g.addEdge(5, 7)
        g.addEdge(6, 7)
        g.addEdge(8, 9)
        g.addEdge(8, 10)
        g.addEdge(9, 10)
        g.addEdge(9, 11)
        g.addEdge(10, 11)
        g.addEdge(11, 12)
        g.addEdge(12, 13)
        g.addEdge(12, 14)
        g.addEdge(13, 14)
        g.addEdge(13, 15)
        g.addEdge(14, 15)

        let measurer: UndirectedModularityMeasurer<Int64, DefaultWeightedEdge<Int64>> = UndirectedModularityMeasurer<Int64, DefaultWeightedEdge<Int64>>(g)

        let partitions: ArrayList<Set<Int64>> = ArrayList<Set<Int64>>([
            HashSet<Int64>([0, 1, 2, 3, 4]), 
            HashSet<Int64>([5, 6, 7]), 
            HashSet<Int64>([8, 9, 10, 11]), 
            HashSet<Int64>([12, 13, 14, 15])])

        let mod: Float64 = measurer.modularity(partitions)

        @Expect(abs(0.565104 - mod) <= 1e-6)
    }

    @TestCase
    public func testWithInvalidPartition(): Unit
    {   
        let g: Graph<Int64, DefaultWeightedEdge<Int64>> = GraphTypeBuilder<Int64, DefaultWeightedEdge<Int64>>
        .unDirected<Int64, DefaultWeightedEdge<Int64>>().allowingMultipleEdges(true).allowingSelfLoops(true).weighted(true)
        .edgeSupplier(SupplierUtil.createDefaultWeightedEdgeSupplier())
        .vertexSupplier(SupplierUtil<Int64>.createIntegerSupplier()).buildGraph()

        g.addVertex(0)
        g.addVertex(1)
        g.addVertex(2)
        g.addVertex(3)
        g.addVertex(4)

        g.addVertex(5)
        g.addVertex(6)
        g.addVertex(7)
        g.addVertex(8)

        g.addEdge(0, 1)
        g.addEdge(0, 4)
        g.addEdge(1, 2)
        g.addEdge(1, 3)
        g.addEdge(1, 5)
        g.addEdge(2, 3)
        g.addEdge(2, 4)
        g.addEdge(3, 4)

        g.addEdge(5, 6)
        g.addEdge(5, 7)
        g.addEdge(5, 8)
        g.addEdge(6, 7)
        g.addEdge(7, 8)

        let e: NoneValueException = @AssertThrows[NoneValueException]({
            let measurer: UndirectedModularityMeasurer<Int64, DefaultWeightedEdge<Int64>> = UndirectedModularityMeasurer<Int64, DefaultWeightedEdge<Int64>>(g)

            let partitions: ArrayList<Set<Int64>> = ArrayList<Set<Int64>>([
                HashSet<Int64>([0, 3, 4]), 
                HashSet<Int64>([1, 2, 5, 7, 8, 9])])
        
            let mod: Float64 = measurer.modularity(partitions)
            @Expect(abs(mod - 0.118343) <= 1e-6)
        })

        @Expect(e is NoneValueException)
    }

    @TestCase
    public func testWithSelfLoops(): Unit
    {
        let g: Graph<Int64, DefaultWeightedEdge<Int64>> = GraphTypeBuilder<Int64, DefaultWeightedEdge<Int64>>
                .unDirected<Int64, DefaultWeightedEdge<Int64>>().allowingMultipleEdges(true).allowingSelfLoops(true).weighted(true)
                .edgeSupplier(SupplierUtil.createDefaultWeightedEdgeSupplier())
                .vertexSupplier(SupplierUtil<Int64>.createIntegerSupplier()).buildGraph()

        g.addVertex(0)
        g.addVertex(1)
        g.addVertex(2)
        g.addVertex(3)
        g.addVertex(4)

        g.addVertex(5)
        g.addVertex(6)
        g.addVertex(7)
        g.addVertex(8)

        g.addEdge(0, 1)
        g.addEdge(0, 4)
        g.addEdge(1, 2)
        g.addEdge(1, 3)
        g.addEdge(1, 5)
        g.addEdge(2, 3)
        g.addEdge(2, 4)
        g.addEdge(3, 4)

        g.addEdge(5, 6)
        g.addEdge(5, 7)
        g.addEdge(5, 8)
        g.addEdge(6, 7)
        g.addEdge(7, 8)

        g.addEdge(4, 4)
        g.addEdge(7, 7)

        let measurer: UndirectedModularityMeasurer<Int64, DefaultWeightedEdge<Int64>> = UndirectedModularityMeasurer<Int64, DefaultWeightedEdge<Int64>>(g)

        let partitions: ArrayList<Set<Int64>> = ArrayList<Set<Int64>>([
            HashSet<Int64>([0, 1, 2, 3, 4]), 
            HashSet<Int64>([5, 6, 7, 8])])

        let mod: Float64 = measurer.modularity(partitions)

        @Expect(abs(mod - 0.42444444444444446) <= 1e-6)
    }

}
