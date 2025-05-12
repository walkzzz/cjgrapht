package cjgrapht.alg.shortestpath

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.math.*

public class JohnsonShortestPaths<V, E> <: BaseShortestPathAlgorithm<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private var distance: ArrayList<ArrayList<Float64>>
    private var pred: ArrayList<ArrayList<?E>>
    private var vertexIndices: Map<V, Int64>
    private let comparator: ToleranceDoubleComparator

    public init(graph: Graph<V, E>) {
        this(graph, ToleranceDoubleComparator.DEFAULT_EPSILON)
    }

    public JohnsonShortestPaths(graph: Graph<V, E> , epsilon: Float64) {
        super(graph)
        this.distance = ArrayList<ArrayList<Float64>>()
        this.pred = ArrayList<ArrayList<?E>>()
        this.vertexIndices = HashMap<V, Int64>()
        this.comparator = ToleranceDoubleComparator(epsilon)
    }

    public func getPath(source: V, sink: V): ?GraphPath<V, E> {
        if (!graph.containsVertex(source)) {
            throw IllegalArgumentException(GRAPH_MUST_CONTAIN_THE_SOURCE_VERTEX)
        }
        if (!graph.containsVertex(sink)) {
            throw IllegalArgumentException(GRAPH_MUST_CONTAIN_THE_SINK_VERTEX)
        }
        run()
        if (source == sink) {
            return GraphWalk.singletonWalk(graph, source, 0.0)
        }

        let vSource = vertexIndices[source]
        let vSink = vertexIndices[sink]
        var cur = sink
        var e = pred[vSource][vSink]
        let edgeList = ArrayList<E>()

        while (e != None) {
            edgeList.insert(0, e.getOrThrow())
            cur = Graphs.getOppositeVertex(graph, e.getOrThrow(), cur)
            e = pred[vSource][vertexIndices[cur]]
        }
        return GraphWalk<V, E>(graph, source, sink, None, edgeList, distance[vSource][vSink])
    }

    public func getPathWeight(source: V, sink: V): Float64 {
        if (!graph.containsVertex(source)) {
            throw IllegalArgumentException(GRAPH_MUST_CONTAIN_THE_SOURCE_VERTEX)
        }
        if (!graph.containsVertex(sink)) {
            throw IllegalArgumentException(GRAPH_MUST_CONTAIN_THE_SINK_VERTEX)
        }
        run()
        return distance[vertexIndices[source]][vertexIndices[sink]]
    }

    private func run() {
        GraphTests.requireDirectedOrUndirected(graph)

        var detectedNegativeEdge: ?E = None
        for (e in graph.edgeSet()) {
            if (comparator.compare(graph.getEdgeWeight(e), 0.0) < 0) {
                detectedNegativeEdge = e
                break
            }
        }

        if (detectedNegativeEdge != None) {
            if (graph.getType().isUndirected()) {
                let source: V = graph.getEdgeSource(detectedNegativeEdge.getOrThrow())
                let weight: Float64 = graph.getEdgeWeight(detectedNegativeEdge.getOrThrow())
                let cycle: GraphWalk<V, E> = GraphWalk<V, E>(
                        graph, source, source,
                        ArrayList(detectedNegativeEdge.getOrThrow(), detectedNegativeEdge.getOrThrow()), 2.0 * weight)
                throw NegativeCycleDetectedException(
                    GRAPH_CONTAINS_A_NEGATIVE_WEIGHT_CYCLE, cycle)
            }
            runWithNegativeEdgeWeights(graph)
        } else {
            runWithPositiveEdgeWeights(graph)
        }
    }

    private func runWithPositiveEdgeWeights(g: Graph<V, E>) {
        vertexIndices = computeVertexIndices(g)
        let n = g.vertexSet().size
        distance = ArrayList<ArrayList<Float64>>(n, {_ => ArrayList<Float64>(n, {_ => Float64.Inf})})
        pred = ArrayList<ArrayList<?E>>(n, {_ => ArrayList<?E>(n, {_ => None})})

        for (v in g.vertexSet()) {
            let it: DijkstraClosestFirstIterator<V, E> = 
                DijkstraClosestFirstIterator<V, E>(g, v, Float64.Inf)
            while (it.hasNext()) {
                it.next()
            }
            let distanceMap: Map<V, Float64> = HashMap<V, Float64>()
            let predecessorMap: Map<V, ?E>  = HashMap<V, ?E>()

            let distanceAndPredecessorMap = it.getDistanceAndPredecessorMap()
            for (entry in distanceAndPredecessorMap) {
                let u = entry[0]
                let pair = entry[1]
                distanceMap.put(u, pair[0])
                predecessorMap.put(u, pair[1])
            }

            for (u in g.vertexSet()) {
                var oldDistance: Float64
                if (distanceMap.contains(u)) {
                    oldDistance = distanceMap[u]
                } else {
                    oldDistance = Float64.Inf
                }
                var oldPredecessor: ?E
                if (predecessorMap.contains(u)) {
                    oldPredecessor = predecessorMap[u]
                } else {
                    oldPredecessor = None
                }

                distance[vertexIndices[v]][vertexIndices[u]] = oldDistance
                pred[vertexIndices[v]][vertexIndices[u]] = oldPredecessor
            }
        }
    }

    private func runWithNegativeEdgeWeights(g: Graph<V, E>): Unit {
        let vertexWeights: Map<V, Float64> = computeVertexWeights(g)

        let newEdgeWeights: Map<E, Float64> = HashMap<E, Float64>()
        for (e in g.edgeSet()) {
            let u = g.getEdgeSource(e)
            let v = g.getEdgeTarget(e)
            let weight: Float64 = g.getEdgeWeight(e)
            newEdgeWeights.put(e, weight + vertexWeights[u] - vertexWeights[v])
        }

        let newEdgeWeightsGraph: Graph<V, E> = AsWeightedGraph<V, E>(g, newEdgeWeights)

        vertexIndices = computeVertexIndices(g)
        let n = g.vertexSet().size
        distance = ArrayList<ArrayList<Float64>>(n, {_ => ArrayList<Float64>(n, {_ => Float64.Inf})})
        pred = ArrayList<ArrayList<?E>>(n, {_ => ArrayList<?E>(n, {_ => None})})

        for (v in g.vertexSet()) {
            let it: DijkstraClosestFirstIterator<V, E> = DijkstraClosestFirstIterator<V, E>(
                newEdgeWeightsGraph, v, Float64.Inf)
            while (it.hasNext()) {
                it.next()
            }   

            let distanceMap: Map<V, Float64> = HashMap<V, Float64>()
            let predecessorMap: Map<V, ?E>  = HashMap<V, ?E>()

            let distanceAndPredecessorMap = it.getDistanceAndPredecessorMap()
            for (entry in distanceAndPredecessorMap) {
                let u = entry[0]
                let pair = entry[1]
                distanceMap.put(u, pair[0])
                predecessorMap.put(u, pair[1])
            }

            for (u in g.vertexSet()) {
                let oldDistance = distanceMap[u]
                let oldPredecessor = predecessorMap[u]

                var newDistance = 0.0
                var newPredecessor: ?E

                if (distanceMap.contains(u)) {
                    newDistance = oldDistance - vertexWeights[v] + vertexWeights[u]
                    newPredecessor = oldPredecessor
                } else {
                    newDistance = Float64.Inf
                    newPredecessor = None
                }

                distance[vertexIndices[v]][vertexIndices[u]] = newDistance
                pred[vertexIndices[v]][vertexIndices[u]] = newPredecessor
            }
        }

    }

    private func computeVertexWeights(g: Graph<V, E>): Map<V, Float64> {
        if (!g.getType().isDirected()) {
            throw IllegalArgumentException("Graph must be directed")
        }

        let graphTypeBuilder: GraphTypeBuilder<V, E> = GraphTypeBuilder<V, E>.directed()
        graphTypeBuilder.allowingMultipleEdges(true)
        graphTypeBuilder.allowingSelfLoops(true)
        graphTypeBuilder.edgeSupplier(graph.getEdgeSupplier())
        graphTypeBuilder.vertexSupplier(graph.getVertexSupplier())
        let extraGraph: Graph<V, E> = graphTypeBuilder.buildGraph()

        let s = extraGraph.addVertex()

        let zeroWeightFunction: Map<E, Float64> = HashMap<E, Float64>()
        for (v in g.vertexSet()) {
            extraGraph.addVertex(v)
            zeroWeightFunction.put(extraGraph.addEdge(s.getOrThrow(), v).getOrThrow(), 0.0)
        }

        let unionGraph: Graph<V, E> = AsGraphUnion<V, E>(AsWeightedGraph<V, E>(extraGraph, zeroWeightFunction), g)

        let paths: SingleSourcePaths<V, E> = BellmanFordShortestPath<V, E>(unionGraph).getPaths(s.getOrThrow())
        let weights: Map<V, Float64> = HashMap<V, Float64>()
        for (v in g.vertexSet()) {
            weights.put(v, paths.getWeight(v))
        }
        return weights
    }

    private func computeVertexIndices(g: Graph<V, E>): Map<V, Int64> {
        let numbering: Map<V, Int64> = HashMap<V, Int64>()
        var num = 0
        for (v in g.vertexSet()) {
            numbering.put(v, num)
            num = num+1
        }
        return numbering
    }
}

public class JohnsonSingleSourcePaths<V, E> <: SingleSourcePaths<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private let source: V
    private let jsShortestPaths: JohnsonShortestPaths<V, E>

    public init(jsShortestPaths: JohnsonShortestPaths<V, E>, source: V){
        this.jsShortestPaths = jsShortestPaths
        this.source = source
    }

    public func getGraph(): Graph<V, E> {
        return jsShortestPaths.graph
    }

    public func getSourceVertex(): V {
        return source
    }

    public func getWeight(sink: V): Float64 {
        return jsShortestPaths.getPathWeight(source, sink)
    }

    public func getPath(sink: V) {
        return jsShortestPaths.getPath(source, sink)
    }
}