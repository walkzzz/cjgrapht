package cjgrapht.test.alg.scoring

import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.alg.interfaces.*
import cjgrapht.alg.scoring.*
import cjgrapht.graph.*


@Test
public class CorenessTest {
    @TestCase
    public func testGraph() {
        let g = SimpleGraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})

        Graphs.addAllVertices(g, ["a", "b", "c", "d", "e", "f", "g", "h"])
        g.addEdge("b", "c")
        g.addEdge("c", "d")
        g.addEdge("c", "e")
        g.addEdge("e", "f")
        g.addEdge("e", "g")
        g.addEdge("e", "h")
        g.addEdge("f", "g")
        g.addEdge("f", "h")
        g.addEdge("g", "h")

        let pr = Coreness(g)

        @Expect(0,pr.getVertexScore("a"))
        @Expect(1,pr.getVertexScore("b"))
        @Expect(1,pr.getVertexScore("c"))
        @Expect(1, pr.getVertexScore("d"))
        @Expect(3, pr.getVertexScore("e"))
        @Expect(3, pr.getVertexScore("f"))
        @Expect(3, pr.getVertexScore("g"))
        @Expect(3, pr.getVertexScore("h"))

        @Expect(3, pr.getDegeneracy())
    }

    @TestCase
    public func testAnotherGraph() {
        let g = SimpleGraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})

        Graphs.addAllVertices(g, ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k"])
        g.addEdge("b", "c");
        g.addEdge("c", "d");
        g.addEdge("c", "e");
        g.addEdge("e", "f");
        g.addEdge("e", "g");
        g.addEdge("e", "h");
        g.addEdge("f", "g");
        g.addEdge("f", "h");
        g.addEdge("f", "i");
        g.addEdge("g", "h");
        g.addEdge("i", "j");
        g.addEdge("i", "k");
        g.addEdge("j", "k");

        let pr = Coreness(g)

        @Expect(0, pr.getVertexScore("a"))
        @Expect(1, pr.getVertexScore("b"))
        @Expect(1, pr.getVertexScore("c"))
        @Expect(1, pr.getVertexScore("d"))
        @Expect(3, pr.getVertexScore("e"))
        @Expect(3, pr.getVertexScore("f"))
        @Expect(3, pr.getVertexScore("g"))
        @Expect(3, pr.getVertexScore("h"))
        @Expect(2, pr.getVertexScore("i"))
        @Expect(2, pr.getVertexScore("j"))
        @Expect(2, pr.getVertexScore("k"))

        @Expect(3, pr.getDegeneracy())
    }

    @TestCase
    public func testSingletonGraph() {
        let g = SimpleGraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})

        Graphs.addAllVertices(g, ["a"])

        let pr = Coreness(g)

        @Expect(0, pr.getVertexScore("a"))
        @Expect(0, pr.getDegeneracy())
    }

    @TestCase
    public func testEmptyGraph() {
        let g = SimpleGraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})

        let pr = Coreness(g)

        @Expect(pr.getScores().isEmpty())
    }

    @TestCase
    public func testNonExistantVertex() {
        let g = SimpleGraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})

        Graphs.addAllVertices(g, ["a"])

        let pr = Coreness(g)

        @ExpectThrows[Exception](pr.getVertexScore("unknown"))
    }
}
