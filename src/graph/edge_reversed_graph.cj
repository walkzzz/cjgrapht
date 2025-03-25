package cjgrapht.graph

import std.collection.*

public class EdgeReversedGraph<V, E> <: GraphDelegator<V, E> & Graph<V, E>
where E <: Equatable<E> & ToString & Hashable,
      V <: Equatable<V> & ToString & Hashable {

    public init(g: Graph<V, E>) {
        super(g)
    }

    public override func getEdge(sourceVertex: V, targetVertex: V) : ?E {
        return super.getEdge(targetVertex, sourceVertex)
    }

    public override func getAllEdges(sourceVertex: V, targetVertex: V) : ?Set<E> {
        return super.getAllEdges(targetVertex, sourceVertex)
    }

    public override func addEdge(sourceVertex: V, targetVertex: V) : ?E {
        return super.addEdge(targetVertex, sourceVertex)
    }

    public override func addEdge(sourceVertex: V, targetVertex: V, e: E) : Bool {
        return super.addEdge(targetVertex, sourceVertex, e)
    }

    public override func inDegreeOf(vertex: V) : Int64 {
        return super.outDegreeOf(vertex)
    }

    public override func outDegreeOf(vertex: V) : Int64 {
        return super.inDegreeOf(vertex)
    }

    public override func incomingEdgesOf(vertex: V) : Set<E> {
        return super.outgoingEdgesOf(vertex)
    }

    public override func outgoingEdgesOf(vertex: V) : Set<E> {
        return super.incomingEdgesOf(vertex)
    }

    public override func removeEdge(sourceVertex: V, targetVertex: V) : ?E {
        return super.removeEdge(targetVertex, sourceVertex)
    }

    public func swappedEdgeSource(e: E): V {
        return super.getEdgeTarget(e)
    }

    public func swappedEdgeTarget(e: E): V {
        return super.getEdgeSource(e)
    }

    public func toString() : String {
        return toStringFromSets(vertexSet(), edgeSet(), getType().isDirected())
    }
}