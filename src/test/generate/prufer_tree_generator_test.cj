package cjgrapht.test.generate

import cjgrapht.graph.*
import cjgrapht.generate.*
import std.random.*
import std.unittest.*
import std.unittest.testmacro.*
import std.sort.*

@Test
public class PruferTreeGeneratorTest{
    @TestCase
    public func testEmptyPruferSquence(){
        let tree: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(SupplierUtil<String>.createIntegerSupplier(1),  
        SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)

        let generator = PruferTreeGenerator<Int, DefaultEdge<String>>(Array<Int>())
        generator.generateGraph(tree)
        @Expect(2, tree.vertexSet().size)
    }

    @TestCase
    public func testInvalidPruferSequence(){
        let _ = @ExpectThrows[IllegalArgumentException](PruferTreeGenerator<Int, DefaultEdge<String>>(Array<Int>(1,item : 10)))
    }

    @TestCase
    public func testPruferSequence(){
        let tree: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(SupplierUtil<String>.createIntegerSupplier(1),  
        SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)

        let arr: Array<Int> = [4, 4, 4, 5]
        let generator = PruferTreeGenerator<Int, DefaultEdge<String>>(arr)

        generator.generateGraph(tree)

        @Expect(6, tree.vertexSet().size)

        let degrees = Array<Int>(6, item : 0)
        var index: Int = 0
        for(vertex in tree.vertexSet()){
            let degree = tree.degreeOf(vertex)
            degrees[index] = degree
            index++
        }
        
        stableSort<Int>(degrees)

        let arr2: Array<Int> = [1,1,1,1,2,4]
        @Expect(arr2, degrees)
    }

    @TestCase
    public func testZeroVertices(){
        let _ = @ExpectThrows[IllegalArgumentException](PruferTreeGenerator<Int, DefaultEdge<String>>(0))
    }

    @TestCase
    public func testDirectedGraph(){
        let tree: Graph<Int, DefaultEdge<String>> = DirectedMultigraph<Int, DefaultEdge<String>>(SupplierUtil<String>.createIntegerSupplier(1),  
        SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)

        let generator = PruferTreeGenerator<Int, DefaultEdge<String>>(10)

        let _ = @ExpectThrows[IllegalArgumentException](generator.generateGraph(tree))
    }

    @TestCase
    public func testOneVertex(){
        let tree: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(),  SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
        
        let generator = PruferTreeGenerator<Int, DefaultEdge<String>>(1, 0x99)

        generator.generateGraph(tree)
        @Expect(GraphTests.isTree(tree))
    }

    
    @TestCase
    public func testExistingVertices(){
        let tree: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(),  SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)

        let completeGraphGenerator = CompleteGraphGenerator<Int, DefaultEdge<String>>(10) 

        completeGraphGenerator.generateGraph(tree)

        let generator = PruferTreeGenerator<Int, DefaultEdge<String>>(100, 0x99)

        let _ = @ExpectThrows[IllegalArgumentException](generator.generateGraph(tree))
    }  
    
    @TestCase
    public func testRandomSizes(){
        let random = Random(0x88)
        let numTests: Int = 500

        for(_ in 0..numTests){
            let tree: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
                SupplierUtil<String>.createIntegerSupplier(1),  SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)
            
            let generator = PruferTreeGenerator<Int, DefaultEdge<String>>(1 + random.nextInt64(5000), random)

            generator.generateGraph(tree)
            @Expect(GraphTests.isTree(tree))
        }
    }

    @TestCase
    public func testHugeSize(){
        let tree: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
                SupplierUtil<String>.createIntegerSupplier(),  SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)

        let generator = PruferTreeGenerator<Int, DefaultEdge<String>>(100000, 0x99)

        generator.generateGraph(tree)
        @Expect(GraphTests.isTree(tree))
    }

}