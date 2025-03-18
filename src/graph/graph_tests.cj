package cjgrapht.graph

import std.collection.*
import std.collection.concurrent.*
import cjgrapht.*
import cjgrapht.util.*
import std.math.*

public abstract class GraphTests<V, E> where E <: Equatable<E> & ToString, V <: Equatable<V> & ToString & Hashable {
    private static const GRAPH_MUST_BE_DIRECTED_OR_UNDIRECTED = "Graph must be directed or undirected"
    public static func isEmpty(graph: Graph<V, E>): Bool {
        return graph.edgeSet().isEmpty()
    }

    public static func isSimple(graph: Graph<V, E>): Bool {
        let graphType: GraphType = graph.getType();
        if (graphType.isSimple()) {
            return true
        }

        for (v in graph.vertexSet()) {
            let neighbors = HashSet<V>()
            for (e in graph.outgoingEdgesOf(v)) {
                let u = Graphs.getOppositeVertex(graph, e, v);
                if (u == v || !neighbors.put(u)) {
                    return false;
                }
            }
        }

        return true
    }

    public static func hasSelfLoops(graph: Graph<V, E>): Bool {
        if (!graph.getType().isAllowingSelfLoops()) {
            return false;
        }

        // 未检测到类型则开始遍历
        for (e in graph.edgeSet()) {
            if (graph.getEdgeSource(e) == graph.getEdgeTarget(e)) {
                return true;
            }
        }
        return false;
    }

    public static func hasMultipleEdges(graph: Graph<V, E>): Bool {
        if (!graph.getType().isAllowingMultipleEdges()) {
            return false;
        }

        // 未检测到类型则开始遍历
        for (v in graph.vertexSet()) {
            let neighbors = HashSet<V>()
            for (e in graph.outgoingEdgesOf(v)) {
                let u = Graphs.getOppositeVertex(graph, e, v);
                if (!neighbors.put(u)) {
                    return true;
                }
            }
        }
        return false;
    }

    @OverflowThrowing
    public static func multiplyExact(a: Int64, b: Int64): Int64 {
        let z = a * b
        return z
    }

    public static func isComplete(graph: Graph<V, E>): Bool {
        let n: Int = graph.vertexSet().size
        let allEdges: Int64

        if (graph.getType().isDirected()) {
            allEdges = multiplyExact(n, n - 1)
        } else if (graph.getType().isUndirected()) {
            if (n % 2 == 0) {
                allEdges = multiplyExact(n / 2, n - 1)
            } else {
                allEdges = multiplyExact(n, (n - 1) / 2)
            }
        } else {
            throw Exception(GRAPH_MUST_BE_DIRECTED_OR_UNDIRECTED)
        }

        return graph.edgeSet().size == allEdges && isSimple(graph)
    }

    // TODO 函数：requireUndirected、requireWeighted
}
