package cjgrapht.generate

import cjgrapht.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.math.*
import std.random.*

public class KleinbergSmallWorldGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString {
    private let rng: Random
    private let n: Int
    private let p: Int
    private let q: Int
    private let r: Int

    public init(n: Int, p: Int, q: Int, r: Int) {
        this(n, p, q, r, Random())
    }

    public init(n: Int, p: Int, q: Int, r: Int, seed: UInt64) {
        this(n, p, q, r, Random(seed))
    }

    public KleinbergSmallWorldGraphGenerator(n: Int, p: Int, q: Int, r: Int, rng: Random) {
        if (n < 1) {
            throw IllegalArgumentException("parameter n must be positive")
        }
        this.n = n

        if (p < 1) {
            throw IllegalArgumentException("parameter p must be positive")
        }
        if (p > 2 * n - 2) {
            throw IllegalArgumentException("lattice distance too large")
        }
        this.p = p

        if (q < 0) {
            throw IllegalArgumentException("parameter q must be non-negative")
        }
        this.q = q

        if (r < 0) {
            throw IllegalArgumentException("parameter r must be non-negative")
        }
        this.r = r

        this.rng = rng
    }

    public func generateGraph(target: Graph<V, E>, _: ?Map<String, V>): Unit {
        if (n == 0) {
            return
        } else if (n == 1) {
            target.addVertex()
            return
        }

        GraphTests.requireDirectedOrUndirected(target)
        let isDirected: Bool = target.getType().isDirected()

        let nodes: ArrayList<V> = ArrayList<V>(n * n)
        for (_ in 0..n * n) {
            nodes.append(target.addVertex().getOrThrow())
        }

        // Add local-contacts
        for (i in 0..n) {
            for (j in 0..n) {
                let vi: Int = i * n + j
                let v: V = nodes[vi]

                // lookup neighborhood
                for (di in -p..=p) {
                    for (dj in -p..=p) {
                        let t: Int = (i + di) * n + (j + dj)
                        if (t < 0 || t == vi || t >= n * n) {
                            continue
                        }

                        if (abs(di) + abs(dj) <= p && (isDirected || t > i * n + j)) {
                            target.addEdge(v, nodes[t])
                        }
                    }
                }
            }
        }

        // Add long-range contacts
        let p = Array<Float64>(n * n, item: 0.0)
        for (i in 0..n) {
            for (j in 0..n) {
                let v: V = nodes[i * n + j]

                // Create inverse r power distribution
                var sum: Float64 = 0.0
                for (oi in 0..n) {
                    for (oj in 0..n) {
                        if (oi != i || oj != j) {
                            let weight: Float64 = pow(Float64(abs(i - oi) + abs(j - oj)), r)
                            p[oi * n + oj] = weight
                            sum += weight
                        }
                    }
                }

                p[i * n + j] = 0.0
                for (k in 0..n * n) {
                    p[k] /= sum
                }

                // Sample from distribution and add long-range edges
                let sampler = AliasMethodSampler(p, rng)
                for (_ in 0..q) {
                    let u: V = nodes[sampler.next()]
                    if (!(u == v) && !target.containsEdge(v, u)) {
                        target.addEdge(v, u)
                    }
                }
            }
        }
    }
}
