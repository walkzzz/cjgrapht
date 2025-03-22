package cjgrapht.generate

import cjgrapht.graph.*
import std.collection.*

public class ComplementGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString {
    private let graph: Graph<V, E>
    private let generateSelfLoops: Bool

    public init(graph: Graph<V, E>) {
        this.graph = graph
        this.generateSelfLoops = false
    }

    public ComplementGraphGenerator(graph: Graph<V, E>, generateSelfLoops: Bool) {
        this.graph = GraphTests.requireDirectedOrUndirected(graph)
        this.generateSelfLoops = generateSelfLoops
    }

    public func generateGraph(target: Graph<V, E>, _: ?Map<String, V>): Unit {
        Graphs.addAllVertices(target, graph.vertexSet())

        if (graph.getType().isDirected()) {
            for (u in graph.vertexSet()) {
                for (v in graph.vertexSet()) {
                    if (u == v) {
                        continue
                    } else if (!graph.containsEdge(u, v)) {
                        target.addEdge(u, v)
                    }
                }
            }
        } else {
            // undirected graph
            let vertices = ArrayList<V>(graph.vertexSet())
            for (i in 0..(vertices.size - 1)) {
                for (j in (i + 1)..vertices.size) {
                    let u = vertices[i]
                    let v = vertices[j]

                    if (!graph.containsEdge(u, v)) {
                        target.addEdge(u, v)
                    }
                }
            }
        }

        if (generateSelfLoops && target.getType().isAllowingSelfLoops()) {
            for (v in graph.vertexSet()) {
                if (!graph.containsEdge(v, v)) {
                    target.addEdge(v, v)
                }
            }
        }
    }
}
