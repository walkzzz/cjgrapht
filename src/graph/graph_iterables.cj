package cjgrapht.graph

import cjgrapht.util.*
import std.collection.*

public interface GraphIterables<V, E> where E <: Equatable<E> & ToString, V <: Equatable<V> & ToString {
    func getGraph(): Graph<V, E>

    func edges(): Iterable<E> {
        return LiveIterableWrapper<E>({=> getGraph().edgeSet()})
    }

    func edgeCount(): Int64 {
        return getGraph().edgeSet().size;
    }

    func vertices(): Iterable<V> {
        return LiveIterableWrapper<V>({=> getGraph().vertexSet()})
    }

    func vertexCount(): Int64 {
        return getGraph().vertexSet().size;
    }

    func edgesOf(vertex: V): Iterable<E> {
        return LiveIterableWrapper<E>({=> getGraph().edgesOf(vertex)})
    }

    func degreeOf(vertex: V): Int64 {
        return getGraph().degreeOf(vertex);
    }

    func incomingEdgesOf(vertex: V): Iterable<E> {
        return LiveIterableWrapper<E>({=> getGraph().incomingEdgesOf(vertex)})
    }

    func inDegreeOf(vertex: V): Int64 {
        return getGraph().inDegreeOf(vertex);
    }

    func outgoingEdgesOf(vertex: V): Iterable<E> {
        return LiveIterableWrapper<E>({=> getGraph().outgoingEdgesOf(vertex)})
    }

    func outDegreeOf(vertex: V): Int64 {
        return getGraph().outDegreeOf(vertex);
    }

    func allEdges(sourceVertex: V, targetVertex: V): Iterable<E> {
        return LiveIterableWrapper<E>({=> getGraph().getAllEdges(sourceVertex, targetVertex).getOrThrow()})
    }
}
