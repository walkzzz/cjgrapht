package cjgrapht.generate

import cjgrapht.graph.*
import std.collection.*
import std.random.*

public class LinearizedChordDiagramGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString {
    private let rng: Random
    private let m: Int
    private let n: Int

    public init(n: Int, m: Int) {
        this(n, m, Random())
    }

    public init(n: Int, m: Int, seed: UInt64) {
        this(n, m, Random(seed))
    }

    public LinearizedChordDiagramGraphGenerator(n: Int, m: Int, rng: Random) {
        if (n <= 0) {
            throw IllegalArgumentException("invalid number of nodes: must be positive")
        }
        this.n = n

        if (m <= 0) {
            throw IllegalArgumentException("invalid edges per node ( ${m} <= 0")
        }
        this.m = m

        this.rng = rng
    }

    public func generateGraph(target: Graph<V, E>, _: ?Map<String, V>): Unit {
        let nodes: ArrayList<V> = ArrayList<V>(2 * n * m)

        for (_ in 0..n) {
            let vt: V = target.addVertex().getOrThrow()

            for (_ in 0..m) {
                nodes.append(vt)

                let vs: V = nodes[rng.nextInt64(nodes.size)]
                if ((target.addEdge(vt, vs)).isNone()) {
                    throw IllegalArgumentException("Graph does not permit parallel-edges.")
                }

                nodes.append(vs)
            }
        }
    }
}
