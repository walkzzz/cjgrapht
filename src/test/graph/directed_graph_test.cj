package cjgrapht.test.graph

import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.graph.*

@Test
public class DirectedGraphTest {
    private var v1: String = "v1";
    private var v2: String = "v2";
    private var v3: String = "v3";
    @TestCase
    public func testEdgeSetFactory(): Unit {
        var g: DirectedMultigraph<String, DefaultEdge<String>> = LinkedHashSetDirectedMultigraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()});

        g.addVertex(v1);
        g.addVertex(v2);
        g.addVertex(v3);

        var e1: ?DefaultEdge<String> = g.addEdge(v1, v2);
        var e2: ?DefaultEdge<String> = g.addEdge(v2, v1);
        var e3: ?DefaultEdge<String> = g.addEdge(v2, v3);
        var e4: ?DefaultEdge<String> = g.addEdge(v3, v1);

        var iter: Iterator<DefaultEdge<String>> = g.edgeSet().iterator();
        @Expect(e1, iter.next())
        @Expect(e2, iter.next())
        @Expect(e3, iter.next())
        @Expect(e4, iter.next())
        let i = iter.next();
        @Expect(!(i.isSome()))

        //TODO
        //@Expect("([v1, v2, v3], [(v1,v2), (v2,v1), (v2,v3), (v3,v1)])", g.toString());
    }

    @TestCase
    public func testEdgeOrderDeterminism(): Unit {
        var g: DirectedMultigraph<String, DefaultEdge<String>> = LinkedHashSetDirectedMultigraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()});
        g.addVertex(v1);
        g.addVertex(v2);
        g.addVertex(v3);

        var e1: ?DefaultEdge<String> = g.addEdge(v1, v2);
        var e2: ?DefaultEdge<String> = g.addEdge(v2, v3);
        var e3: ?DefaultEdge<String> = g.addEdge(v3, v1);

        var iter: Iterator<DefaultEdge<String>> = g.edgeSet().iterator();
        //println(g.degreeOf(v1))
        @Expect(e1, iter.next())
        @Expect(e2, iter.next())
        @Expect(e3, iter.next())
    }

    @TestCase
    public func testEdgesOf(): Unit {
        var g: Graph<String, DefaultEdge<String>> = createMultiTriangle();
        @Expect(3, g.edgesOf(v1).size)
        @Expect(3, g.edgesOf(v2).size)
        @Expect(2, g.edgesOf(v3).size)
    }

    @TestCase
    public func testInDegreeOf(): Unit {
        var g: Graph<String, DefaultEdge<String>> = createMultiTriangle();

        @Expect(2, g.inDegreeOf(v1))
        @Expect(1, g.inDegreeOf(v2))
        @Expect(1, g.inDegreeOf(v3))
    }

    @TestCase
    public func testOutDegreeOf(): Unit {
        var g: Graph<String, DefaultEdge<String>> = createMultiTriangle();

        @Expect(1, g.outDegreeOf(v1))
        @Expect(2, g.outDegreeOf(v2))
        @Expect(1, g.outDegreeOf(v3))
    }

    @TestCase
    public func testVertexOrderDeterminism(): Unit {
        var g: Graph<String, DefaultEdge<String>> = createMultiTriangle();
        var iter: Iterator<String> = g.vertexSet().iterator();
        @Expect(v1, iter.next())
        @Expect(v2, iter.next())
        @Expect(v3, iter.next())
    }

    private func createMultiTriangle(): Graph<String, DefaultEdge<String>> {
        let g = DirectedMultigraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()});
        initMultiTriangle(g);
        return g;
    }

    private func initMultiTriangle(g: Graph<String, DefaultEdge<String>>): Unit {
        g.addVertex(v1);
        g.addVertex(v2);
        g.addVertex(v3);
        g.addEdge(v1, v2);
        g.addEdge(v2, v1);
        g.addEdge(v2, v3);
        g.addEdge(v3, v1);
    }
}

private class LinkedHashSetDirectedMultigraph<V, E> <: DirectedMultigraph<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public LinkedHashSetDirectedMultigraph(edgeSupplier: () -> E) {
        super(edgeSupplier);
    }
}
