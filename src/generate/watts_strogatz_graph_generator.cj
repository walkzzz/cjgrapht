package cjgrapht.generate

import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.random.*

public class WattsStrogatzGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString {
    private static const DEFAULT_ADD_INSTEAD_OF_REWIRE: Bool = false

    private let rng: Random
    private let n: Int
    private let k: Int
    private let p: Float64
    private let addInsteadOfRewire: Bool

    public init(n: Int, k: Int, p: Float64) {
        this(n, k, p, DEFAULT_ADD_INSTEAD_OF_REWIRE, Random())
    }

    public init(n: Int, k: Int, p: Float64, seed: UInt64) {
        this(n, k, p, DEFAULT_ADD_INSTEAD_OF_REWIRE, Random(seed))
    }

    public WattsStrogatzGraphGenerator(n: Int, k: Int, p: Float64, addInsteadOfRewire: Bool, rng: Random) {
        if (n < 3) {
            throw IllegalArgumentException("number of vertices must be at least 3")
        }
        this.n = n

        if (k < 1) {
            throw IllegalArgumentException("number of k-nearest neighbors must be positive")
        }
        if (k % 2 == 1) {
            throw IllegalArgumentException("number of k-nearest neighbors must be even")
        }
        if (k > n - 2 + (n % 2)) {
            throw IllegalArgumentException("invalid k-nearest neighbors")
        }
        this.k = k

        if (p < 0.0 || p > 1.0) {
            throw IllegalArgumentException("invalid probability")
        }
        this.p = p

        this.rng = rng
        this.addInsteadOfRewire = addInsteadOfRewire
    }

    public func generateGraph(target: Graph<V, E>, _: ?Map<String, V>): Unit {
        // special cases
        if (n == 0) {
            return
        } else if (n == 1) {
            target.addVertex()
            return
        }

        // create ring lattice
        let ring: ArrayList<V> = ArrayList<V>(n)
        let adj: Map<V, ArrayList<E>> = CollectionUtil.newHashMapWithExpectedSize(n)

        for (_ in 0..n) {
            let v: V = target.addVertex().getOrThrow()
            ring.append(v)
            adj[v] = ArrayList<E>(k)
        }

        for (i in 0..n) {
            let vi: V = ring[i]
            let viAdj: ArrayList<E> = adj[vi]

            for (j in 1..=(k / 2)) {
                viAdj.append(target.addEdge(vi, ring[(i + j) % n]).getOrThrow())
            }
        }

        // re-wire edges
        for (r in 0..(k / 2)) {
            for (i in 0..n) {
                if (rng.nextFloat64() < p) {
                    let v: V = ring[i]
                    let e: E = adj[v][r]
                    let other: V = ring[rng.nextInt64(n)]
                    if (other != v && !target.containsEdge(v, other)) {
                        if (!addInsteadOfRewire) {
                            target.removeEdge(e)
                        }
                        target.addEdge(v, other)
                    }
                }
            }
        }
    }
}
