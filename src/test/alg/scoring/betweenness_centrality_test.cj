package cjgrapht.test.alg.scoring

import std.unittest.*
import std.unittest.testmacro.*
import cjgrapht.graph.*
import std.collection.*

@Test
public class BetweennessCentralityTest{

    private func createWeighted5(): Graph<String, DefaultWeightedEdge<String>>{
        let g: Graph<String, DefaultWeightedEdge<String>> = SimpleDirectedWeightedGraph<String, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()});
        g.addVertex("A");
        g.addVertex("B");
        g.addVertex("C");
        g.addVertex("D");
        g.addVertex("E");
        g.addVertex("F");
        g.addVertex("G");

        var e: DefaultWeightedEdge<String>;

        e = g.addEdge("A", "B").getOrThrow();
        g.setEdgeWeight(e, 0.7);

        e = g.addEdge("A", "D").getOrThrow();
        g.setEdgeWeight(e, 0.3);

        e = g.addEdge("B", "C").getOrThrow();
        g.setEdgeWeight(e, 0.9);

        e = g.addEdge("C", "A").getOrThrow();
        g.setEdgeWeight(e, 1.3);

        e = g.addEdge("C", "D").getOrThrow();
        g.setEdgeWeight(e, 0.57);

        e = g.addEdge("D", "B").getOrThrow();
        g.setEdgeWeight(e, 1.0);

        e = g.addEdge("D", "E").getOrThrow();
        g.setEdgeWeight(e, 0.8);

        e = g.addEdge("D", "F").getOrThrow();
        g.setEdgeWeight(e, 0.2);

        e = g.addEdge("E", "G").getOrThrow();
        g.setEdgeWeight(e, 0.4);

        e = g.addEdge("F", "E").getOrThrow();
        g.setEdgeWeight(e, 0.6);

        e = g.addEdge("G", "F").getOrThrow();
        g.setEdgeWeight(e, 0.2);

        return g;
    }

    private func createWeighted6(): Graph<Int64, DefaultWeightedEdge<String>>{
        let g: Graph<Int64, DefaultWeightedEdge<String>> = SimpleDirectedWeightedGraph<Int64, DefaultWeightedEdge<String>>(
            {=> DefaultWeightedEdge<String>()});

        g.addVertex(0);
        g.addVertex(1);
        g.addVertex(2);

        var e: DefaultWeightedEdge<String>;

        e = g.addEdge(2, 1).getOrThrow();
        g.setEdgeWeight(e, 1.0);

        e = g.addEdge(1, 0).getOrThrow();
        g.setEdgeWeight(e, 1.0);

        e = g.addEdge(2, 0).getOrThrow();
        g.setEdgeWeight(e, 49.0);

        return g;
    }
} 