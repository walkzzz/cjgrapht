package cjgrapht.test.alg.color

import cjgrapht.alg.color.*
import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.unittest.*
import std.unittest.testmacro.*
import std.collection.*

@Test
public class ColorRefinementAlgorithmTest {
    @TestCase
    public func testTree(): Unit {
        let tree: Graph<Int64, DefaultEdge<Int64>> = SimpleGraph<Int64, DefaultEdge<Int64>>(
            SupplierUtil<Int64>.createDefaultEdgeSupplier())
        Graphs.addAllVertices(tree, [1, 2, 3, 4, 5, 6, 7, 8])

        tree.addEdge(1, 2);
        tree.addEdge(2, 3);
        tree.addEdge(3, 4);
        tree.addEdge(4, 5);
        tree.addEdge(3, 6);
        tree.addEdge(6, 7);
        tree.addEdge(6, 8);

        let cr = ColorRefinementAlgorithm<Int64, DefaultEdge<Int64>>(tree)
        let colors: Map<Int64, Int64> = cr.getColoring().getColors()

        @Expect(colors[1] == colors[5])
        @Expect(colors[1] != colors[7])
        @Expect(colors[2] == colors[4])
        @Expect(colors[7] == colors[8])
        @Expect(colors[1] != colors[2])
        @Expect(colors[2] != colors[3])
        @Expect(colors[3] != colors[6])
    }

    @TestCase
    public func testRegular(): Unit {
        let regularGraph: Graph<Int64, DefaultEdge<Int64>> = SimpleGraph<Int64, DefaultEdge<Int64>>(
            SupplierUtil<Int64>.createDefaultEdgeSupplier())
        Graphs.addAllVertices(regularGraph, [1, 2, 3, 4, 5, 6])

        regularGraph.addEdge(1, 2);
        regularGraph.addEdge(2, 3);
        regularGraph.addEdge(3, 1);

        regularGraph.addEdge(4, 5);
        regularGraph.addEdge(5, 6);
        regularGraph.addEdge(6, 4);

        let cr = ColorRefinementAlgorithm<Int64, DefaultEdge<Int64>>(regularGraph)
        let colors: Map<Int64, Int64> = cr.getColoring().getColors()

        @Expect(colors[1] == colors[2])
        @Expect(colors[1] == colors[3])
        @Expect(colors[1] == colors[4])
        @Expect(colors[1] == colors[5])
        @Expect(colors[1] == colors[6])
    }

    @TestCase
    public func testGraph1(): Unit {
        let graph1: Graph<Int64, DefaultEdge<Int64>> = SimpleGraph<Int64, DefaultEdge<Int64>>(
            SupplierUtil<Int64>.createDefaultEdgeSupplier())
        Graphs.addAllVertices(graph1, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11])

        graph1.addEdge(1, 2);

        graph1.addEdge(2, 3);
        graph1.addEdge(2, 4);
        graph1.addEdge(2, 6);
        graph1.addEdge(2, 11);

        graph1.addEdge(3, 4);

        graph1.addEdge(4, 6);

        graph1.addEdge(5, 6);

        graph1.addEdge(6, 7);

        graph1.addEdge(7, 8);

        graph1.addEdge(8, 9);
        graph1.addEdge(8, 10);
        graph1.addEdge(8, 11);

        graph1.addEdge(9, 10);
        graph1.addEdge(9, 11);

        graph1.addEdge(10, 11);

        let cr = ColorRefinementAlgorithm<Int64, DefaultEdge<Int64>>(graph1)
        let colors: Map<Int64, Int64> = cr.getColoring().getColors()

        for (i in 1..11) {
            for (j in i + 1..=11) {
                if (i != 9 || j != 10) {
                    @Expect(colors[i] != colors[j])
                }
            }
        }
        @Expect(colors[9] == colors[10])
    }

    @TestCase
    public func testDirectedGraph1(): Unit {
        let graph1: Graph<Int64, DefaultEdge<Int64>> = DefaultDirectedGraph<Int64, DefaultEdge<Int64>>(
            SupplierUtil<Int64>.createDefaultEdgeSupplier())
        Graphs.addAllVertices(graph1, [1, 2, 3, 4, 5, 6, 7, 8])

        graph1.addEdge(1, 2);

        graph1.addEdge(2, 4);

        graph1.addEdge(3, 2);

        graph1.addEdge(4, 2);
        graph1.addEdge(4, 5);
        graph1.addEdge(4, 6);

        graph1.addEdge(5, 8);

        graph1.addEdge(6, 7);

        graph1.addEdge(7, 8);

        graph1.addEdge(8, 4);
        graph1.addEdge(8, 6);

        let cr = ColorRefinementAlgorithm<Int64, DefaultEdge<Int64>>(graph1)
        let colors: Map<Int64, Int64> = cr.getColoring().getColors()

        for (i in 1..9) {
            for (j in i + 1..9) {
                if ((i == 1 && j == 3) || (i == 5 && j == 7)) {
                    @Expect(colors[i] == colors[j])
                } else {
                    @Expect(colors[i] != colors[j])
                }
            }
        }
        @Expect(colors[1] == colors[3])
    }
}
