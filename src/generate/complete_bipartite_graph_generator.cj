package cjgrapht.generate

import cjgrapht.graph.*
import cjgrapht.util
import std.collection.*

public class CompleteBipartiteGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString {
    private let sizeA: Int
    private let sizeB: Int
    private let partitionA: HashSet<V>
    private let partitionB: HashSet<V>

    public init(partitionA: Int, partitionB: Int) {
        if (partitionA < 0 || partitionB < 0) {
            throw IllegalArgumentException("partition sizes must be non-negative")
        }
        this.sizeA = partitionA
        this.sizeB = partitionB
        this.partitionA = HashSet<V>(sizeA)
        this.partitionB = HashSet<V>(sizeB)
    }

    public init(partitionA: HashSet<V>, partitionB: HashSet<V>) {
        if (partitionA.isEmpty() || partitionB.isEmpty()) {
            throw IllegalArgumentException("partitions must be non-empty")
        }
        this.sizeA = 0
        this.sizeB = 0
        this.partitionA = partitionA
        this.partitionB = partitionB
    }

    public override func generateGraph(target: Graph<V, E>, _: ?Map<String, V>): Unit {
        for (_ in 0..sizeA) {
            partitionA.put(target.addVertex().getOrThrow())
        }

        for (_ in 0..sizeB) {
            partitionB.put(target.addVertex().getOrThrow())
        }

        for (u in partitionA) {
            for (v in partitionB) {
                target.addEdge(u, v)
            }
        }
    }
}
