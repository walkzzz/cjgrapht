package cjgrapht.graph

import std.collection.*
import cjgrapht.util.*

public open class UndirectedSpecifics<V, E> <: Specifics<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString {
    protected var graph: Graph<V, E>
    protected var vertexMap: Map<V, UndirectedEdgeContainer<V, E>>
    protected var edgeSetFactory: EdgeSetFactory<V, E>

    public UndirectedSpecifics(graph: Graph<V, E>, vertexMap: Map<V, UndirectedEdgeContainer<V, E>>,
        edgeSetFactory: EdgeSetFactory<V, E>) {
        this.graph = graph
        this.vertexMap = vertexMap
        this.edgeSetFactory = edgeSetFactory
    }

    public func addVertex(v: V): Bool {
        let ec = vertexMap.get(v);
        if (ec.isNone()) {
            vertexMap.put(v, UndirectedEdgeContainer<V, E>(edgeSetFactory, v));
            return true;
        }
        return false;
    }

    public func getVertexSet(): Set<V> {
        return KeyMapSet<V, UndirectedEdgeContainer<V, E>>(vertexMap);
        return UnmodifiableSet<V>.from(vertexMap.keys());
    }

    public open func getAllEdges(sourceVertex: V, targetVertex: V): ?Set<E> {
        var edges: ?Set<E> = None

        if (graph.containsVertex(sourceVertex) && graph.containsVertex(targetVertex)) {
            edges = HashSet<E>()
            let ec = getEdgeContainer(sourceVertex);
            for (e in ec.vertexEdges) {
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

            for (e in ec.vertexEdges) {
                var equal: Bool = isEqualsStraightOrInverted(sourceVertex, targetVertex, e)
                if (equal) {
                    return e;
                }
            }
        }

        return None
    }

    private func isEqualsStraightOrInverted(sourceVertex: V, targetVertex: V, e: E): Bool {
        var equalStraight: Bool = sourceVertex == graph.getEdgeSource(e) && targetVertex == graph.getEdgeTarget(e);

        var equalInverted: Bool = sourceVertex == graph.getEdgeTarget(e) && targetVertex == graph.getEdgeSource(e);
        return equalStraight || equalInverted;
    }

    public open func addEdgeToTouchingVertices(sourceVertex: V, targetVertex: V, e: E): Bool {
        getEdgeContainer(sourceVertex).addEdge(e);
        if (!(sourceVertex == targetVertex)) {
            getEdgeContainer(targetVertex).addEdge(e);
        }
        return true;
    }

    public open func addEdgeToTouchingVerticesIfAbsent(sourceVertex: V, targetVertex: V, e: E): Bool {
        // lookup for edge with same source and target
        let ec = getEdgeContainer(sourceVertex);
        for (outEdge in ec.vertexEdges) {
            if (isEqualsStraightOrInverted(sourceVertex, targetVertex, e)) {
                return false;
            }
        }

        // add
        ec.addEdge(e);
        getEdgeContainer(targetVertex).addEdge(e);

        return true;
    }

    public open func createEdgeToTouchingVerticesIfAbsent(sourceVertex: V, targetVertex: V, edgeSupplier: () -> E): ?E {
        // lookup for edge with same source and target
        let ec = getEdgeContainer(sourceVertex);
        for (e in ec.vertexEdges) {
            if (isEqualsStraightOrInverted(sourceVertex, targetVertex, e)) {
                return None;
            }
        }

        // create and add
        var e: E = edgeSupplier();
        ec.addEdge(e);
        getEdgeContainer(targetVertex).addEdge(e);

        return e;
    }

    public func degreeOf(vertex: V): Int64 {
        if (graph.getType().isAllowingSelfLoops()) {
            /*
             * Then we must count, and add loops twice
             */
            var degree: Int64 = 0;
            var edges = getEdgeContainer(vertex).vertexEdges;

            for (e in edges) {
                if (graph.getEdgeSource(e) == graph.getEdgeTarget(e)) {
                    degree += 2
                } else {
                    degree += 1
                }
            }

            return degree;
        } else {
            return getEdgeContainer(vertex).edgeCount();
        }
    }

    public func edgesOf(vertex: V): Set<E> {
        return getEdgeContainer(vertex).getUnmodifiableVertexEdges();
    }

    public func inDegreeOf(vertex: V): Int64 {
        return degreeOf(vertex);
    }

    public func incomingEdgesOf(vertex: V): Set<E> {
        return getEdgeContainer(vertex).getUnmodifiableVertexEdges();
    }

    public func outDegreeOf(vertex: V): Int64 {
        return degreeOf(vertex);
    }

    public func outgoingEdgesOf(vertex: V): Set<E> {
        return getEdgeContainer(vertex).getUnmodifiableVertexEdges();
    }

    public open func removeEdgeFromTouchingVertices(sourceVertex: V, targetVertex: V, e: E): Unit {
        getEdgeContainer(sourceVertex).removeEdge(e);
        if (!(sourceVertex == targetVertex)) {
            getEdgeContainer(targetVertex).removeEdge(e);
        }
    }

    protected func getEdgeContainer(vertex: V): UndirectedEdgeContainer<V, E> {
        var ec = vertexMap.get(vertex);

        if (ec.isNone()) {
            ec = UndirectedEdgeContainer<V, E>(edgeSetFactory, vertex)
            vertexMap.put(vertex, ec.getOrThrow());
        }

        return ec.getOrThrow();
    }
}
