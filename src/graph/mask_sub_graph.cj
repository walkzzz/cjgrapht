package cjgrapht.graph

import cjgrapht.*
import std.collection.*
import std.random.*

public class MaskSubGraph<V, E> <: AbstractGraph<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private static const UNMODIFIABLE = "this graph is unmodifiable"

    protected let baseType: GraphType
    protected let edges: Set<E>
    protected let vertices: Set<V>
    protected let base: Graph<V, E>
    protected let vertexMask: (V) -> Bool
    protected let edgeMask: (E) -> Bool
    public MaskSubGraph(
       base: Graph<V, E>,
       vertexMask : (V) -> Bool,
       edgeMask :(E) -> Bool
    ) {
        super()
        this.base=base
        this.vertexMask=vertexMask
        this.edgeMask=edgeMask
        this.baseType = base.getType()
        this.edges=MaskEdgeSet(base, base.edgeSet(),vertexMask ,edgeMask)
        this.vertices=MaskVertexSet(base.vertexSet(),vertexMask)
    }

    public func addEdge(sourceVertex: V, targetVertex: V): ?E {
        throw UnsupportedException(UNMODIFIABLE)
    }

    public func addEdge(sourceVertex: V, targetVertex: V, edge: E): Bool {
        throw UnsupportedException(UNMODIFIABLE)
    }

    public func addVertex(): ?V {
        throw UnsupportedException(UNMODIFIABLE)
    }

    public func addVertex(v: V): Bool {
        throw UnsupportedException(UNMODIFIABLE)
    }

    public func containsEdge(e: E): Bool {
        return edgeSet().contains(e)
    }

    public func containsVertex(v: V): Bool {
        return vertexSet().contains(v)
    }

    public func edgeSet(): Set<E> {
        return edges
    }

    public func edgesOf(vertex: V): Set<E> {
        assertVertexExist(vertex)
        return MaskEdgeSet(base, base.edgesOf(vertex), vertexMask, edgeMask)
    }

    public func degreeOf(vertex: V): Int64 {
        if (baseType.isDirected()) {
            return inDegreeOf(vertex) + outDegreeOf(vertex)
        } else {
            var degree:Int64 = 0
            var it = edgesOf(vertex).iterator() 
            var next=it.next()
            while (next.isSome()) {
                var e = next.getOrThrow()
                degree++
                if (getEdgeSource(e) == getEdgeTarget(e)) {
                    degree++
                }
                next=it.next()
            }
            return degree
        }
    }

    public func incomingEdgesOf(vertex: V): Set<E> {
        assertVertexExist(vertex)

        return MaskEdgeSet(base, base.incomingEdgesOf(vertex), vertexMask, edgeMask)
    }

    public func inDegreeOf(vertex: V): Int64 {
        if (baseType.isUndirected()) {
            return degreeOf(vertex)
        } else {
            return incomingEdgesOf(vertex).size
        }
    }

    public func outgoingEdgesOf(vertex: V): Set<E> {
        assertVertexExist(vertex)

        return MaskEdgeSet(base, base.outgoingEdgesOf(vertex), vertexMask, edgeMask)
    }

    public func outDegreeOf(vertex: V): Int64 {
        if (baseType.isUndirected()) {
            return degreeOf(vertex)
        } else {
            return outgoingEdgesOf(vertex).size
        }
    }

    public func getAllEdges(sourceVertex: V, targetVertex: V): ?Set<E> {
        if (containsVertex(sourceVertex) && containsVertex(targetVertex)) {
            return MaskEdgeSet(base, base.getAllEdges(sourceVertex, targetVertex).getOrThrow(), vertexMask, edgeMask)
        } else {
            return None
        }
    }

    public func getEdge(sourceVertex: V, targetVertex: V): ?E {
        var edges: Set<E> = getAllEdges(sourceVertex, targetVertex).getOrThrow()
        var random = Random()

        if (edges.isEmpty()) {
            return None
        } else {
            return edges |> at(random.nextInt64(edges.size))
        }
    }

    public func getVertexSupplier(): ?() -> V {
        return base.getVertexSupplier().getOrThrow()
    }

    public func getEdgeSupplier(): ?() -> E {
        return base.getEdgeSupplier()
    }

    public func getEdgeSource(edge: E): V {
        if (!edgeSet().contains(edge)) {
            throw UnsupportedException()
        } else {
            return base.getEdgeSource(edge)
        }
    }

    public func getEdgeTarget(edge: E): V {
        if (!edgeSet().contains(edge)) {
            throw UnsupportedException()
        } else {
            return base.getEdgeTarget(edge)
        }
    }

    public func getType(): GraphType {
        return baseType.asUnmodifiable()
    }

    public func getEdgeWeight(edge: E): Float64 {
        if (!edgeSet().contains(edge)) {
            throw UnsupportedException()
        } else {
            return base.getEdgeWeight(edge)
        }
    }

    public func setEdgeWeight(edge: E, weight: Float64) {
        if (!edgeSet().contains(edge)) {
            throw UnsupportedException()
        } else {
            return base.setEdgeWeight(edge, weight)
        }
    }

    public func removeAllEdges(edges: E): Bool {
        throw UnsupportedException(UNMODIFIABLE)
    }

    public func removeAllEdges(sourceVertex: V, targetVertex: V): ?Set<E> {
        throw UnsupportedException(UNMODIFIABLE)
    }

    public func removeAllVertices(vertices: V): Bool {
        throw UnsupportedException(UNMODIFIABLE)
    }

    public func removeEdge(e: E): Bool {
        throw UnsupportedException(UNMODIFIABLE)
    }

    public func removeEdge(sourceVertex: V, targetVertex: V): ?E {
        throw UnsupportedException(UNMODIFIABLE)
    }

    public func removeVertex(v: V): Bool {
        throw UnsupportedException(UNMODIFIABLE)
    }

    public func vertexSet(): Set<V> {
        return vertices
    }
}
