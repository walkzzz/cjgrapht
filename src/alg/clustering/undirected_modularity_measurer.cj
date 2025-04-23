package cjgrapht.alg.clustering

import cjgrapht.graph.Graph
import cjgrapht.graph.GraphTests
import cjgrapht.graph.Graphs
import std.collection.*

public class UndirectedModularityMeasurer<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private static let INVALID_PARTITION_OF_VERTICES: String = "Invalid partition of vertices"
    private let graph: Graph<V, E>
    private var m: Float64 = 0.0
    private let degrees: Map<V, Float64>

    public init(graph: Graph<V, E>) {
        this.graph = GraphTests.requireUndirected(graph)
        this.degrees = HashMap<V, Float64>()
        precomputeDegrees(graph)
    }

    public func modularity(partitions: ArrayList<Set<V>>): Float64 {
        let totalPartitions: Int64 = partitions.size
        let vertexPartition: Map<V, Int64> = HashMap<V, Int64>()
        let weightedDegreeInPartition: Array<Float64> = Array<Float64>(totalPartitions, item: 0.0)
        var curPartition: Int = 0
        for (partition in partitions) {
            weightedDegreeInPartition[curPartition] = 0.0
            for (v in partition) {
                vertexPartition[v] = curPartition
                let d = degrees[v] as Float64 ?? throw IllegalArgumentException(INVALID_PARTITION_OF_VERTICES)
                weightedDegreeInPartition[curPartition] += d
            }
            curPartition++
        }

        var edgeWeightInPartition: Array<Float64> = Array<Float64>(totalPartitions, item: 0.0)
        for (e in graph.edgeSet()) {
            let v: V = graph.getEdgeSource(e)
            let u: V = graph.getEdgeTarget(e)

            let pv: ?Int64 = vertexPartition[v]
            let npv = pv ?? throw IllegalArgumentException(INVALID_PARTITION_OF_VERTICES)
            let pu: ?Int64 = vertexPartition[u]
            let npu = pu ?? throw IllegalArgumentException(INVALID_PARTITION_OF_VERTICES)

            if (npv == npu) {
                edgeWeightInPartition[npv] += graph.getEdgeWeight(e)
            }
        }

        var mod: Float64 = 0.0
        for (p in 0..totalPartitions) {
            let expectedEdgeWeightInPartition: Float64 = weightedDegreeInPartition[p] * weightedDegreeInPartition[p] / (2.0 * m)
            mod += 2.0 * edgeWeightInPartition[p] - expectedEdgeWeightInPartition
        }
        mod /= 2.0 * m

        return mod
    }

    private func precomputeDegrees(graph: Graph<V, E>): Unit {
        if (graph.getType().isWeighted()) {
            m = graph.edgeSet() |> map {e => graph.getEdgeWeight(e)} |> sumEdgeWeight
            for (v in graph.vertexSet()) {
                var sum: Float64 = 0.0
                for (e in graph.outgoingEdgesOf(v)) {
                    let u: V = Graphs.getOppositeVertex(graph, e, v)
                    if (u == v) {
                        sum += 2.0 * graph.getEdgeWeight(e)
                    } else {
                        sum += graph.getEdgeWeight(e)
                    }
                }
                degrees[v] = sum
            }
        } else {
            m = Float64(graph.edgeSet().size)
            for (v in graph.vertexSet()) {
                degrees[v] = Float64(graph.degreeOf(v))
            }
        }
    }

    private func sumEdgeWeight(set: Iterator<Float64>): Float64 {
        var sum: Float64 = 0.0
        for (v in set) {
            sum += v
        }
        return sum
    }
}
