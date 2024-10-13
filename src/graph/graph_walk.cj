package cjgrapht.graph

import std.collection.*

public class GraphWalk<V, E> <: GraphPath<V, E> where E <: Equatable<E> & ToString& Hashable,
    V <: Equatable<V> & ToString & Hashable {
    protected var graph: Graph<V, E>

    protected var vertexList: ?ArrayList<V>
    protected var edgeList: ?ArrayList<E>

    protected var startVertex: ?V

    protected var endVertex: ?V

    protected var weight: Float64

    public init(graph: Graph<V, E>, startVertex: ?V, endVertex: ?V, edgeList: ?ArrayList<E>, weight: Float64) {
        this(graph, startVertex, endVertex, None, edgeList, weight);
    }

    public init(graph: Graph<V, E>, vertexList: ?ArrayList<V>, weight: Float64) {
        if (vertexList.getOrThrow().isEmpty()) {
            startVertex = None
        } else {
            startVertex = vertexList.getOrThrow()[0]
        }
        if (vertexList.getOrThrow().isEmpty()) {
            endVertex = None
        } else {
            endVertex = vertexList.getOrThrow()[vertexList.getOrThrow().size - 1]
        }
        this.graph = graph
        this.startVertex = startVertex
        this.endVertex = endVertex
        this.vertexList = vertexList
        this.edgeList = None
        this.weight = weight
    }

    public GraphWalk(graph: Graph<V, E>, startVertex: ?V, endVertex: ?V, vertexList: ?ArrayList<V>,
        edgeList: ?ArrayList<E>, weight: Float64) {
        // Some necessary but not sufficient conditions for valid paths
        if (vertexList.isNone() && edgeList.isNone()) {
            throw IllegalArgumentException("Vertex list and edge list cannot both be null!");
        }
        if (startVertex.isSome() && vertexList.isSome() && edgeList.isSome() && (edgeList.getOrThrow().size + 1)!=(vertexList.getOrThrow().size)) {
            throw IllegalArgumentException(
                "VertexList and edgeList do not correspond to the same path (cardinality of vertexList +1 must equal the cardinality of the edgeList)"
            );
        }
        if ((startVertex.isSome() && endVertex.isNone()) || (startVertex.isNone() && endVertex.isSome())) {
            throw IllegalArgumentException(
                "Either the start and end vertices must both be null, or they must both be not null (one of them is null)"
            );
        }

        this.graph = graph
        this.startVertex = startVertex
        this.endVertex = endVertex
        this.vertexList = vertexList
        this.edgeList = edgeList
        this.weight = weight
    }

    public func getGraph(): Graph<V, E> {
        return graph;
    }

    public func getStartVertex(): ?V {
        return startVertex;
    }

    public func getEndVertex(): ?V {
        return endVertex;
    }

    public func getEdgeList(): ?ArrayList<E> {
        if (edgeList.isSome()) {
            return edgeList
        } else {
            var vertexList: ?ArrayList<V> = this.getVertexList();
            if (vertexList.getOrThrow().size < 2) {
                let a = ArrayList<E>();
                return a
            }

            var g: Graph<V, E> = this.getGraph();
            var edgeList: ?ArrayList<E> = ArrayList<E>();
            var vertexIterator: Iterator<V> = vertexList.getOrThrow().iterator();
            var u: ?V = vertexIterator.next();

            for (v in vertexIterator.skip(1)) {
                edgeList.getOrThrow().append(g.getEdge(u.getOrThrow(), v).getOrThrow())
                u = v
            }
            return edgeList;
        }
    }

    public func getVertexList(): ?ArrayList<V> {
        if (vertexList.isSome()) {
            return vertexList
        } else {
            var edgeList: ?ArrayList<E> = this.getEdgeList();

            if (edgeList.getOrThrow().isEmpty()) {
                var startVertex: ?V = getStartVertex();
                if (startVertex.isSome() && startVertex == getEndVertex()) {
                    let a = ArrayList<V>(startVertex.getOrThrow());
                    return a
                } else {
                    let a = ArrayList<V>();
                    return a
                }
            }

            var g: Graph<V, E> = this.getGraph();
            var list: ?ArrayList<V> = ArrayList<V>();
            var v: V = this.getStartVertex().getOrThrow();
            list.getOrThrow().append(v);
            for (e in edgeList.getOrThrow()) {
                v = Graphs<V, E>.getOppositeVertex(g, e, v)
                list.getOrThrow().append(v);
            }
            return list;
        }
    }

    public func setWeight(weight: Float64): Unit {
        this.weight = weight
    }

    public func getWeight(): Float64 {
        return weight;
    }

    public func getLength(): Int64 {
        if (edgeList.isSome()) {
            return edgeList.getOrThrow().size;
        } else if (vertexList.isSome() && !vertexList.getOrThrow().isEmpty()) {
            return vertexList.getOrThrow().size - 1;
        } else {
            return 0;
        }
    }

    public func toString(): String {
        if (vertexList.isSome()) {
            return vertexList.toString();
        } else {
            return edgeList.toString();
        }
    }
    //TODO
    // public boolean equals(Object o)
    // {
    //     if (o == null || !(o instanceof GraphWalk))
    //         return false;
    //     else if (this == o)
    //         return true;
    //     @SuppressWarnings("unchecked") GraphWalk<V, E> other = (GraphWalk<V, E>) o;
    //     if (this.isEmpty() && other.isEmpty())
    //         return true;

    //     if (this.isEmpty())
    //         return false;

    //     if (!this.startVertex.equals(other.getStartVertex())
    //         || !this.endVertex.equals(other.getEndVertex()))
    //         return false;
    //     // If this path is expressed as a vertex list, we may get away by comparing the other path's
    //     // vertex list
    //     // This only works if its vertexList identifies a unique path in the graph
    //     if (this.edgeList == null && !other.getGraph().getType().isAllowingMultipleEdges())
    //         return this.vertexList.equals(other.getVertexList());
    //     else // Unlucky, we need to compare the edge lists,
    //         return this.getEdgeList().equals(other.getEdgeList());
    // }

    public func reverse(walkWeightCalculator: (GraphWalk<V, E>) -> Float64): GraphWalk<V, E> {
        var revVertexList: ?ArrayList<V> = None;
        var revEdgeList: ?ArrayList<E> = None;
        var revWeight: Float64 = 0.0;

        if (vertexList.isSome()) {
            revVertexList = Some(ArrayList<V>(this.vertexList.getOrThrow()))
            revVertexList.getOrThrow().reverse();
            if (graph.getType().isUndirected()) {
                revWeight = this.weight
            }

            // Check validity of the path. If the path is invalid, then calculating its weight may
            // result in an undefined exception.
            // If an edgeList is provided, then this check can be postponed to the construction of
            // the reversed edge list
            if (!graph.getType().isUndirected() && edgeList.isNone()) {
                for (i in 0..revVertexList.getOrThrow().size - 1) {
                    var u: ?V = revVertexList.getOrThrow().get(i);
                    var v: ?V = revVertexList.getOrThrow().get(i + 1);
                    //u v 一定能被找到
                    var edge: ?E = graph.getEdge(u.getOrThrow(), v.getOrThrow());
                    if (edge.isNone()) {
                        throw InvalidGraphWalkException(
                            "this walk cannot be reversed. The graph does not contain a reverse arc for arc ${graph.getEdge(v.getOrThrow(), u.getOrThrow())}"
                        );
                    } else {
                        revWeight += graph.getEdgeWeight(edge.getOrThrow())
                    }
                }
            }
        }

        if (edgeList.isSome()) {
            revEdgeList = Some(ArrayList<E>(this.edgeList.getOrThrow().size))

            if (graph.getType().isUndirected()) {
                revEdgeList.getOrThrow().appendAll(this.edgeList.getOrThrow());
                revEdgeList.getOrThrow().reverse()
                revWeight = this.weight
            } else {
                var listIterator: ArrayList<E> = this.edgeList.getOrThrow();
                var index = listIterator.size - 1;
                while (index >= 0) {
                    var e: E = listIterator[index];
                    var u: V = graph.getEdgeSource(e);
                    var v: V = graph.getEdgeTarget(e);
                    var revEdge: ?E = graph.getEdge(v, u);
                    if (revEdge.isNone()) {
                        throw InvalidGraphWalkException(
                            "this walk cannot be reversed. The graph does not contain a reverse arc for arc ${e}");
                    }
                    revEdgeList.getOrThrow().append(revEdge.getOrThrow());
                    revWeight += graph.getEdgeWeight(revEdge.getOrThrow())
                    index -= 1
                }
            }
        }
        // Update weight of reversed walk
        var gw: GraphWalk<V, E> = GraphWalk<V, E>(this.graph, this.endVertex, this.startVertex, revVertexList,
            revEdgeList, 0.0);
        gw.weight = walkWeightCalculator(gw)
        return gw;
    }

    public func concat(extension: GraphWalk<V, E>, walkWeightCalculator: (GraphWalk<V, E>) -> Float64): GraphWalk<V, E> {
        if (this.isEmpty()) {
            throw IllegalArgumentException("An empty path cannot be extended");
        }
        if (!(this.endVertex == extension.getStartVertex())) {
            throw IllegalArgumentException(
                "This path can only be extended by another path if the end vertex of the orginal path and the start vertex of the extension are equal."
            );
        }

        var concatVertexList: ?ArrayList<V> = None;
        var concatEdgeList: ?ArrayList<E> = None;

        if (vertexList.isSome()) {
            concatVertexList = Some(ArrayList<V>(this.vertexList.getOrThrow()))
            var vertexListExtension: ArrayList<V> = extension.getVertexList().getOrThrow();
            for (i in 1..vertexListExtension.size) {
                concatVertexList.getOrThrow().append(vertexListExtension[i])
            }
        }

        if (edgeList.isSome()) {
            concatEdgeList = ArrayList<E>(this.edgeList.getOrThrow())
            concatEdgeList.getOrThrow().appendAll(extension.getEdgeList().getOrThrow());
        }

        var gw: GraphWalk<V, E> = GraphWalk<V, E>(this.graph, startVertex, extension.getEndVertex(), concatVertexList,
            concatEdgeList, 0.0);
        var weight = walkWeightCalculator(gw)
        gw.setWeight(weight);
        return gw;
    }

    public func isEmpty(): Bool {
        return startVertex.isNone();
    }

    public func verify(): Unit {
        if (isEmpty()) // Empty path
        {
            return
        }

        if (vertexList.isSome() && !vertexList.getOrThrow().isEmpty()) {
            if (!(startVertex == vertexList.getOrThrow().get(0))) {
                throw InvalidGraphWalkException("The start vertex must be the first vertex in the vertex list");
            }
            if (!(endVertex == vertexList.getOrThrow().get(vertexList.getOrThrow().size - 1))) {
                throw InvalidGraphWalkException("The end vertex must be the last vertex in the vertex list");
            }
            // All vertices and edges in the path must be contained in the graph
            if (!graph.vertexSet().containsAll(vertexList.getOrThrow())) {
                throw InvalidGraphWalkException("Not all vertices in the path are contained in the graph");
            }

            if (edgeList.isNone()) {
                // Verify sequence
                var it: Iterator<V> = vertexList.getOrThrow().iterator();
                for (i in 0..vertexList.getOrThrow().size - 1) {
                    var u = vertexList.getOrThrow()[i]
                    var v = vertexList.getOrThrow()[i + 1]
                    if (graph.getEdge(u, v) == None) {
                        throw InvalidGraphWalkException(
                            "The vertexList does not constitute to a feasible path. Edge (${u},${v} does not exist in the graph."
                        );
                    }
                }
                // for (v in it.skip(1)) {
                //     if (graph.getEdge(u.getOrThrow(), v).isNone()) {
                //         throw InvalidGraphWalkException(
                //             "The vertexList does not constitute to a feasible path. Edge (${u},${v} does not exist in the graph."
                //         );
                //     }
                //     u = v
                // }
            }
        }

        if (edgeList.isSome() && !edgeList.getOrThrow().isEmpty()) {
            if (!Graphs.testIncidence(graph, edgeList.getOrThrow().get(0).getOrThrow(), startVertex.getOrThrow())) {
                throw InvalidGraphWalkException("The first edge in the edge list must leave the start vertex");
            }
            if (!graph.edgeSet().containsAll(edgeList.getOrThrow())) {
                throw InvalidGraphWalkException("Not all edges in the path are contained in the graph");
            }

            if (vertexList.isNone()) {
                var u: ?V = startVertex;
                for (edge in edgeList.getOrThrow()) {
                    if (!Graphs.testIncidence(graph, edge, u.getOrThrow())) {
                        throw InvalidGraphWalkException(
                            "The edgeList does not constitute to a feasible path. Conflicting edge: ${edge}");
                    }
                    u = Graphs.getOppositeVertex(graph, edge, u.getOrThrow())
                }
                if (!(u == endVertex)) {
                    throw InvalidGraphWalkException("The path defined by the edgeList does not end in the endVertex.");
                }
            }
        }

        if (vertexList.isSome() && edgeList.isSome()) {
            // Verify that the path is an actual path in the graph
            if (edgeList.getOrThrow().size + 1 != vertexList.getOrThrow().size) {
                throw InvalidGraphWalkException(
                    "VertexList and edgeList do not correspond to the same path (cardinality of vertexList +1 must equal the cardinality of the edgeList)"
                );
            }

            for (i in 0..vertexList.getOrThrow().size - 1) {
                var u: V = vertexList.getOrThrow().get(i).getOrThrow();
                var v: V = vertexList.getOrThrow().get(i + 1).getOrThrow();
                var edge: E = getEdgeList().getOrThrow().get(i).getOrThrow();

                if (graph.getType().isDirected()) { // Directed graph
                    if (!(graph.getEdgeSource(edge) == (u)) || !(graph.getEdgeTarget(edge) == (v))) {
                        throw InvalidGraphWalkException("VertexList and edgeList do not form a feasible path");
                    }
                } else { // Undirected or mixed
                    if (!Graphs.testIncidence(graph, edge, u) || !(Graphs.getOppositeVertex(graph, edge, u) == (v))) {
                        throw InvalidGraphWalkException("VertexList and edgeList do not form a feasible path");
                    }
                }
            }
        }
    }

    public static func emptyWalk(graph: Graph<V, E>): GraphWalk<V, E> {
        return GraphWalk<V, E>(graph, None, None, ArrayList<V>(), ArrayList<E>(), 0.0);
    }

    public static func singletonWalk(graph: Graph<V, E>, v: V): GraphWalk<V, E> {
        return singletonWalk(graph, v, 0.0);
    }

    public static func singletonWalk(graph: Graph<V, E>, v: V, weight: Float64): GraphWalk<V, E> {
        return GraphWalk<V, E>(graph, v, v, ArrayList<V>(1), ArrayList<E>(), weight);
    }
}
