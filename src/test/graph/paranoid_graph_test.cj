package cjgrapht.test.graph

import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.*
import cjgrapht.graph.*

@Test
public class ParanoidGraphTest {
    @TestCase
    public func testAddVertex(): Unit {
        let baseGraph: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()});
        let g: ParanoidGraph<Int, DefaultEdge<String>> = ParanoidGraph<Int, DefaultEdge<String>>(baseGraph);
        g.addVertex(1);
        @Expect(g.containsVertex(1))
    }

    @TestCase
    public func testAddEdge(): Unit {
        let baseGraph: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()});
        let g: ParanoidGraph<Int, DefaultEdge<String>> = ParanoidGraph<Int, DefaultEdge<String>>(baseGraph);
        g.addVertex(1);
        g.addVertex(2);
        let eOption: ?DefaultEdge<String> = g.addEdge(1, 2);
        let e = eOption.getOrThrow();
        @Expect(g.containsEdge(e))
    }

    @TestCase
    public func testAddDuplicateVertex(): Unit {
        let baseGraph: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()});
        let g: ParanoidGraph<Int, DefaultEdge<String>> = ParanoidGraph<Int, DefaultEdge<String>>(baseGraph);
        g.addVertex(1);
        let _ = @ExpectThrows(g.addVertex(1))
    }

    @TestCase
    public func testAddDuplicateEdge(): Unit {
        let baseGraph: Graph<Int, DefaultEdge<String>> = SimpleGraph<Int, DefaultEdge<String>>({=> DefaultEdge<String>()});
        let g: ParanoidGraph<Int, DefaultEdge<String>> = ParanoidGraph<Int, DefaultEdge<String>>(baseGraph);
        g.addVertex(1);
        g.addVertex(2);
        g.addEdge(1, 2);
        let _ = @ExpectThrows(g.addEdge(1, 2))
    }
}
