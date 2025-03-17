package cjgrapht.graph

import cjgrapht.util.*
import std.collection.*

public class DirectedEdgeContainer<V, E> where E <: Equatable<E> {
    var incoming: Set<E>
    var outgoing: Set<E>

    private var unmodifiableIncoming: ?Set<E> = None;
    private var unmodifiableOutgoing: ?Set<E> = None;

    DirectedEdgeContainer(edgeSetFactory: EdgeSetFactory<V, E>, vertex: V) {
        incoming = edgeSetFactory.createEdgeSet(vertex)
        outgoing = edgeSetFactory.createEdgeSet(vertex)
    }

    public func getUnmodifiableIncomingEdges(): Set<E> {
        if (unmodifiableIncoming.isNone()) {
            unmodifiableIncoming = UnmodifiableSet<E>.from(incoming)
        }

        return unmodifiableIncoming.getOrThrow();
    }

    public func getUnmodifiableOutgoingEdges(): Set<E> {
        if (unmodifiableOutgoing.isNone()) {
            unmodifiableOutgoing = UnmodifiableSet<E>.from(outgoing)
        }

        return unmodifiableOutgoing.getOrThrow();
    }

    public func addIncomingEdge(e: E) {
        incoming.put(e)
    }

    public func addOutgoingEdge(e: E) {
        outgoing.put(e)
    }

    public func removeIncomingEdge(e: E) {
        incoming.remove(e)
    }

    public func removeOutgoingEdge(e: E) {
        outgoing.remove(e)
    }
}
