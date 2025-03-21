package cjgrapht.alg.shortestpath

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*

public class FloydWarshallShortestPaths<V, E> <: BaseShortestPathAlgorithm<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private let vertices: ArrayList<V>
    private let degrees: ArrayList<Int64>
    private let vertexIndices: Map<V, Int64>
    // minimum vertex with degree at least 1
    private let minDegreeOne: Int64
    // minimum vertex with degree at least 2
    private let minDegreeTwo: Int64

    private let d: ArrayList<ArrayList<Float64>>
    private let backtrace: ArrayList<ArrayList<?E>>
    private var lastHopMatrix: ?ArrayList<ArrayList<?E>> = None

    public init(graph: Graph<V, E>) {
        super(graph);

        vertices = ArrayList<V>(graph.vertexSet())
        // 使用Lambda表达式作为comparator对vertices排序
        let compareVertex = {
            v1: V, v2: V => if (graph.degreeOf(v1) <= graph.degreeOf(v2)) {
                return Ordering.LT;
            } else {
                return Ordering.GT;
            }
        }
        vertices.sortBy(stable: true, comparator: compareVertex)

        degrees = ArrayList<Int64>()
        vertexIndices = HashMap<V, Int64>(vertices.size)

        var minDegOne = vertices.size;
        var minDegTwo = vertices.size;
        var i = 0;
        for (vertex in vertices) {
            vertexIndices[vertex] = i
            let degree = graph.degreeOf(vertex);
            degrees.append(degree);

            if (degree > 1) {
                if (i < minDegOne) {
                    minDegOne = i
                }
                if (i < minDegTwo) {
                    minDegTwo = i
                }
            } else if (i < minDegOne && degree == 1) {
                minDegOne = i
            }

            i++;
        }
        this.minDegreeOne = minDegOne
        this.minDegreeTwo = minDegTwo

        // 初始化，从而不必声明为可空类型
        let n = vertices.size;
        backtrace = ArrayList<ArrayList<?E>>(n, {_ => ArrayList<?E>(n, {_ => None})})
        d = ArrayList<ArrayList<Float64>>(n, {_ => ArrayList<Float64>(n, {_ => Float64.Inf})})
    }

    public func getShortestPathsCount(): Int64 {
        lazyCalculateMatrix();
        let n = vertices.size;
        var nShortestPaths = 0;
        for (i in 0..n) {
            for (j in 0..n) {
                if (i != j && d[i][j] != Float64.Inf) {
                    nShortestPaths++;
                }
            }
        }

        return nShortestPaths;
    }

    public func getPath(a: V, b: V): ?GraphPath<V, E> {
        if (!graph.containsVertex(a)) {
            throw IllegalArgumentException(GRAPH_MUST_CONTAIN_THE_SOURCE_VERTEX);
        }
        if (!graph.containsVertex(b)) {
            throw IllegalArgumentException(GRAPH_MUST_CONTAIN_THE_SINK_VERTEX);
        }

        lazyCalculateMatrix();

        let vA = vertexIndices[a];
        let vB = vertexIndices[b];

        if (backtrace[vA][vB] == None) {
            return createEmptyPath(a, b); // can be None
        }

        let edges = ArrayList<E>();
        var u = a;
        while (u != b) {
            let vU = vertexIndices[u];
            let e = backtrace[vU][vB].getOrThrow();
            edges.append(e);
            u = Graphs.getOppositeVertex(graph, e, u)
        }

        return GraphWalk<V, E>(graph, a, b, None, edges, d[vA][vB]);
    }

    public func getPathWeight(source: V, sink: V): Float64 {
        if (!graph.containsVertex(source)) {
            throw IllegalArgumentException(GRAPH_MUST_CONTAIN_THE_SOURCE_VERTEX);
        }
        if (!graph.containsVertex(sink)) {
            throw IllegalArgumentException(GRAPH_MUST_CONTAIN_THE_SINK_VERTEX);
        }

        lazyCalculateMatrix();
        return d[vertexIndices[source]][vertexIndices[sink]];
    }

    public func getFirstHop(a: V, b: V): ?V {
        lazyCalculateMatrix();

        let vA = vertexIndices[a];
        let vB = vertexIndices[b];

        let e = match (backtrace[vA][vB]) {
            case None => return None
            case Some(v) => v
        }
        return Graphs.getOppositeVertex(graph, e, a);
    }

    public func getLastHop(a: V, b: V): ?V {
        lazyCalculateMatrix();

        let vA = vertexIndices[a];
        let vB = vertexIndices[b];

        if (backtrace[vA][vB] == None) {
            return None;
        }
        populateLastHopMatrix();
        let e = lastHopMatrix.getOrThrow()[vA][vB].getOrThrow();

        return Graphs.getOppositeVertex(graph, e, b);
    }

    /**
     * Calculates the matrix of all shortest paths, but does not populate the last hops matrix.
     */
    private func lazyCalculateMatrix() {
        // 如果各点之间的距离已经计算过了，直接返回
        if (d[0][0] != Float64.Inf) {
            return;
        }

        let n = vertices.size;

        for (i in 0..n) {
            d[i][i] = 0.0
        }

        if (graph.getType().isUndirected()) {
            for (edge in graph.edgeSet()) {
                let source = graph.getEdgeSource(edge)
                let target = graph.getEdgeTarget(edge)
                if (source != target) {
                    let v1: Int64 = vertexIndices[source]
                    let v2: Int64 = vertexIndices[target]
                    let edgeWeight = graph.getEdgeWeight(edge)
                    if (edgeWeight < d[v1][v2]) {
                        d[v1][v2] = edgeWeight
                        d[v2][v1] = edgeWeight
                        backtrace[v1][v2] = edge
                        backtrace[v2][v1] = edge
                    }
                }
            }
        } else {
            for (v1 in graph.vertexSet()) {
                let i1 = vertexIndices[v1];
                for (e in graph.outgoingEdgesOf(v1)) {
                    let v2 = Graphs.getOppositeVertex(graph, e, v1);
                    if (v1 != v2) {
                        let i2 = vertexIndices[v2];
                        let edgeWeight = graph.getEdgeWeight(e);
                        if (edgeWeight < d[i1][i2]) {
                            d[i1][i2] = edgeWeight
                            backtrace[i1][i2] = e
                        }
                    }
                }
            }
        }

        // Floyd三重循环
        for (k in minDegreeTwo..n) {
            for (i in minDegreeOne..n) {
                if (i == k) {
                    continue;
                }
                for (j in minDegreeOne..n) {
                    if (i == j || j == k) {
                        continue;
                    }

                    if (d[i][k] + d[k][j] < d[i][j]) {
                        d[i][j] = d[i][k] + d[k][j]
                        backtrace[i][j] = backtrace[i][k]
                    }
                }
            }
        }
    }

    /**
     * Populate the last hop matrix, using the earlier computed backtrace matrix.
     */
    private func populateLastHopMatrix() {
        lazyCalculateMatrix();

        if (lastHopMatrix != None) {
            return;
        }

        let n = vertices.size;
        lastHopMatrix = ArrayList<ArrayList<?E>>(n, {_ => ArrayList<?E>(n, {_ => None})})
        let lastHopMatrixUnwrap = lastHopMatrix.getOrThrow();

        for (i in 0..n) {
            for (j in 0..n) {
                if (i == j || lastHopMatrixUnwrap[i][j] != None || backtrace[i][j] == None) {
                    continue;
                }
                // Reconstruct the path from i to j
                var u = vertices[i];
                let b = vertices[j];
                while (u != b) {
                    let vU = vertexIndices[u];
                    let e: E = backtrace[vU][j].getOrThrow();
                    let other: V = Graphs.getOppositeVertex(graph, e, u);
                    lastHopMatrixUnwrap[i][vertexIndices[other]] = e
                    u = other
                }
            }
        }
    }
}

public class FloydWarshallSingleSourcePaths<V, E> <: SingleSourcePaths<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private let fwShortestPaths: FloydWarshallShortestPaths<V, E>
    private let source: V

    public init(fwShortestPaths: FloydWarshallShortestPaths<V, E>, source: V) {
        this.fwShortestPaths = fwShortestPaths
        this.source = source
    }

    public func getGraph(): Graph<V, E> {
        return fwShortestPaths.graph;
    }

    public func getSourceVertex(): V {
        return source;
    }

    public func getWeight(sink: V): Float64 {
        return fwShortestPaths.getPathWeight(source, sink);
    }

    public func getPath(sink: V) {
        return fwShortestPaths.getPath(source, sink);
    }
}
