package cjgrapht.alg.clustering

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.math.*
import std.random.*

public class LabelPropagationClustering<V, E> <: ClusteringAlgorithm<V> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private let graph: Graph<V, E>
    private let maxIterations: Int64
    private let rng: Random
    private var result: ?Clustering<V>

    public init(graph: Graph<V, E>, maxIterations: Int64, rng: Random) {
        this.graph = graph
        this.maxIterations = maxIterations
        this.rng = rng
        if (maxIterations < 0) {
            throw IllegalArgumentException("Max iterations cannot be negative")
        }
        this.result = None
    }

    public init(graph: Graph<V, E>) {
        this(graph, 0, Random())
    }

    public init(graph: Graph<V, E>, rng: Random) {
        this(graph, 0, rng)
    }

    public init(graph: Graph<V, E>, maxIterations: Int64) {
        this(graph, maxIterations, Random())
    }

    public override func getClustering(): Clustering<V> {
        if (result.isNone()) {
            result = ClusteringImpl<V>(
                LabelPropagationClusteringImplementation<V, E>(graph, rng, maxIterations).compute())
        }
        return result.getOrThrow()
    }
}

protected class LabelPropagationClusteringImplementation<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private let graph: Graph<V, E>
    private let rng: Random
    private let maxIterations: Int64
    private let labels: Map<V, String>

    public init(graph: Graph<V, E>, rng: Random, maxIterations: Int64) {
        this.graph = graph
        this.rng = rng
        this.maxIterations = maxIterations
        this.labels = HashMap<V, String>()

        var i = 0
        for (v in graph.vertexSet()) {
            labels[v] = i.toString()
            i++
        }
    }

    public func compute(): ArrayList<Set<V>> {
        var currentIteration = 0
        while (true) {
            if (maxIterations > 0 && currentIteration > maxIterations) {
                break
            }

            var anyChange: Bool = false
            let allVertices = ArrayList<V>(graph.vertexSet())
            // 由于仓颉没有shuffle方法，用随机数交换来打乱元素顺序
            for (i in 0..allVertices.size) {
                let randomIndex = rng.nextInt64(allVertices.size)
                if (randomIndex != i) {
                    let tmp = allVertices[randomIndex]
                    allVertices[randomIndex] = allVertices[i]
                    allVertices[i] = tmp
                }
            }
            for (v in allVertices) {
                if (updateLabel(v)) {
                    anyChange = true
                    break
                }
            }

            if (anyChange == false || shouldStop()) {
                break
            }
            currentIteration++
        }
        return computeCommunities()
    }

    private func shouldStop(): Bool {
        for (v in graph.vertexSet()) {
            let labelCountsAndMaximum: (Map<String, Int64>, Int64) = getNeighborLabelCountsAndMaximum(v)
            let counts: Map<String, Int64> = labelCountsAndMaximum[0]

            let vLabel: String = labels[v]
            var vLabelCount = 0
            if (counts.contains(vLabel)) {
                vLabelCount = counts[vLabel]
            }
            let maxCount = labelCountsAndMaximum[1]
            if (maxCount > vLabelCount) {
                return false
            }
        }
        return true
    }

    private func getNeighborLabelCountsAndMaximum(v: V): (Map<String, Int64>, Int64) {
        let counts = HashMap<String, Int64>()
        let vLabel: String = labels[v]
        var maxCount = 0
        for (e in graph.edgesOf(v)) {
            let u: V = Graphs.getOppositeVertex(graph, e, v)
            let uLabel: String = labels[u]
            var newCount = 1
            if (counts.contains(uLabel)) {
                newCount += counts[uLabel]
            }
            counts[uLabel] = newCount
            if (newCount > maxCount && uLabel != vLabel) {
                maxCount = newCount
            }
        }

        return (counts, maxCount)
    }

    private func updateLabel(v: V): Bool {
        if (graph.degreeOf(v) == 0) {
            return false;
        }

        let labelCountsAndMaximum: (Map<String, Int64>, Int64) = getNeighborLabelCountsAndMaximum(v)
        let counts = labelCountsAndMaximum[0]

        let oldLabel: String = labels[v]
        var vLabelCount = 0
        if (counts.contains(oldLabel)) {
            vLabelCount = counts[oldLabel]
        }

        let maxCount = max(labelCountsAndMaximum[1], vLabelCount)

        let maxLabels = counts.keys() |> filter {
            label => counts[label] == maxCount
        } |> collectArrayList

        let newLabel = maxLabels[rng.nextInt64(maxLabels.size)]
        if (oldLabel == newLabel) {
            return false
        } else {
            labels[v] = newLabel
            return true
        }
    }

    private func computeCommunities(): ArrayList<Set<V>> {
        let finalLabels = HashMap<V, String>()
        var nextLabel: Int64 = 0

        for (v in graph.vertexSet()) {
            if (finalLabels.contains(v)) {
                continue
            }

            // start a BFS
            let frontier = ArrayList<V>()
            let currentLabel: String = nextLabel.toString()
            nextLabel++
            finalLabels[v] = currentLabel
            frontier.append(v)

            while (!frontier.isEmpty()) {
                let u: V = frontier[0]
                frontier.remove(0)
                let uLabel: String = labels[u]

                for (e in graph.edgesOf(u)) {
                    let w: V = Graphs.getOppositeVertex(graph, e, u)
                    let wLabel: String = labels[w]
                    if (wLabel != uLabel || finalLabels.contains(w)) {
                        continue
                    }
                    finalLabels[w] = currentLabel
                    frontier.append(w)
                }
            }
        }
        return convert(graph, finalLabels)
    }

    private func convert(graph: Graph<V, E>, labels: Map<V, String>): ArrayList<Set<V>> {
        let clusterMap = HashMap<String, Set<V>>()
        for (v in graph.vertexSet()) {
            let rv: String = labels[v]
            // 不需要对rv判空
            var cluster: Set<V> = match (clusterMap.contains(rv)) {
                case true => clusterMap[rv]
                case false => HashSet<V>()
            }
            cluster.put(v)
            clusterMap[rv] = cluster
        }
        return ArrayList<Set<V>>(clusterMap.values())
    }
}
