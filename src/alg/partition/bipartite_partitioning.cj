package cjgrapht.alg.partition

import cjgrapht.graph.*
import cjgrapht.alg.interfaces.*
import cjgrapht.util.*
import std.collection.*

public class BipartitePartitioning<V, E> <: PartitioningAlgorithm<V> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private let graph: Graph<V, E>
    private var computed: Bool = false
    private var cachedPartitioning: ?Partitioning<V>

    public BipartitePartitioning(graph: Graph<V, E>) {
        this.graph = graph
        this.cachedPartitioning = None<Partitioning<V>>
    }

    public func isBipartite(): Bool {
        if(GraphTests.isEmpty(graph)) {
            return true
        }
        try {
            if (4* graph.edgeSet().size > graph.vertexSet().size*graph.vertexSet().size) {
                return false
            }
        } catch (e: ArithmeticException) {
            //ignore
        }
        return this.getPartitioning().isSome()
    }

    public override func getPartitioning(): ?Partitioning<V> {
        if (computed) {
            return cachedPartitioning
        }
        let unknown: Set<V> = HashSet<V>()
        unknown.putAll(graph.vertexSet())
        let odd: Set<V> = HashSet<V>()
        let quene: ArrayList<V> = ArrayList<V>()

        while (!unknown.isEmpty()) {
            if (quene.isEmpty()) {
                quene.append(unknown.iterator().next().getOrThrow())
            }
            var v: V = quene.remove(0)
            unknown.remove(v)

            for (e in graph.edgesOf(v)) {
                var n: V = Graphs.getOppositeVertex(graph, e, v)
                if (unknown.contains(n)) {
                    quene.append(n)
                    if (!odd.contains(v)) {
                        odd.put(n)
                    }
                } else if (odd.contains(v) == odd.contains(n)) {
                    computed = true
                    cachedPartitioning = None
                    return None<Partitioning<V>>
                }
            }
        }

        let even: Set<V> = HashSet<V>()
        even.putAll(graph.vertexSet())
        even.removeAll(odd)
        computed = true
        cachedPartitioning = PartitioningImpl<V>(ArrayList<Set<V>>(even, odd))
        return cachedPartitioning
    }

    public override func isValidPartitioning(partitioning: Partitioning<V>): Bool {
        if (partitioning.getNumberPartitions() != 2) {
            return false
        }
        let firstPartition = partitioning.getPartition(0)
        let secondPartition = partitioning.getPartition(1)

        if (graph.vertexSet().size != firstPartition.size + secondPartition.size) {
            return false
        }

        for (v in graph.vertexSet()) {
            var otherPartition: Set<V>
            if (firstPartition.contains(v)) {
                otherPartition = secondPartition
            } else if (secondPartition.contains(v)) {
                otherPartition = firstPartition
            } else {
                return false
            }

            for (e in graph.edgesOf(v)) {
                var other: V = Graphs.getOppositeVertex(graph, e, v)
                if (!otherPartition.contains(other)) {
                    return false
                }
            }
        }
        return true
    }
}