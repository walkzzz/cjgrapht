package cjgrapht.test.generate

import cjgrapht.generate.*
import cjgrapht.graph.*

import std.math.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*

@Test
public class GridGraphGeneratorTest{

    @TestCase
    public func testDirectGridGraphGenerator(): Unit{
        let rows : Int = 3
        let cols : Int = 4

        let generator : GridGraphGenerator<String, String> = GridGraphGenerator(rows ,cols)
        let resultMap : Map<String, String> = HashMap<String, String>()

        let directGridGraph: Graph<String, String> = DefaultDirectedGraph<String, String>(SupplierUtil<String>.createStringSupplier(1),
        SupplierUtil<String>.createStringSupplier(1),false)
        generator.generateGraph(directGridGraph, resultMap)
        validateGridGraphGenerator(rows, cols, directGridGraph, resultMap)
    }

    @TestCase
    public func testUnDirectGridGraphGenerator(): Unit{
        let rows : Int = 3
        let cols : Int = 4

        let generator : GridGraphGenerator<String, String> = GridGraphGenerator(rows ,cols)
        let resultMap : Map<String, String> = HashMap<String, String>()
        let undirectGridGraph: Graph<String, String> = SimpleGraph<String, String>(SupplierUtil<String>.createStringSupplier(1),
        SupplierUtil<String>.createStringSupplier(1),false)
        generator.generateGraph(undirectGridGraph, resultMap)
        validateGridGraphGenerator(rows, cols, undirectGridGraph, resultMap)
    }

    public func validateGridGraphGenerator(rows : Int , cols : Int , 
        gridGraph: Graph<String, String> , resultMap: Map<String , String>): Unit{
            let expectedVerticeNum : Int = rows * cols
            @Expect(expectedVerticeNum,gridGraph.vertexSet().size)

            let expectedEdgesNum : Int = if(gridGraph.getType().isUndirected()){
                ((rows - 1) * cols) + ((cols - 1) * rows)
            }else{
                (((rows - 1) * cols) + ((cols - 1) * rows)) * 2
            }
            @Expect(expectedEdgesNum,gridGraph.edgeSet().size)
            var cornerVertices: Int = 0
            var borderVertices: Int = 0
            var innerVertices: Int = 0
            var neighborsSize: Int
            let expCornerVertices: Int = 4
            let expBorderVertices: Int = max(((rows - 2) * 2) + ((cols - 2) * 2), 0)
            let expInnerVertices: Int = max((rows - 2) * (cols - 2), 0)
            let neighbors =  HashSet<String>()

            for(v in gridGraph.vertexSet()){
                neighbors.clear()
                neighbors.putAll(Graphs.neighborListOf(gridGraph,v))
                neighborsSize = neighbors.size
                @Expect((neighborsSize == 2) || (neighborsSize == 3) || (neighborsSize == 4))
                if(neighborsSize == 2){
                    cornerVertices++
                }else if(neighborsSize == 3){
                    borderVertices++
                }else if(neighborsSize == 4){
                    innerVertices++
                }
            }
            @Expect(expCornerVertices, cornerVertices)
            @Expect(expBorderVertices, borderVertices)
            @Expect(expInnerVertices, innerVertices)

            // result map validations
            @Expect(4, resultMap.size)

            for((key , _) in resultMap){
                neighbors.clear()
                neighbors.putAll(Graphs.neighborListOf(gridGraph, resultMap[key]))
                neighborsSize = neighbors.size
                @Expect(2, neighborsSize)
            }

        }
        
}