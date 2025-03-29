package cjgrapht.generate

import cjgrapht.*
import cjgrapht.graph.*
import std.collection.*
import std.random.*

public class BarabasiAlbertForestGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString {
    private let rng: Random
    private let t: Int
    private let n: Int

    public init(t: Int, n: Int) {
        this(t, n, Random())
    }

    public init(t: Int, n: Int, seed: UInt64) {
        this(t, n, Random(seed))
    }

    public init(t: Int, n: Int, rng: Random) {
        if (t < 1) {
            throw IllegalArgumentException("invalid number of trees ( ${t} < 1 )")
        }
        this.t = t

        if (n < t) {
            throw IllegalArgumentException("total number of nodes must be at least equal to the number of trees")
        }
        this.n = n
        this.rng = rng
    }

    public func generateGraph(target: Graph<V, E>, resultMap: ?Map<String, V>): Unit {
        GraphTests.requireUndirected(target)

        if (!target.vertexSet().isEmpty()) {
            throw IllegalArgumentException("target graph is not empty")
        }

        let nodes: ArrayList<V> = ArrayList<V>()

        // Add t roots, one for each tree in the forest
        for (_ in 0..t) {
            nodes.append(target.addVertex().getOrThrow())
        }

        // Grow forest with preferential attachment
        for (i in t..n) {
            let v: V = target.addVertex().getOrThrow()
            let u: V = nodes[rng.nextInt64(nodes.size)]

            //assert(!target.containsEdge(v, u))
            if (target.containsEdge(v, u)) {
                throw IllegalArgumentException("Edge already exists between ${v} and ${u}")
            }

            target.addEdge(v, u)

            nodes.append(v)

            if (i > 1) {
                nodes.append(u)
            }
        }
    }
}
