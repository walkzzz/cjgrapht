package cjgrapht.graph

import std.collection.*
import cjgrapht.util.*

public class FastLookupUndirectedSpecifics<V, E> <: UndirectedSpecifics<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    protected let touchingVerticesToEdgeMap: Map<IsomorphicUnorderedPair<V>, Set<E>>

    public FastLookupUndirectedSpecifics(graph: Graph<V, E>, vertexMap: Map<V, UndirectedEdgeContainer<V, E>>,
        touchingVerticesToEdgeMap: Map<IsomorphicUnorderedPair<V>, Set<E>>, edgeSetFactory: EdgeSetFactory<V, E>) {
        super(graph, vertexMap, edgeSetFactory)
        this.touchingVerticesToEdgeMap = touchingVerticesToEdgeMap
    }

    public override func getAllEdges(sourceVertex: V, targetVertex: V): ?Set<E> {
        if (graph.containsVertex(sourceVertex) && super.graph.containsVertex(targetVertex)) {
            let edges = touchingVerticesToEdgeMap.get(IsomorphicUnorderedPair(sourceVertex, targetVertex))
            if (edges.isNone()) {
                return HashSet<E>()
            }

            let edgeSet = edgeSetFactory.createEdgeSet(sourceVertex)
            edgeSet.putAll(edges.getOrThrow())
            return edgeSet
        }

        return None
    }

    public override func getEdge(sourceVertex: V, targetVertex: V): ?E {
        let edges = touchingVerticesToEdgeMap.get(IsomorphicUnorderedPair(sourceVertex, targetVertex))
        if (edges.isNone() || edges.getOrThrow().isEmpty()) {
            return None
        }

        return edges.getOrThrow().iterator().next()
    }

    public override func addEdgeToTouchingVertices(sourceVertex: V, targetVertex: V, e: E) {
        if (!super.addEdgeToTouchingVertices(sourceVertex, targetVertex, e)) {
            return false
        }

        addToIndex(sourceVertex, targetVertex, e)
        return true
    }

    public override func addEdgeToTouchingVerticesIfAbsent(sourceVertex: V, targetVertex: V, e: E): Bool {
        let edge = getEdge(sourceVertex, targetVertex)
        if (edge.isSome()) {
            return false
        }

        return addEdgeToTouchingVertices(sourceVertex, targetVertex, e)
    }

    public override func createEdgeToTouchingVerticesIfAbsent(sourceVertex: V, targetVertex: V, edgeSupplier: () -> E): ?E {
        let edge = getEdge(sourceVertex, targetVertex)
        if (edge.isSome()) {
            return edge
        }

        let e = edgeSupplier()
        addEdgeToTouchingVertices(sourceVertex, targetVertex, e)
        return e
    }

    public override func removeEdgeFromTouchingVertices(sourceVertex: V, targetVertex: V, e: E): Unit {
        super.removeEdgeFromTouchingVertices(sourceVertex, targetVertex, e)
        removeFromIndex(sourceVertex, targetVertex, e);
    }

    protected func addToIndex(sourceVertex: V, targetVertex: V, e: E) {
        let vertexPair = IsomorphicUnorderedPair(sourceVertex, targetVertex)
        let edgeSet = touchingVerticesToEdgeMap.get(vertexPair)
        if (edgeSet.isSome()) {
            edgeSet.getOrThrow().put(e)
        } else {
            let newEdgeSet = edgeSetFactory.createEdgeSet(sourceVertex)
            newEdgeSet.put(e)
            touchingVerticesToEdgeMap.put(vertexPair, newEdgeSet)
        }
    }

    protected func removeFromIndex(sourceVertex: V, targetVertex: V, e: E) {
        let vertexPair = IsomorphicUnorderedPair(sourceVertex, targetVertex)
        let edgeSet = touchingVerticesToEdgeMap.get(vertexPair)
        if (edgeSet.isSome()) {
            edgeSet.getOrThrow().remove(e)
            if (edgeSet.getOrThrow().isEmpty()) {
                touchingVerticesToEdgeMap.remove(vertexPair)
            }
        }
    }
}
