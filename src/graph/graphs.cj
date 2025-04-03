package cjgrapht.graph

import cjgrapht.util.*
import std.collection.*

public class Graphs<V, E> where E <: Equatable<E> & ToString, V <: Equatable<V> & ToString & Hashable {
    public static func addEdge(g: Graph<V, E>, sourceVertex: V, targetVertex: V, weight: Float64): ?E {
        let edgeSupplier = g.getEdgeSupplier()
        if (edgeSupplier.isNone()) {
            throw UnsupportedException("Graph contains no edge supplier")
        }
        let e = edgeSupplier.getOrThrow()()

        if (g.addEdge(sourceVertex, targetVertex, e)) {
            g.setEdgeWeight(e, weight)
            return e
        } else {
            return None
        }
    }

    public static func addEdgeWithVertices(g: Graph<V, E>, sourceVertex: V, targetVertex: V): ?E {
        g.addVertex(sourceVertex)
        g.addVertex(targetVertex)

        return g.addEdge(sourceVertex, targetVertex)
    }

    public static func addEdgeWithVertices(targetGraph: Graph<V, E>, sourceGraph: Graph<V, E>, edge: E): Bool {
        let sourceVertex: V = sourceGraph.getEdgeSource(edge)
        let targetVertex: V = sourceGraph.getEdgeTarget(edge)

        targetGraph.addVertex(sourceVertex)
        targetGraph.addVertex(targetVertex)

        return targetGraph.addEdge(sourceVertex, targetVertex, edge)
    }

    public static func addEdgeWithVertices(g: Graph<V, E>, sourceVertex: V, targetVertex: V, weight: Float64): ?E {
        g.addVertex(sourceVertex)
        g.addVertex(targetVertex)

        return addEdge(g, sourceVertex, targetVertex, weight)
    }

    public static func addGraph(destination: Graph<V, E>, source: Graph<V, E>): Bool {
        var modified = addAllVertices(destination, source.vertexSet())
        modified = addAllEdges(destination, source, source.edgeSet()) || modified

        return modified
    }

    public static func addGraphReversed(destination: Graph<V, E>, source: Graph<V, E>) {
        if (!source.getType().isDirected() || !destination.getType().isDirected()) {
            throw IllegalArgumentException("graph must be directed")
        }

        addAllVertices(destination, source.vertexSet())

        for (edge in source.edgeSet()) {
            destination.addEdge(source.getEdgeTarget(edge), source.getEdgeSource(edge))
        }
    }

    public static func addAllEdges(destination: Graph<V, E>, source: Graph<V, E>, edges: Collection<E>): Bool {
        var modified = false

        for (e in edges) {
            var s: V = source.getEdgeSource(e)
            var t: V = source.getEdgeTarget(e)

            destination.addVertex(s)
            destination.addVertex(t)
            modified = destination.addEdge(s, t, e) || modified
        }

        return modified
    }

    public static func addAllVertices(destination: Graph<V, E>, vertices: Collection<V>): Bool {
        var modified = false

        for (v in vertices) {
            modified = destination.addVertex(v) || modified
        }

        return modified
    }

    public static func neighborListOf(g: Graph<V, E>, vertex: V): ArrayList<V> {
        var neighbors = ArrayList<V>()

        for (e in g.iterables().edgesOf(vertex)) {
            neighbors.append(getOppositeVertex(g, e, vertex))
        }

        return neighbors
    }

    public static func neighborSetOf(g: Graph<V, E>, vertex: V): Collection<V> {
        let neighbors = HashSet<V>()

        for (e in g.iterables().edgesOf(vertex)) {
            neighbors.put(getOppositeVertex(g, e, vertex))
        }

        return neighbors
    }

    public static func predecessorListOf(g: Graph<V, E>, vertex: V): ArrayList<V> {
        let predecessors = ArrayList<V>()

        for (e in g.iterables().incomingEdgesOf(vertex)) {
            predecessors.append(getOppositeVertex(g, e, vertex))
        }

        return predecessors
    }

    public static func successorListOf(g: Graph<V, E>, vertex: V): ArrayList<V> {
        let successors = ArrayList<V>()

        for (e in g.iterables().outgoingEdgesOf(vertex)) {
            successors.append(getOppositeVertex(g, e, vertex))
        }

        return successors
    }

    public static func testIncidence(g: Graph<V, E>, e: E, v: V): Bool {
        return (g.getEdgeSource(e) == v) || (g.getEdgeTarget(e) == v)
    }

    public static func getOppositeVertex(g: Graph<V, E>, e: E, v: V): V {
        let source: V = g.getEdgeSource(e)
        let target: V = g.getEdgeTarget(e)

        if (v == source) {
            return target
        } else if (v == target) {
            return source
        } else {
            throw IllegalArgumentException("no such vertex: ${v as String}")
        }
    }

    public static func removeVertexAndPreserveConnectivity(graph: Graph<V, E>, vertex: V): Bool {
        if (!graph.containsVertex(vertex)) {
            return false
        }

        if (vertexHasPredecessors(graph, vertex)) {
            let predecessors = Graphs.predecessorListOf(graph, vertex)
            let successors = Graphs.successorListOf(graph, vertex)

            for (predecessor in predecessors) {
                addOutgoingEdges(graph, predecessor, successors)
            }
        }

        graph.removeVertex(vertex)
        return true
    }

    public static func removeVertexAndPreserveConnectivity(graph: Graph<V, E>, vertices: Iterable<V>): Bool {
        var atLeastOneVertexHasBeenRemoved = false

        for (vertex in vertices) {
            if (removeVertexAndPreserveConnectivity(graph, vertex)) {
                atLeastOneVertexHasBeenRemoved = true
            }
        }

        return atLeastOneVertexHasBeenRemoved
    }

    public static func addOutgoingEdges(graph: Graph<V, E>, source: V, targets: Iterable<V>) {
        if (!graph.containsVertex(source)) {
            graph.addVertex(source)
        }

        for (target in targets) {
            if (!graph.containsVertex(target)) {
                graph.addVertex(target)
            }
            graph.addEdge(source, target)
        }
    }

    public static func addIncomingEdges(graph: Graph<V, E>, target: V, sources: Iterable<V>) {
        if (!graph.containsVertex(target)) {
            graph.addVertex(target)
        }

        for (source in sources) {
            if (!graph.containsVertex(source)) {
                graph.addVertex(source)
            }
            graph.addEdge(source, target)
        }
    }

    public static func vertexHasSuccessors(graph: Graph<V, E>, vertex: V): Bool {
        return !graph.outgoingEdgesOf(vertex).isEmpty()
    }

    public static func vertexHasPredecessors(graph: Graph<V, E>, vertex: V): Bool {
        return !graph.incomingEdgesOf(vertex).isEmpty()
    }

    public static func getVertexToIntegerMapping(graph:Graph<V, E>):VertexToIntegerMapping<V>
    {
        return  VertexToIntegerMapping<V>(graph.vertexSet())
    }
    
    // TODO 函数：AsUndirectedGraph以及predicate接口相关的方法
}
