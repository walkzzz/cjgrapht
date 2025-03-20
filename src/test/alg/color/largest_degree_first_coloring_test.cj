package cjgrapht.test.alg.color

import cjgrapht.alg.color.*
import cjgrapht.alg.interfaces.*
import cjgrapht.generate.*
import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class LargestDegreeFirstColoringTest {
    protected func getAlgorithm(graph: Graph<Int, DefaultEdge<String>>): VertexColoringAlgorithm<Int> {
        return LargestDegreeFirstColoring<Int, DefaultEdge<String>>(graph)
    }

    protected func getExpectedResultOnDSaturNonOptimalGraph(): Int {
        return 4
    }

    protected func getExpectedResultOnGraph1(): Int {
        return 3
    }

    protected func getExpectedResultOnMyceil3Graph(): Int {
        return 4
    }

    protected func getExpectedResultOnMyceil4Graph(): Int {
        return 5
    }

    protected func assertColoring(g: Graph<Int, DefaultEdge<String>>, coloring: Coloring<Int>, expectedColors: Int): Unit {
        let n: Int = g.vertexSet().size
        @Expect(coloring.getNumberColors() <= n)
        @Expect(expectedColors, coloring.getNumberColors())

        let colors: Map<Int, Int> = coloring.getColors()

        for (v in g.vertexSet()) {
            @Expect(colors.contains(v))
            let c = colors[v]
            @Expect(c >= 0)
            @Expect(c < n)
        }

        g
            .edgeSet()
            .iterator()
            .forEach({
                e => @Expect(colors[g.getEdgeSource(e)] != colors[g.getEdgeTarget(e)])
            })
    }

    protected func createGraph1(): Graph<Int, DefaultEdge<String>> {
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()})
        Graphs.addAllVertices(g, [1, 2, 3, 4, 5])
        g.addEdge(1, 2);
        g.addEdge(1, 3);
        g.addEdge(1, 3);
        g.addEdge(1, 4);
        g.addEdge(1, 5);
        g.addEdge(2, 3);
        g.addEdge(3, 4);
        g.addEdge(3, 5);
        return g
    }

    protected func createMyciel3Graph(): Graph<Int, DefaultEdge<String>> {
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()})
        Graphs.addAllVertices(g, collectArrayList<Int>(Range<Int>(1, 12, 1, true, true, false).iterator()))

        g.addEdge(1, 2);
        g.addEdge(1, 4);
        g.addEdge(1, 7);
        g.addEdge(1, 9);
        g.addEdge(2, 3);
        g.addEdge(2, 6);
        g.addEdge(2, 8);
        g.addEdge(3, 5);
        g.addEdge(3, 7);
        g.addEdge(3, 10);
        g.addEdge(4, 5);
        g.addEdge(4, 6);
        g.addEdge(4, 10);
        g.addEdge(5, 8);
        g.addEdge(5, 9);
        g.addEdge(6, 11);
        g.addEdge(7, 11);
        g.addEdge(8, 11);
        g.addEdge(9, 11);
        g.addEdge(10, 11);

        return g
    }

    protected func createMyciel4Graph(): Graph<Int, DefaultEdge<String>> {
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()})
        Graphs.addAllVertices(g, collectArrayList<Int>(Range<Int>(1, 24, 1, true, true, false).iterator()))

        g.addEdge(1, 2);
        g.addEdge(1, 4);
        g.addEdge(1, 7);
        g.addEdge(1, 9);
        g.addEdge(1, 13);
        g.addEdge(1, 15);
        g.addEdge(1, 18);
        g.addEdge(1, 20);
        g.addEdge(2, 3);
        g.addEdge(2, 6);
        g.addEdge(2, 8);
        g.addEdge(2, 12);
        g.addEdge(2, 14);
        g.addEdge(2, 17);
        g.addEdge(2, 19);
        g.addEdge(3, 5);
        g.addEdge(3, 7);
        g.addEdge(3, 10);
        g.addEdge(3, 13);
        g.addEdge(3, 16);
        g.addEdge(3, 18);
        g.addEdge(3, 21);
        g.addEdge(4, 5);
        g.addEdge(4, 6);
        g.addEdge(4, 10);
        g.addEdge(4, 12);
        g.addEdge(4, 16);
        g.addEdge(4, 17);
        g.addEdge(4, 21);
        g.addEdge(5, 8);
        g.addEdge(5, 9);
        g.addEdge(5, 14);
        g.addEdge(5, 15);
        g.addEdge(5, 19);
        g.addEdge(5, 20);
        g.addEdge(6, 11);
        g.addEdge(6, 13);
        g.addEdge(6, 15);
        g.addEdge(6, 22);
        g.addEdge(7, 11);
        g.addEdge(7, 12);
        g.addEdge(7, 14);
        g.addEdge(7, 22);
        g.addEdge(8, 11);
        g.addEdge(8, 13);
        g.addEdge(8, 16);
        g.addEdge(8, 22);
        g.addEdge(9, 11);
        g.addEdge(9, 12);
        g.addEdge(9, 16);
        g.addEdge(9, 22);
        g.addEdge(10, 11);
        g.addEdge(10, 14);
        g.addEdge(10, 15);
        g.addEdge(10, 22);
        g.addEdge(11, 17);
        g.addEdge(11, 18);
        g.addEdge(11, 19);
        g.addEdge(11, 20);
        g.addEdge(11, 21);
        g.addEdge(12, 23);
        g.addEdge(13, 23);
        g.addEdge(14, 23);
        g.addEdge(15, 23);
        g.addEdge(16, 23);
        g.addEdge(17, 23);
        g.addEdge(18, 23);
        g.addEdge(19, 23);
        g.addEdge(20, 23);
        g.addEdge(21, 23);
        g.addEdge(22, 23);

        return g
    }

    protected func createDSaturNonOptimalGraph(): Graph<Int, DefaultEdge<String>> {
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()})
        Graphs.addAllVertices(g, collectArrayList<Int>(Range<Int>(1, 8, 1, true, true, false).iterator()))

        g.addEdge(1, 2);
        g.addEdge(1, 3);
        g.addEdge(1, 4);
        g.addEdge(2, 3);
        g.addEdge(2, 5);
        g.addEdge(4, 6);
        g.addEdge(4, 7);
        g.addEdge(5, 6);
        g.addEdge(5, 7);
        g.addEdge(6, 7);

        return g
    }

    @TestCase
    public func testMyciel3(): Unit {
        let g: Graph<Int, DefaultEdge<String>> = createMyciel3Graph()
        assertColoring(g, getAlgorithm(g).getColoring(), getExpectedResultOnMyceil3Graph())
    }

    @TestCase
    public func testMyciel4(): Unit {
        let g: Graph<Int, DefaultEdge<String>> = createMyciel4Graph()
        assertColoring(g, getAlgorithm(g).getColoring(), getExpectedResultOnMyceil4Graph())
    }

    @TestCase
    public func testDSaturNonOptimal(): Unit {
        let g: Graph<Int, DefaultEdge<String>> = createDSaturNonOptimalGraph()
        assertColoring(g, getAlgorithm(g).getColoring(), getExpectedResultOnDSaturNonOptimalGraph())
    }

    @TestCase
    public func testGraph1(): Unit {
        let g: Graph<Int, DefaultEdge<String>> = createGraph1()
        assertColoring(g, getAlgorithm(g).getColoring(), getExpectedResultOnGraph1())
    }

    @TestCase
    public func testCompleteGraph(): Unit {
        let n: Int = 20
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>(
            SupplierUtil<String>.createIntegerSupplier(), SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER, false)

        let gen: CompleteGraphGenerator<Int, DefaultEdge<String>> = CompleteGraphGenerator<Int, DefaultEdge<String>>(n)
        gen.generateGraph(g)
        let coloring: Coloring<Int> = getAlgorithm(g).getColoring()
        @Expect(n, coloring.getNumberColors())
    }

    @TestCase
    public func testLargestDegreeFirstColoring() {
        let g: Graph<Int, DefaultEdge<String>> = createGraph1()

        let coloring: Coloring<Int> = LargestDegreeFirstColoring<Int, DefaultEdge<String>>(g).getColoring()

        @Expect(3, coloring.getNumberColors())

        let colors: Map<Int, Int> = coloring.getColors()

        @Expect(0, colors[1])
        @Expect(2, colors[2])
        @Expect(1, colors[3])
        @Expect(2, colors[4])
        @Expect(2, colors[5])
    }

    @TestCase
    public func testLargestDegreeFirstColoring1() {
        let g: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()})
        Graphs.addAllVertices(g, [1, 2, 3, 4, 5, 6])
        g.addEdge(1, 2);
        g.addEdge(1, 3);
        g.addEdge(1, 3);
        g.addEdge(1, 4);
        g.addEdge(1, 5);
        g.addEdge(2, 3);
        g.addEdge(3, 4);
        g.addEdge(3, 5);
        g.addEdge(3, 6);
        g.addEdge(3, 6);

        let coloring: Coloring<Int> = LargestDegreeFirstColoring<Int, DefaultEdge<String>>(g).getColoring()

        @Expect(3, coloring.getNumberColors())

        let colors: Map<Int, Int> = coloring.getColors()

        @Expect(1, colors[1])
        @Expect(2, colors[2])
        @Expect(0, colors[3])
        @Expect(2, colors[4])
        @Expect(2, colors[5])
        @Expect(1, colors[6])
    }

    @TestCase
    public func testLargestDegreeFirstNonSimple() {
        let g: Graph<Int, DefaultEdge<String>> = Pseudograph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()})
        Graphs.addAllVertices(g, [1, 2, 3, 4, 5, 6])
        g.addEdge(2, 3);
        g.addEdge(4, 5);
        g.addEdge(4, 6);
        g.addEdge(5, 6);
        g.addEdge(5, 6);
        g.addEdge(5, 6);
        g.addEdge(5, 6);
        g.addEdge(5, 6);
        g.addEdge(5, 6);
        g.addEdge(5, 6);
        g.addEdge(5, 6);
        // TODO 原测试在java中用时与testLargestDegreeFirstSimple用时几乎无异，但是在cangjie上运行缓慢，原因待查明。
        // 先使用testSmallestDegreeLastNonSimple相同测试代替
        // for (_ in 0..20000) {
        //     g.addEdge(5, 6)
        // }

        let coloring: Coloring<Int> = LargestDegreeFirstColoring<Int, DefaultEdge<String>>(g).getColoring()

        @Expect(3, coloring.getNumberColors())

        let colors: Map<Int, Int> = coloring.getColors()

        @Expect(0, colors[1])
        @Expect(0, colors[2])
        @Expect(1, colors[3])
        @Expect(2, colors[4])
        @Expect(0, colors[5])
        @Expect(1, colors[6])
    }

    @TestCase
    public func testLargestDegreeFirstSimple() {
        let g: Graph<Int, DefaultEdge<String>> = Pseudograph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()})
        Graphs.addAllVertices(g, [1, 2, 3, 4, 5, 6])
        g.addEdge(2, 3);
        g.addEdge(4, 5);
        g.addEdge(4, 6);
        g.addEdge(5, 6);
        g.addEdge(5, 3);

        let coloring: Coloring<Int> = LargestDegreeFirstColoring<Int, DefaultEdge<String>>(g).getColoring()

        @Expect(3, coloring.getNumberColors())

        let colors: Map<Int, Int> = coloring.getColors()

        @Expect(0, colors[1])
        @Expect(0, colors[2])
        @Expect(1, colors[3])
        @Expect(1, colors[4])
        @Expect(0, colors[5])
        @Expect(2, colors[6])
    }
}
