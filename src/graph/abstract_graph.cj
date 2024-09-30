package cjgrapht.graph

import cjgrapht.*
import std.collection.*

public abstract class AbstractGraph<V, E> <: Graph<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    protected AbstractGraph() {
    }

    public func containsEdge(sourceVertex: V, targetVertex: V): Bool {
        return getEdge(sourceVertex, targetVertex).isSome();
    }

    public open func removeAllEdges(edges: Collection<E>): Bool {
        var modified: Bool = false;

        for (e in edges) {
            modified ||= removeEdge(e)
        }

        return modified;
    }

    public open func removeAllEdges(sourceVertex: V, targetVertex: V): ?Set<E> {
        var removed = getAllEdges(sourceVertex, targetVertex);
        if (removed.isNone()) {
            return None
        }
        removeAllEdges(removed.getOrThrow());

        return removed;
    }

    public open func removeAllVertices(vertices: Collection<V>): Bool {
        var modified = false;

        for (v in vertices) {
            modified = removeVertex(v) || modified
        }

        return modified;
    }

    protected func assertVertexExist(v: V): Bool {
        if (containsVertex(v)) {
            return true;
        } else {
            throw Exception("no such vertex in graph: ${v}");
        }
    }

    protected func removeAllEdges(edges: ArrayList<E>): Bool {
        var modified: Bool = false;

        for (edge in edges) {
            modified = removeEdge(edge) || modified
        }

        return modified;
    }

    protected func toStringFromSets(vertexSet: Collection<V>, edgeSet: Collection<E>, directed: Bool): String {
        var renderedEdges =ArrayList<String>();
        
        //TODO
        throw Exception("not implemented")
        
    }
}
