package cjgrapht.graph

import std.collection.*

public class TestUtil {
    public static func constructGraph(graph: Graph<Int64, DefaultEdge<String>>, edges: Array<Array<Int64>>): Unit {
        let weighted: Bool
        if (edges[0].size > 2) {
            weighted = true
        } else {
            weighted = false
        }

        for (edge in edges) {
            let graphEdge: DefaultEdge<String> = Graphs.addEdgeWithVertices(graph, edge[0], edge[1]).getOrThrow()
            if (weighted) {
                graph.setEdgeWeight(graphEdge, Float64(edge[2]))
            }
        }
    }

    public static func constructGraph(graph: Graph<String, DefaultEdge<String>>, edges: Array<Array<String>>): Unit {
        for (edge in edges) {
            Graphs.addEdgeWithVertices(graph, edge[0], edge[1])
        }
    }
    public static func createUndirected(edges: Array<Array<String>>): Graph<String, DefaultEdge<String>> {
        let graph: Graph<String, DefaultEdge<String>> = DefaultUndirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        constructGraph(graph, edges)
        return graph
    }

    public static func createUndirected(edges: Array<Array<Int64>>): Graph<Int64, DefaultEdge<String>> {
        let graph: Graph<Int64, DefaultEdge<String>> = DefaultUndirectedGraph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        constructGraph(graph, edges)
        return graph
    }

    public static func createDirected(edges: Array<Array<String>>): Graph<String, DefaultEdge<String>> {
        let graph: Graph<String, DefaultEdge<String>> = DefaultDirectedGraph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        constructGraph(graph, edges)
        return graph
    }

    public static func createDirected(edges: Array<Array<Int64>>): Graph<Int64, DefaultEdge<String>> {
        let graph: Graph<Int64, DefaultEdge<String>> = DefaultDirectedGraph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        constructGraph(graph, edges)
        return graph
    }

    public static func createPseudograph(edges: Array<Array<String>>): Graph<String, DefaultEdge<String>> {
        let graph: Graph<String, DefaultEdge<String>> = WeightedPseudograph<String, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        constructGraph(graph, edges)
        return graph
    }

    public static func createPseudograph(edges: Array<Array<Int64>>): Graph<Int64, DefaultEdge<String>> {
        let graph: Graph<Int64, DefaultEdge<String>> = WeightedPseudograph<Int64, DefaultEdge<String>>(
            {=> DefaultEdge<String>()})
        constructGraph(graph, edges)
        return graph
    }
}
