package cjgrapht.graph

import std.collection.*
import cjgrapht.util.*

public open class DirectedSpecifics<V, E> <: Specifics<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString {
    protected var graph: Graph<V, E>
    protected var vertexMap: Map<V, DirectedEdgeContainer<V, E>>
    protected var edgeSetFactory: EdgeSetFactory<V, E>

    public DirectedSpecifics(graph: Graph<V, E>, vertexMap: Map<V, DirectedEdgeContainer<V, E>>,
        edgeSetFactory: EdgeSetFactory<V, E>) {
        this.graph = graph
        this.vertexMap = vertexMap
        this.edgeSetFactory = edgeSetFactory
    }

    public func addVertex(v: V): Bool {
        let ec = vertexMap.get(v);
        if (ec.isNone()) {
            vertexMap.put(v, DirectedEdgeContainer<V, E>(edgeSetFactory, v));
            return true;
        }
        return false;
    }

    public func getVertexSet(): Set<V> {
        return KeyMapSet<V, DirectedEdgeContainer<V, E>>(vertexMap);
        return UnmodifiableSet<V>.from(vertexMap.keys());
    }

    public open func getAllEdges(sourceVertex: V, targetVertex: V): ?Set<E> {
        var edges: ?Set<E> = None

        if (graph.containsVertex(sourceVertex) && graph.containsVertex(targetVertex)) {
            edges = HashSet<E>()
            let ec = getEdgeContainer(sourceVertex);
            for (e in ec.outgoing) {
                if (graph.getEdgeTarget(e) == targetVertex) {
                    edges.getOrThrow().put(e);
                }
            }
        }

        return edges
    }

    public open func getEdge(sourceVertex: V, targetVertex: V): ?E {
        if (graph.containsVertex(sourceVertex) && graph.containsVertex(targetVertex)) {
            let ec = getEdgeContainer(sourceVertex);

            for (e in ec.outgoing) {
                if (graph.getEdgeTarget(e) == targetVertex) {
                    return e;
                }
            }
        }

        return None
    }

    public open func addEdgeToTouchingVertices(sourceVertex: V, targetVertex: V, e: E): Bool {
        getEdgeContainer(sourceVertex).addOutgoingEdge(e);
        getEdgeContainer(targetVertex).addIncomingEdge(e);
        return true;
    }

    public open func addEdgeToTouchingVerticesIfAbsent(sourceVertex: V, targetVertex: V, e: E): Bool {
        // lookup for edge with same source and target
        let ec = getEdgeContainer(sourceVertex);
        for (outEdge in ec.outgoing) {
            if (graph.getEdgeTarget(outEdge) == targetVertex) {
                return false;
            }
        }

        // add
        ec.addOutgoingEdge(e);
        getEdgeContainer(targetVertex).addIncomingEdge(e);

        return true;
    }

    public open func createEdgeToTouchingVerticesIfAbsent(sourceVertex: V, targetVertex: V, edgeSupplier: () -> E): ?E {
        // lookup for edge with same source and target
        let ec = getEdgeContainer(sourceVertex);
        for (e in ec.outgoing) {
            if (graph.getEdgeTarget(e) == targetVertex) {
                return None;
            }
        }

        // create and add
        var e: E = edgeSupplier();
        ec.addOutgoingEdge(e);
        getEdgeContainer(targetVertex).addIncomingEdge(e);

        return e;
    }

    public func degreeOf(vertex: V): Int64 {
        return inDegreeOf(vertex) + outDegreeOf(vertex);
    }

    public func edgesOf(vertex: V): Set<E> {
        let inAndOut = HashSet<E>(getEdgeContainer(vertex).incoming);

        if (graph.getType().isAllowingSelfLoops()) {
            for (e in getEdgeContainer(vertex).outgoing) {
                let target = graph.getEdgeTarget(e);
                if (vertex != target) {
                    inAndOut.put(e);
                }
            }
        } else {
            inAndOut.putAll(getEdgeContainer(vertex).outgoing);
        }

        return UnmodifiableSet<E>.from(inAndOut);
    }

    public func inDegreeOf(vertex: V): Int64 {
        return getEdgeContainer(vertex).incoming.size;
    }

    public func incomingEdgesOf(vertex: V): Set<E> {
        return getEdgeContainer(vertex).getUnmodifiableIncomingEdges();
    }

    public func outDegreeOf(vertex: V): Int64 {
        return getEdgeContainer(vertex).outgoing.size;
    }

    public func outgoingEdgesOf(vertex: V): Set<E> {
        return getEdgeContainer(vertex).getUnmodifiableOutgoingEdges();
    }

    public open func removeEdgeFromTouchingVertices(sourceVertex: V, targetVertex: V, e: E): Unit {
        getEdgeContainer(sourceVertex).removeOutgoingEdge(e);
        getEdgeContainer(targetVertex).removeIncomingEdge(e);
    }

    protected func getEdgeContainer(vertex: V): DirectedEdgeContainer<V, E> {
        var ec = vertexMap.get(vertex);

        if (ec.isNone()) {
            ec = DirectedEdgeContainer<V, E>(edgeSetFactory, vertex)
            vertexMap.put(vertex, ec.getOrThrow());
        }

        return ec.getOrThrow();
    }
}
