package cjgrapht.test.alg.tour

import cjgrapht.alg.spanning.*
import cjgrapht.alg.tour.*
import cjgrapht.generate.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*
import std.random.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class TwoOptHeuristicTSPTest {
    @TestCase
    public func testWikiExampleSymmetric4Cities(): Unit {
        let g = SimpleWeightedGraph<String, DefaultWeightedEdge<String>>(
            SupplierUtil<String>.createDefaultWeightedEdgeSupplier())

        g.addVertex("A");
        g.addVertex("B");
        g.addVertex("C");
        g.addVertex("D");
        g.setEdgeWeight(g.addEdge("A", "B").getOrThrow(), 20.0);
        g.setEdgeWeight(g.addEdge("A", "C").getOrThrow(), 42.0);
        g.setEdgeWeight(g.addEdge("A", "D").getOrThrow(), 35.0);
        g.setEdgeWeight(g.addEdge("B", "C").getOrThrow(), 30.0);
        g.setEdgeWeight(g.addEdge("B", "D").getOrThrow(), 34.0);
        g.setEdgeWeight(g.addEdge("C", "D").getOrThrow(), 12.0);

        let tour = TwoOptHeuristicTSP<String, DefaultWeightedEdge<String>>().getTour(g).getOrThrow()
        Helper.assertHamiltonian(g, tour)
    }

    @TestCase
    public func testComplete(): Unit {
        let maxSize = 50
        for (i in 1..maxSize) {
            let g = SimpleGraph<Int64, DefaultEdge<Int64>>(SupplierUtil<Int64>.createIntegerSupplier(),
                SupplierUtil<Int64>.DEFAULT_EDGE_SUPPLIER, false)
            let generator = CompleteGraphGenerator<Int64, DefaultEdge<Int64>>(i);
            generator.generateGraph(g);

            let tour = TwoOptHeuristicTSP<Int64, DefaultEdge<Int64>>().getTour(g).getOrThrow()
            Helper.assertHamiltonian(g, tour)
        }
    }

    @TestCase
    public func testStar(): Unit {
        let g = SimpleWeightedGraph<String, DefaultWeightedEdge<String>>(
            SupplierUtil<String>.createDefaultWeightedEdgeSupplier())

        g.addVertex("1");
        g.addVertex("2");
        g.addVertex("3");
        g.addVertex("4");
        g.addVertex("5");
        g.addVertex("6");

        g.setEdgeWeight(g.addEdge("1", "2").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("1", "3").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("1", "4").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("1", "5").getOrThrow(), 2.0);
        g.setEdgeWeight(g.addEdge("1", "6").getOrThrow(), 2.0);

        g.setEdgeWeight(g.addEdge("2", "3").getOrThrow(), 2.0);
        g.setEdgeWeight(g.addEdge("2", "4").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("2", "5").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("2", "6").getOrThrow(), 2.0);

        g.setEdgeWeight(g.addEdge("3", "4").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("3", "5").getOrThrow(), 2.0);
        g.setEdgeWeight(g.addEdge("3", "6").getOrThrow(), 1.0);

        g.setEdgeWeight(g.addEdge("4", "5").getOrThrow(), 1.0);
        g.setEdgeWeight(g.addEdge("4", "6").getOrThrow(), 1.0);

        g.setEdgeWeight(g.addEdge("5", "6").getOrThrow(), 1.0);

        let tour = TwoOptHeuristicTSP<String, DefaultWeightedEdge<String>>().getTour(g).getOrThrow();
        Helper.assertHamiltonian(g, tour)

        let mstWeight = KruskalMinimumSpanningTree<String, DefaultWeightedEdge<String>>(g)
            .getSpanningTree()
            .getWeight()
        let tourWeight = tour.getWeight()
        @Expect(mstWeight * 2.0 >= tourWeight)
    }

    @TestCase
    public func testInvalidInstanceDirected(): Unit {
        let g = SimpleDirectedGraph<String, DefaultEdge<String>>(SupplierUtil<String>.createDefaultEdgeSupplier())
        @AssertThrows[IllegalArgumentException]({
            TwoOptHeuristicTSP<String, DefaultEdge<String>>().getTour(g);
        })
    }

    @TestCase
    public func testInvalidInstanceNotComplete(): Unit {
        let g = SimpleWeightedGraph<String, DefaultWeightedEdge<String>>(
            SupplierUtil<String>.createDefaultWeightedEdgeSupplier())
        g.addVertex("A");
        g.addVertex("B");
        g.addVertex("C");
        g.setEdgeWeight(g.addEdge("A", "B").getOrThrow(), 20.0);
        g.setEdgeWeight(g.addEdge("A", "C").getOrThrow(), 42.0);

        @AssertThrows[IllegalArgumentException]({
            TwoOptHeuristicTSP<String, DefaultWeightedEdge<String>>().getTour(g);
        })
    }
}

protected class Helper<V, E> where E <: Equatable<E> & ToString & Hashable, V <: Equatable<V> & ToString & Hashable {
    public init() {}

    @TestCase
    public static func assertHamiltonian(g: Graph<V, E>, path: GraphPath<V, E>) {
        let tourVertices: ArrayList<V> = path.getVertexList();
        let tourEdges: ArrayList<E> = path.getEdgeList();

        // check tour length, beginning and end of the tour
        @Expect(path.getStartVertex() == path.getEndVertex())
        @Expect(path.getStartVertex().getOrThrow() == tourVertices[0])
        if (g.vertexSet().size == 1) {
            @Expect(tourEdges.isEmpty())
            @Expect(path.getWeight() == 0.0)
            return;
        }

        @Expect(g.vertexSet().size == tourVertices.size - 1)
        @Expect(g.vertexSet().size == tourEdges.size)

        // check tour with edges
        var weight: Float64 = 0.0
        var v: V = path.getStartVertex().getOrThrow();
        let visited = HashSet<V>()
        for (e in tourEdges) {
            v = Graphs.getOppositeVertex(g, e, v)
            @Expect(visited.put(v))
            weight += g.getEdgeWeight(e)
        }
        @Expect(path.getWeight() == weight)
        @Expect(visited.size == tourVertices.size - 1)
        @Expect(visited.size == g.vertexSet().size)

        // check tour with vertices
        visited.clear()
        let start: V = tourVertices[0]
        visited.put(start)
        for (i in 1..tourVertices.size) {
            let v: V = tourVertices[i]
            if (i == tourVertices.size - 1) {
                @Expect(v == start)
            } else {
                @Expect(visited.put(v))
            }
        }
        @Expect(visited.size, g.vertexSet().size)
    }
}
