package cjgrapht.graph

import std.collection.*

public class GraphWalk<V, E> <: GraphPath<V, E> & Equatable<GraphWalk<V, E>> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    protected var graph: Graph<V, E>

    protected var vertexList: ?ArrayList<V>

    protected var edgeList: ?ArrayList<E>

    protected var startVertex: ?V

    protected var endVertex: ?V

    protected var weight: Float64

    public init(graph: Graph<V, E>, startVertex: ?V, endVertex: ?V, edgeList: ?ArrayList<E>, weight: Float64) {
        this(graph, startVertex, endVertex, None, edgeList, weight)
    }

    public init(graph: Graph<V, E>, vertexList: ArrayList<V>, weight: Float64) {
        this(graph, match (vertexList.isEmpty()) {
            case true => None
            case false => vertexList[0]
        }, match (vertexList.isEmpty()) {
            case true => None
            case false => vertexList[vertexList.size - 1]
        }, vertexList, None, weight)
    }

    public init(graph: Graph<V, E>, startVertex: ?V, endVertex: ?V, vertexList: ?ArrayList<V>, edgeList: ?ArrayList<E>,
        weight: Float64) {
        // Some necessary but not sufficient conditions for valid paths
        if (vertexList.isNone() && edgeList.isNone()) {
            throw IllegalArgumentException("Vertex list and edge list cannot both be null!")
        }

        if (!startVertex.isNone() && !endVertex.isNone() && vertexList.isSome() && edgeList.isSome() &&
            vertexList.getOrThrow().size == 0 && edgeList.getOrThrow().size == 0) {
            throw IllegalArgumentException("VertexList and edgeList cannot both be empty")
        }

        if (startVertex.isSome() && vertexList.isSome() && edgeList.isSome() && (edgeList.getOrThrow().size + 1) != (vertexList
            .getOrThrow()
            .size)) {
            throw IllegalArgumentException(
                "VertexList and edgeList do not correspond to the same path (cardinality of vertexList +1 must equal the cardinality of the edgeList)"
            )
        }

        if ((startVertex.isSome() && endVertex.isNone()) || (startVertex.isNone() && endVertex.isSome())) {
            throw IllegalArgumentException(
                "Either the start and end vertices must both be null, or they must both be not null (one of them is null)"
            )
        }

        this.graph = graph
        this.startVertex = startVertex
        this.endVertex = endVertex
        this.vertexList = vertexList
        this.edgeList = edgeList
        this.weight = weight
    }

    public func getGraph(): Graph<V, E> {
        return graph
    }

    public func getStartVertex(): ?V {
        return startVertex
    }

    public func getEndVertex(): ?V {
        return endVertex
    }

    public func getEdgeList(): ArrayList<E> {
        if (let Some(value) <- edgeList) {
            return value
        }

        let vertexList = this.getVertexList()
        if (vertexList.size < 2) {
            return ArrayList<E>()
        }

        let g = this.getGraph()
        let edgeList = ArrayList<E>()
        let vertexIterator: Iterator<V> = vertexList.iterator()
        var u = vertexIterator.next().getOrThrow()

        while (let Some(v) <- vertexIterator.next()) {
            edgeList.append(g.getEdge(u, v).getOrThrow())
            u = v
        }
        return edgeList
    }

    public func getVertexList(): ArrayList<V> {
        if (let Some(value) <- vertexList) {
            return value
        }

        let edgeList = this.getEdgeList()

        if (edgeList.isEmpty()) {
            let startVertex = getStartVertex()
            if (startVertex.isSome() && startVertex == getEndVertex()) {
                return ArrayList<V>(startVertex.getOrThrow())
            } else {
                return ArrayList<V>()
            }
        }

        let g = this.getGraph()
        let list = ArrayList<V>()
        var v = this.getStartVertex().getOrThrow()
        list.append(v)

        for (e in edgeList) {
            v = Graphs<V, E>.getOppositeVertex(g, e, v)
            list.append(v)
        }
        return list
    }

    public func setWeight(weight: Float64): Unit {
        this.weight = weight
    }

    public func getWeight(): Float64 {
        return weight
    }

    public func getLength(): Int64 {
        if (edgeList.isSome()) {
            return edgeList.getOrThrow().size
        } else if (vertexList.isSome() && !vertexList.getOrThrow().isEmpty()) {
            return vertexList.getOrThrow().size - 1
        } else {
            return 0
        }
    }

    public func toString(): String {
        if (vertexList.isSome()) {
            return vertexList.toString()
        } else {
            return edgeList.toString()
        }
    }

    public operator func ==(other: GraphWalk<V, E>): Bool {
        if (refEq(this, other)) {
            return true
        }

        if (this.isEmpty() && other.isEmpty()) {
            return true
        }

        if (this.isEmpty()) {
            return false
        }

        if (this.startVertex != other.getStartVertex() || this.endVertex != other.getEndVertex()) {
            return false
        }

        // If this path is expressed as a vertex list, we may get away by comparing the other path's
        // vertex list
        // This only works if its vertexList identifies a unique path in the graph
        if (this.edgeList.isNone() && !other.getGraph().getType().isAllowingMultipleEdges()) {
            return this.vertexList == other.getVertexList()
        } else { // Unlucky, we need to compare the edge lists,
            return this.getEdgeList() == other.getEdgeList()
        }
    }

    public operator func !=(gw: GraphWalk<V, E>): Bool {
        return !(this == gw)
    }

    public func equals(other: GraphWalk<V, E>): Bool {
        return this == other
    }

    public func reverse(): GraphWalk<V, E> {
        return this.reverse(None)
    }

    public func reverse(walkWeightCalculator: ?(GraphWalk<V, E>) -> Float64): GraphWalk<V, E> {
        var VertexList: ?ArrayList<V> = None
        var EdgeList: ?ArrayList<E> = None
        var revWeight: Float64 = 0.0

        if (vertexList.isSome()) {
            VertexList = ArrayList<V>(this.vertexList.getOrThrow())
            let revVertexList = VertexList.getOrThrow()
            revVertexList.reverse()
            if (graph.getType().isUndirected()) {
                revWeight = this.weight
            }

            // Check validity of the path. If the path is invalid, then calculating its weight may
            // result in an undefined exception.
            // If an edgeList is provided, then this check can be postponed to the construction of
            // the reversed edge list
            if (!graph.getType().isUndirected() && edgeList.isNone()) {
                for (i in 0..(revVertexList.size - 1)) {
                    let u = revVertexList[i]
                    let v = revVertexList[i + 1]
                    let edge = graph.getEdge(u, v)

                    if (edge.isNone()) {
                        throw InvalidGraphWalkException(
                            "this walk cannot be reversed. The graph does not contain a reverse arc for arc ${graph.getEdge(v, u)}"
                        )
                    } else {
                        revWeight += graph.getEdgeWeight(edge.getOrThrow())
                    }
                }
            }
        }

        if (let Some(edgeList) <- edgeList) {
            EdgeList = ArrayList<E>(edgeList.size)
            let revEdgeList = EdgeList.getOrThrow()

            if (graph.getType().isUndirected()) {
                revEdgeList.appendAll(edgeList)
                revEdgeList.reverse()
                revWeight = this.weight
            } else {
                for (index in (edgeList.size - 1)..=0 : -1) {
                    let e = edgeList[index]
                    let u = graph.getEdgeSource(e)
                    let v = graph.getEdgeTarget(e)
                    let revEdge: ?E = graph.getEdge(v, u)

                    if (revEdge.isNone()) {
                        throw InvalidGraphWalkException(
                            "this walk cannot be reversed. The graph does not contain a reverse arc for arc ${e}")
                    }
                    revEdgeList.append(revEdge.getOrThrow())
                    revWeight += graph.getEdgeWeight(revEdge.getOrThrow())
                }
            }
        }
        // Update weight of reversed walk
        let gw: GraphWalk<V, E> = GraphWalk<V, E>(graph, endVertex, startVertex, VertexList, EdgeList, 0.0)
        if (walkWeightCalculator.isNone()) {
            gw.weight = revWeight
        } else {
            gw.weight = walkWeightCalculator.getOrThrow()(gw)
        }
        return gw
    }

    public func concat(extension: GraphWalk<V, E>, walkWeightCalculator: (GraphWalk<V, E>) -> Float64): GraphWalk<V, E> {
        if (this.isEmpty()) {
            throw IllegalArgumentException("An empty path cannot be extended")
        }

        if (!(this.endVertex == extension.getStartVertex())) {
            throw IllegalArgumentException(
                "This path can only be extended by another path if the end vertex of the orginal path and the start vertex of the extension are equal."
            )
        }

        var concatVertexList: ?ArrayList<V> = None
        var concatEdgeList: ?ArrayList<E> = None

        if (vertexList.isSome()) {
            concatVertexList = ArrayList<V>(this.vertexList.getOrThrow())
            var vertexListExtension: ArrayList<V> = extension.getVertexList()
            for (i in 1..vertexListExtension.size) {
                concatVertexList.getOrThrow().append(vertexListExtension[i])
            }
        }

        if (edgeList.isSome()) {
            concatEdgeList = ArrayList<E>(this.edgeList.getOrThrow())
            concatEdgeList.getOrThrow().appendAll(extension.getEdgeList())
        }

        let gw: GraphWalk<V, E> = GraphWalk<V, E>(this.graph, startVertex, extension.getEndVertex(), concatVertexList,
            concatEdgeList, 0.0)
        gw.setWeight(walkWeightCalculator(gw))
        return gw
    }

    public func isEmpty(): Bool {
        return startVertex.isNone()
    }

    public func verify(): Unit {
        if (isEmpty()) {
            // Empty path
            return
        }

        if (let Some(vertexList) <- vertexList) {
            if (!vertexList.isEmpty()) {
                if (!(startVertex == vertexList.get(0))) {
                    throw InvalidGraphWalkException("The start vertex must be the first vertex in the vertex list")
                }

                if (!(endVertex == vertexList.get(vertexList.size - 1))) {
                    throw InvalidGraphWalkException("The end vertex must be the last vertex in the vertex list")
                }

                // All vertices and edges in the path must be contained in the graph
                if (!graph.vertexSet().containsAll(vertexList)) {
                    throw InvalidGraphWalkException("Not all vertices in the path are contained in the graph")
                }

                if (edgeList.isNone()) {
                    // Verify sequence
                    let it = vertexList.iterator()
                    var u = it.next().getOrThrow()

                    while (let Some(v) <- it.next()) {
                        if (graph.getEdge(u, v).isNone()) {
                            throw InvalidGraphWalkException(
                                "The vertexList does not constitute to a feasible path. Edge (${u},${v}) does not exist in the graph."
                            )
                        }
                        u = v
                    }
                }
            }
        }

        if (let Some(edgeList) <- edgeList) {
            if (!edgeList.isEmpty()) {
                if (!Graphs.testIncidence(graph, edgeList[0], startVertex.getOrThrow())) {
                    throw InvalidGraphWalkException("The first edge in the edge list must leave the start vertex")
                }

                if (!graph.edgeSet().containsAll(edgeList)) {
                    throw InvalidGraphWalkException("Not all edges in the path are contained in the graph")
                }

                if (vertexList.isNone()) {
                    var u = startVertex
                    for (edge in edgeList) {
                        if (!Graphs.testIncidence(graph, edge, u.getOrThrow())) {
                            throw InvalidGraphWalkException(
                                "The edgeList does not constitute to a feasible path. Conflicting edge: ${edge}")
                        }

                        u = Graphs.getOppositeVertex(graph, edge, u.getOrThrow())
                    }

                    if (!(u == endVertex)) {
                        throw InvalidGraphWalkException(
                            "The path defined by the edgeList does not end in the endVertex.")
                    }
                }
            }
        }

        if (let Some(vertexList) <- vertexList) {
            if (let Some(edgeList) <- edgeList) {
                // Verify that the path is an actual path in the graph
                if (edgeList.size + 1 != vertexList.size) {
                    throw InvalidGraphWalkException(
                        "VertexList and edgeList do not correspond to the same path (cardinality of vertexList +1 must equal the cardinality of the edgeList)"
                    )
                }

                for (i in 0..(vertexList.size - 1)) {
                    let u = vertexList[i]
                    let v = vertexList[i + 1]
                    let edge = getEdgeList()[i]

                    if (graph.getType().isDirected()) { // Directed graph
                        if (!(graph.getEdgeSource(edge) == (u)) || !(graph.getEdgeTarget(edge) == (v))) {
                            throw InvalidGraphWalkException("VertexList and edgeList do not form a feasible path")
                        }
                    } else {
                        // Undirected or mixed
                        if (!Graphs.testIncidence(graph, edge, u) || !(Graphs.getOppositeVertex(graph, edge, u) == v)) {
                            throw InvalidGraphWalkException("VertexList and edgeList do not form a feasible path")
                        }
                    }
                }
            }
        }
    }

    public static func emptyWalk(graph: Graph<V, E>): GraphWalk<V, E> {
        return GraphWalk<V, E>(graph, None, None, ArrayList<V>(), ArrayList<E>(), 0.0)
    }

    public static func singletonWalk(graph: Graph<V, E>, v: V): GraphWalk<V, E> {
        return singletonWalk(graph, v, 0.0)
    }

    public static func singletonWalk(graph: Graph<V, E>, v: V, weight: Float64): GraphWalk<V, E> {
        return GraphWalk<V, E>(graph, v, v, ArrayList<V>([v]), ArrayList<E>(), weight)
    }

    public func hashCode(): Int64 {
        if (isEmpty()) {
            // Empty path
            return 1;
        }
        
        var hasher = DefaultHasher()
        hasher.write(startVertex.hashCode())
        hasher.write(endVertex.hashCode())

        if (!edgeList.isNone()) {
            for (e in edgeList.getOrThrow()) {
                hasher.write(e.hashCode())
            }
        } else {
            for (v in vertexList.getOrThrow()) {
                hasher.write(v.hashCode())
            }
        }
        return hasher.finish()
    }
}
