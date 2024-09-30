package cjgrapht.graph

import std.collection.*

public class GraphWalk<V, E> <: GraphPath<V, E> where E <: Equatable<E> & ToString,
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
            throw Exception("Vertex list and edge list cannot both be null!");
        }
        if (startVertex.isSome() && vertexList.isSome() && edgeList.isSome() && edgeList.getOrThrow().size + 1 !=
            vertexList.getOrThrow().size) {
            throw Exception(
                "VertexList and edgeList do not correspond to the same path (cardinality of vertexList +1 must equal the cardinality of the edgeList)"
            );
        }
        if ((startVertex.isSome() && endVertex.isNone()) || (startVertex.isNone() && endVertex.isSome())) {
            throw Exception(
                "Either the start and end vertices must both be null, or they must both be not null (one of them is null)"
            );
        }

        this.graph = graph
        this.startVertex = startVertex.getOrThrow()
        this.endVertex = endVertex.getOrThrow()
        this.vertexList = vertexList.getOrThrow()
        this.edgeList = edgeList.getOrThrow()
        this.weight = weight
    }

    public func getGraph():Graph<V, E>
    {
        return graph;
    }

    public func getStartVertex():?V
    {
        return startVertex;
    }

    public func getEndVertex():?V
    {
        return endVertex;
    }

    // public func getEdgeList():?ArrayList<E>
    // {
    //     return (edgeList != null ? edgeList : GraphPath.super.getEdgeList());
    // }

    // public List<V> getVertexList()
    // {
    //     return (vertexList != null ? vertexList : GraphPath.super.getVertexList());
    // }

    public func getWeight():Float64
    {
        return weight;
    }
}
