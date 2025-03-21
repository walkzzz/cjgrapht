package cjgrapht.test.graph

import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.graph.*
import std.collection.*

@Test
public class DefaultGraphMappingTest {
    private let v1: String = "v1"
    private let v2: String = "v2"
    private let v3: String = "v3"
    private let v4: String = "v4"
    private let v5: String = "v5"

    @TestCase
    public func testVertexCorrespondence(): Unit {
        let graph1 = DirectedMultigraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})
        let graph2 = DirectedMultigraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})

        graph1.addVertex(v1)
        graph1.addVertex(v2)
        graph2.addVertex(v3)
        graph2.addVertex(v4)

        let g1ToG2 = HashMap<String, String>()
        g1ToG2.put(v1, v3)
        g1ToG2.put(v2, v4)

        let g2ToG1 = HashMap<String, String>()
        g2ToG1.put(v3, v1)
        g2ToG1.put(v4, v2)

        let mapping = DefaultGraphMapping<String, DefaultEdge<String>>(g1ToG2, g2ToG1, graph1, graph2)

        @Expect(Some(v3), mapping.getVertexCorrespondence(v1, true))
        @Expect(Some(v1), mapping.getVertexCorrespondence(v3, false))
        @Expect(None, mapping.getVertexCorrespondence("nonexistent", true))
    }

    @TestCase
    public func testEdgeCorrespondence(): Unit {
        let graph1 = DirectedMultigraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})
        let graph2 = DirectedMultigraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})

        graph1.addVertex(v1)
        graph1.addVertex(v2)
        let edge1 = graph1.addEdge(v1, v2).getOrThrow()

        graph2.addVertex(v3)
        graph2.addVertex(v4)
        let edge2 = graph2.addEdge(v3, v4).getOrThrow()

        let g1ToG2 = HashMap<String, String>()
        g1ToG2.put(v1, v3)
        g1ToG2.put(v2, v4)

        let g2ToG1 = HashMap<String, String>()
        g2ToG1.put(v3, v1)
        g2ToG1.put(v4, v2)

        let mapping = DefaultGraphMapping<String, DefaultEdge<String>>(g1ToG2, g2ToG1, graph1, graph2)

        @Expect(Some(edge2), mapping.getEdgeCorrespondence(edge1, true))
        @Expect(Some(edge1), mapping.getEdgeCorrespondence(edge2, false))
    }

    @TestCase
    public func testEmptyGraphs(): Unit {
        let graph1 = DirectedMultigraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})
        let graph2 = DirectedMultigraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})

        let g1ToG2 = HashMap<String, String>()
        let g2ToG1 = HashMap<String, String>()

        let mapping = DefaultGraphMapping<String, DefaultEdge<String>>(g1ToG2, g2ToG1, graph1, graph2)

        @Expect(None, mapping.getVertexCorrespondence(v1, true))
        @Expect(None, mapping.getEdgeCorrespondence(DefaultEdge<String>(), true)) 
    }

    @TestCase
    public func testPartialVertexMapping(): Unit {
        let graph1 = DirectedMultigraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})
        let graph2 = DirectedMultigraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})

        graph1.addVertex(v1)
        graph1.addVertex(v2)
        graph2.addVertex(v3)

        let g1ToG2 = HashMap<String, String>()
        g1ToG2.put(v1, v3)

        let g2ToG1 = HashMap<String, String>()
        g2ToG1.put(v3, v1)

        let mapping = DefaultGraphMapping<String, DefaultEdge<String>>(g1ToG2, g2ToG1, graph1, graph2)

        @Expect(Some(v3), mapping.getVertexCorrespondence(v1, true))
        @Expect(None, mapping.getVertexCorrespondence(v2, true))
        @Expect(None, mapping.getVertexCorrespondence(v4, false))
    }

    @TestCase
    public func testInvalidEdgeMapping(): Unit {
        let graph1 = DirectedMultigraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})
        let graph2 = DirectedMultigraph<String, DefaultEdge<String>>({=> DefaultEdge<String>()})

        graph1.addVertex(v1)
        graph1.addVertex(v2)
        let edge1 = graph1.addEdge(v1, v2).getOrThrow()

        graph2.addVertex(v3)
        graph2.addVertex(v4)

        let g1ToG2 = HashMap<String, String>()
        g1ToG2.put(v1, v3)

        let g2ToG1 = HashMap<String, String>()
        g2ToG1.put(v3, v1)

        let mapping = DefaultGraphMapping<String, DefaultEdge<String>>(g1ToG2, g2ToG1, graph1, graph2)

        @Expect(None, mapping.getEdgeCorrespondence(edge1, true))
    }
}
