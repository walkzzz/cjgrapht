package cjgrapht.alg.transform

import cjgrapht.graph.*

public class LineGraphConverter<V, E, EE> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable, EE <: Equatable<EE> & ToString & Hashable {
    private let graph: Graph<V, E>

    public LineGraphConverter(graph: Graph<V, E>) {
        this.graph = graph
    }

    public func convertToLineGraph(target: Graph<E, EE>) {
        this.convertToLineGraph(target, None)
    }

    public func convertToLineGraph(target: Graph<E, EE>, weightFunction: ?(E, E) -> Float64) {
        Graphs.addAllVertices(target, graph.edgeSet());
        if (graph.getType().isDirected()) {
            for (vertex in graph.vertexSet()) {
                for (e1 in graph.incomingEdgesOf(vertex)) {
                    for (e2 in graph.outgoingEdgesOf(vertex)) {
                        let edge = target.addEdge(e1, e2)
                        if (let Some(weightFunctionUnWarp) <- weightFunction) {
                            target.setEdgeWeight(edge.getOrThrow(), weightFunctionUnWarp(e1, e2))
                        }
                    }
                }
            }
        } else { // undirected graph
            for (v in graph.vertexSet()) {
                for (e1 in graph.edgesOf(v)) {
                    for (e2 in graph.edgesOf(v)) {
                        if (e1 != e2) {
                            let edge = target.addEdge(e1, e2)
                            if (let Some(weightFunctionUnWarp) <- weightFunction) {
                                target.setEdgeWeight(edge.getOrThrow(), weightFunctionUnWarp(e1, e2))
                            }
                        }
                    }
                }
            }
        }
    }
}
