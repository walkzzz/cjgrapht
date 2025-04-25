package cjgrapht.alg.shortestpath 

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.math.*

public class BidirectionalDijkstraShortestPath<V, E> <: BaseBidirectionalShortestPathAlgorithm<V, E>
    where E <: Equatable<E> & ToString & Hashable,
          V <: Equatable<V> & ToString & Hashable {

    private var radius: Float64
    private var distances: HashMap<V, Float64>
    private var predecessors: HashMap<V, E>

    public BidirectionalDijkstraShortestPath(graph: Graph<V, E>, radius: Float64) {
        super(graph)
        if (radius < 0.0) {
            throw IllegalArgumentException("Radius must be non-negative")
        }

        for (e in graph.edgeSet()) {
            let weight = graph.getEdgeWeight(e)
            if (weight < 0.0) {
                throw IllegalArgumentException("Graph contains negative edge weights")
            }
        }

        this.radius = radius
        this.distances = HashMap<V, Float64>()
        this.predecessors = HashMap<V, E>()
    }

    public static func findPathBetween<V, E>(graph: Graph<V, E>, source: V, sink: V): ?GraphPath<V, E>
        where E <: Equatable<E> & ToString & Hashable, V <: Equatable<V> & ToString & Hashable {
        let dijkstra = BidirectionalDijkstraShortestPath<V, E>(graph, Float64.Inf)
        return dijkstra.getPath(source, sink)
    }

    public override func getPath(source: V, sink: V): ?GraphPath<V, E> {
        if (!graph.containsVertex(source) || !graph.containsVertex(sink)) {
            throw IllegalArgumentException("Graph must contain both source and sink vertex")
        }

        if (source == sink) {
            return createEmptyPath(source, sink)
        }

        let forwardFrontier = DijkstraSearchFrontier<V, E>(graph)
        var backwardGraph: Graph<V, E>

        if (graph.getType().isDirected()) {
            backwardGraph = EdgeReversedGraph(graph)
        } else {
            backwardGraph = graph
        }

        let backwardFrontier = DijkstraSearchFrontier<V, E>(backwardGraph)

        forwardFrontier.updateDistance(source, None, 0.0)
        backwardFrontier.updateDistance(sink, None, 0.0)

        var bestPath = Float64.Inf
        var bestPathCommonVertex: ?V = None

        var frontier = forwardFrontier
        var otherFrontier = backwardFrontier

        while (true) {
            if (frontier.heap.isEmpty() || otherFrontier.heap.isEmpty()) {
                 break
            }

            let (_, fDist1) = frontier.heap.peek().getOrThrow()
            let (_, fDist2) = otherFrontier.heap.peek().getOrThrow()

            if ((fDist1 + fDist2) >= bestPath) {
                break
            }

            let node = frontier.heap.extractMin().getOrThrow()
            let (v, vDistance) = node

            for (e in frontier.graph.outgoingEdgesOf(v)) {
                let u = Graphs.getOppositeVertex(frontier.graph, e, v)
                let eWeight = frontier.graph.getEdgeWeight(e)

                frontier.updateDistance(u, e, vDistance + eWeight)

                if (otherFrontier.seen.contains(u)) {
                    let bDistance = otherFrontier.getDistance(u)
                    let pathDistance = vDistance + eWeight + bDistance

                    if (pathDistance < bestPath) {
                        bestPath = pathDistance
                        bestPathCommonVertex = Some(u)
                    } 
                }
            }

            let tmp = frontier
            frontier = otherFrontier
            otherFrontier = tmp
        }

        if (bestPath < Float64.Inf && bestPath > -Float64.Inf) {
            if (bestPath <= radius) {
                return createPath(graph, forwardFrontier, backwardFrontier, bestPath, source, bestPathCommonVertex.getOrThrow(), sink)
            } else {
                return createEmptyPath(source, sink)
            }
        } else {
            return createEmptyPath(source, sink)
        }
    }

}



public class DijkstraSearchFrontier<V, E> <: BaseSearchFrontier<V, E> 
    where E <: Equatable<E> & Hashable & ToString, V <: Equatable<V> & Hashable & ToString { 

    public let heap: MinimumHeap<(V, Float64)>
    public let seen: Map<V, (Float64, ?E)>

    private static func compareTuples(a: (V, Float64), b: (V, Float64)): Int64 {
        let (_, valueA) = a
        let (_, valueB) = b

        if (valueA < valueB) {
            return -1
        } else if (valueA == valueB) {
            return 0
        } else {
            return 1
        }
    }
        
    public DijkstraSearchFrontier(graph: Graph<V, E>) {
        super(graph)
        this.heap = MinimumHeap<(V, Float64)>(compareTuples)
        this.seen = HashMap<V, (Float64, ?E)>()
    }

    public func updateDistance(v: V, e: ?E, newDistance: Float64) {
        let shouldUpdate: Bool

        if (seen.contains(v)) {
            let (existingDistance, _) = seen[v]
            shouldUpdate = newDistance < existingDistance
        } else {
            shouldUpdate = true
        }

        if (shouldUpdate) {
            seen.put(v, (newDistance, e))

            var indexToRemove: ?Int64 = None

            for (i in 0..heap.size()) {
                let (vertex, _) = heap[i]
                if (vertex == v) {
                    indexToRemove = i
                    break
                }
            }

            if (!indexToRemove.isNone()) {
                heap.removeAt(indexToRemove.getOrThrow())
            }

            heap.insert((v, newDistance))
        }
    }

    public override func getDistance(v: V): Float64 {
        let node = seen.get(v)
        if (node.isNone())  {
            return Float64.Inf
        } else {
            let (dist, _) = node.getOrThrow()
            return dist
        }
    }

    public override func getTreeEdge(v: V): ?E {
        let node = seen.get(v)
        if (node.isNone())  {
            return None
        } else {
            let (_, edge) = node.getOrThrow()
            return edge
        }
    }
}
