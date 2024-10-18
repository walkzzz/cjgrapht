package cjgrapht.test.graph

import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.graph.*

@Test
public class GenericGraphsTest {
    var objectGraph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
        {=> DefaultEdge<String>()});
    var fooFooGraph: Graph<FooVertex<Int64>, FooEdge<String>> = SimpleGraph<FooVertex<Int64>, FooEdge<String>>(
        {=> FooEdge<String>()});
    var barBarGraph: Graph<BarVertex<Int64>, BarEdge<String>> = SimpleGraph<BarVertex<Int64>, BarEdge<String>>(
        {=> BarEdge<String>()});

    @TestCase
    public func testLegalInsertStringGraph(): Unit {
        var v1: String = "Vertex1";
        var v2: String = "Vertex2";
        objectGraph.addVertex(v1);
        objectGraph.addVertex(v2);
        objectGraph.addEdge(v1, v2);
    }
    @TestCase
    public func testLegalInsertFooGraph(): Unit {
        var v1: FooVertex<Int64> = FooVertex();
        var v2: FooVertex<Int64> = FooVertex();
        var vb1: BarVertex<Int64> = BarVertex();
        var vb2: BarVertex<Int64> = BarVertex();
        fooFooGraph.addVertex(v1);
        fooFooGraph.addVertex(v2);
        fooFooGraph.addVertex(vb1);
        fooFooGraph.addVertex(vb2);
        fooFooGraph.addEdge(v1, v2);
        fooFooGraph.addEdge(vb1, vb2);
        fooFooGraph.addEdge(v1, vb2);
        fooFooGraph.addEdge(v1, v2, BarEdge());
        fooFooGraph.addEdge(v1, vb2, BarEdge());
        fooFooGraph.addEdge(vb1, vb2, BarEdge());
    }
    @TestCase
    public func testLegalInsertBarGraph(): Unit {
        var v1: BarVertex<Int64> = BarVertex();
        var v2: BarVertex<Int64> = BarVertex();
        barBarGraph.addVertex(v1);
        barBarGraph.addVertex(v2);
        barBarGraph.addEdge(v1, v2);
    }
    @TestCase
    public func testLegalInsertFooBarGraph(): Unit {
        var v1: FooVertex<Int64> = FooVertex();
        var v2: FooVertex<Int64> = FooVertex();
        var vb1: BarVertex<Int64> = BarVertex();
        var vb2: BarVertex<Int64> = BarVertex();
        fooFooGraph.addVertex(v1);
        fooFooGraph.addVertex(v2);
        fooFooGraph.addVertex(vb1);
        fooFooGraph.addVertex(vb2);
        fooFooGraph.addEdge(v1, v2);
        fooFooGraph.addEdge(vb1, vb2);
        fooFooGraph.addEdge(v1, vb2);
    }
    @TestCase
    public func testAlissaHacker(): Unit {
        var g: Graph<String, CustomEdge<String>> = DefaultDirectedGraph<String, CustomEdge<String>>(
            {=> CustomEdge<String>()});
        g.addVertex("a");
        g.addVertex("b");
        g.addEdge("a", "b");
        var custom: CustomEdge<String> = g.getEdge("a", "b").getOrThrow();
        var s: String = custom.toString1();
        @Expect("Alissa P. Hacker approves the edge from a to b", s)
    }
    @TestCase
    public func testEqualButNotSameVertex(): Unit {
        var v1: EquivVertex<String> = EquivVertex<String>();
        var v2: EquivVertex<String> = EquivVertex<String>()
        var g: EquivGraph<String, DefaultEdge<String>> = EquivGraph<String, DefaultEdge<String>>();
        g.addVertex(v1);
        g.addVertex(v2);
        g.addEdge(v1, v2, DefaultEdge<DefaultEdge<String>>());
        g.addEdge(v2, v1, DefaultEdge<DefaultEdge<String>>());
        @Expect(2, g.degreeOf(v1))
        @Expect(2, g.degreeOf(v2))
    }

    public func setUp(): Unit {
        objectGraph = DefaultDirectedGraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})
        fooFooGraph = SimpleGraph<FooVertex<Int64>, FooEdge<String>>({=> FooEdge<String>()})
        barBarGraph = SimpleGraph<BarVertex<Int64>, BarEdge<String>>({=> BarEdge<String>()})
    }
}

public class CustomEdge<V> <: DefaultEdge<V> & ToString & Equatable<CustomEdge<V>> & Hashable where V <: Equatable<V> & ToString & Hashable {
    public func toString1(): String {
        return "Alissa P. Hacker approves the edge from ${getSource()} to ${getTarget()}";
    }
    //cannot override function 'toString'
    public operator func ==(other: CustomEdge<V>): Bool {
        return refEq(this, other)
    }

    public operator func !=(other: CustomEdge<V>): Bool {
        return !(this == other)
    }
}

public class EquivVertex<V> <: ToString & Equatable<EquivVertex<V>> & Hashable where V <: Equatable<V> & ToString & Hashable {
    public func equals(o: Object): Bool {
        return true;
    }

    public func hashCode(): Int64 {
        return 1;
    }
    public func toString(): String {
        return "()"
    }

    public operator func ==(other: EquivVertex<V>): Bool {
        return refEq(this, other)
    }

    public operator func !=(other: EquivVertex<V>): Bool {
        return !(this == other)
    }
}

public class EquivGraph<V, E> <: AbstractBaseGraph<EquivVertex<V>, DefaultEdge<E>> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString & Hashable {
    public EquivGraph() {
        super(
            {=> {=> EquivVertex<V>()}()},
            {=> {=> DefaultEdge<E>()}()},
            DefaultGraphType.directedPseudograph().asUnweighted()
        );
    }
}

public open class FooEdge<V> <: DefaultEdge<V> & ToString & Equatable<FooEdge<V>> where V <: Equatable<V> & ToString & Hashable {
    public operator func ==(other: FooEdge<V>): Bool {
        return refEq(this, other)
    }

    public operator func !=(other: FooEdge<V>): Bool {
        return !(this == other)
    }
}

protected open class FooVertex<V> <: Equatable<FooVertex<V>> & ToString & Hashable where V <: Equatable<V> & ToString & Hashable {
    var str: String

    public FooVertex() {
        super();
        str = "empty foo"
    }

    public init(s: String) {
        str = s
    }

    public func toString(): String {
        return str;
    }

    public operator func ==(other: FooVertex<V>): Bool {
        return refEq(this, other)
    }

    public operator func !=(other: FooVertex<V>): Bool {
        return !(this == other)
    }

    public func hashCode(): Int64 {
        var hasher = DefaultHasher()
        hasher.write(str.hashCode())
        return hasher.finish()
    }
}

public class BarEdge<V> <: FooEdge<V> & ToString & Equatable<BarEdge<V>> where V <: Equatable<V> & ToString & Hashable {
    public operator func ==(other: BarEdge<V>): Bool {
        return refEq(this, other)
    }

    public operator func !=(other: BarEdge<V>): Bool {
        return !(this == other)
    }
}

protected class BarVertex<V> <: FooVertex<V> & ToString & Hashable & Equatable<BarVertex<V>> where V <: Equatable<V> & ToString & Hashable {
    public BarVertex() {
        super("empty bar");
    }

    public operator func ==(other: BarVertex<V>): Bool {
        return refEq(this, other)
    }

    public operator func !=(other: BarVertex<V>): Bool {
        return !(this == other)
    }
}
