package cjgrapht.generate

import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.random.*

public class PlantedPartitionGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString {
    private static const DEFAULT_ALLOW_SELFLOOPS: Bool = false

    private let rng: Random
    private let l: Int
    private let k: Int
    private let p: Float64
    private let q: Float64
    private let selfLoops: Bool
    private var fired: Bool
    private let communities: ArrayList<HashSet<V>>

    public init(l: Int, k: Int, p: Float64, q: Float64) {
        this(l, k, p, q, Random(), DEFAULT_ALLOW_SELFLOOPS)
    }

    public init(l: Int, k: Int, p: Float64, q: Float64, selfLoops: Bool) {
        this(l, k, p, q, Random(), selfLoops)
    }

    public init(l: Int, k: Int, p: Float64, q: Float64, seed: UInt64) {
        this(l, k, p, q, Random(seed), DEFAULT_ALLOW_SELFLOOPS)
    }

    public init(l: Int, k: Int, p: Float64, q: Float64, seed: UInt64, selfLoops: Bool) {
        this(l, k, p, q, Random(seed), selfLoops)
    }

    public PlantedPartitionGraphGenerator(l: Int, k: Int, p: Float64, q: Float64, rng: Random, selfLoops: Bool) {
        if (l < 0) {
            throw IllegalArgumentException("number of groups must be non-negative")
        }
        if (k < 0) {
            throw IllegalArgumentException("number of nodes in each group must be non-negative")
        }
        if (p < 0.0 || p > 1.0) {
            throw IllegalArgumentException("invalid probability p")
        }
        if (q < 0.0 || q > 1.0) {
            throw IllegalArgumentException("invalid probability q")
        }
        this.l = l
        this.k = k
        this.p = p
        this.q = q
        this.rng = rng
        this.selfLoops = selfLoops
        this.fired = false
        communities = ArrayList<HashSet<V>>(l)
    }

    public func generateGraph(target: Graph<V, E>, _: ?Map<String, V>): Unit {
        if (fired) {
            throw IllegalStateException("generateGraph() can be only called once")
        }
        this.fired = true

        for (_ in 0..l) {
            communities.append(CollectionUtil.newHashSetWithExpectedSize(k))
        }

        // empty graph case
        if (l == 0 || k == 0) {
            return
        }

        let n: Int = k * l
        let vertices: ArrayList<V> = ArrayList<V>(n)
        for (i in 0..n) {
            let vertex: V = target.addVertex().getOrThrow()
            vertices.append(vertex)

            let lv: Int = i / k
            communities[lv].put(vertex)
        }

        // add self loops
        if (selfLoops) {
            if (target.getType().isAllowingSelfLoops()) {
                for (v in vertices) {
                    if (rng.nextFloat64() < p) {
                        target.addEdge(v, v)
                    }
                }
            } else {
                throw IllegalArgumentException("target graph must allow self-loops")
            }
        }

        // undirected edges
        if (target.getType().isUndirected()) {
            for (i in 0..n) {
                let li: Int = i / k
                for (j in (i + 1)..n) {
                    let lj: Int = j / k

                    // edge within partition
                    if (li == lj) {
                        if (rng.nextFloat64() < p) {
                            target.addEdge(vertices[i], vertices[j])
                        }
                    }
                    // edge between partitions
                    else {
                        if (rng.nextFloat64() < q) {
                            target.addEdge(vertices[i], vertices[j])
                        }
                    }
                }
            }
        }
        // directed edges
        else {
            for (i in 0..n) {
                let li: Int = i / k
                for (j in (i + 1)..n) {
                    let lj: Int = j / k

                    // edge within partition
                    if (li == lj) {
                        if (rng.nextFloat64() < p) {
                            target.addEdge(vertices[i], vertices[j])
                        }
                        if (rng.nextFloat64() < p) {
                            target.addEdge(vertices[j], vertices[i])
                        }
                    }
                    // edge between partitions
                    else {
                        if (rng.nextFloat64() < q) {
                            target.addEdge(vertices[i], vertices[j])
                        }
                        if (rng.nextFloat64() < q) {
                            target.addEdge(vertices[j], vertices[i])
                        }
                    }
                }
            }
        }
    }

    public func getCommunities(): ArrayList<HashSet<V>> {
        if (communities.isEmpty()) {
            throw IllegalStateException("must generate graph before getting community structure")
        }
        return communities
    }
}
