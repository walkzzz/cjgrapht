package cjgrapht.generate

import std.random.*
import std.collection.*
import cjgrapht.graph.*

public class GnpRandomGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString {
    private static const DEFAULT_ALLOW_LOOPS: Bool = false

    private let rng: Random
    private let n: Int
    private let p: Float64
    private let createLoops: Bool

    public init(n: Int, p: Float64) {
        this(n, p, Random(), DEFAULT_ALLOW_LOOPS)
    }

    public init(n: Int, p: Float64, seed: UInt64) {
        this(n, p, Random(seed), DEFAULT_ALLOW_LOOPS)
    }

    public init(n: Int, p: Float64, seed: UInt64, createLoops: Bool) {
        this(n, p, Random(seed), createLoops)
    }

    public GnpRandomGraphGenerator(n: Int, p: Float64, rng: Random, createLoops: Bool) {
        if (n < 0) {
            throw IllegalArgumentException("number of vertices must be non-negative")
        }
        this.n = n
        if (p < 0.0 || p > 1.0) {
            throw IllegalArgumentException("not valid probability of edge existence")
        }
        this.p = p
        this.rng = rng
        this.createLoops = createLoops
    }

    public func generateGraph(target: Graph<V, E>, resultMap: ?Map<String, V>): Unit {
        if (n == 0) {
            return
        }

        if (createLoops && !target.getType().isAllowingSelfLoops()) {
            throw IllegalArgumentException("Provided graph does not support self-loops")
        }

        let previousVertexSetSize: Int = target.vertexSet().size
        let vertices: ArrayList<V> = ArrayList<V>(n)

        for (i in 0..n) {
            vertices.append(target.addVertex().getOrThrow())
        }

        if (target.vertexSet().size != previousVertexSetSize + n) {
            throw IllegalArgumentException("Vertex factory did not produce ${n} distinct vertices.")
        }

        let isDirected: Bool = target.getType().isDirected()

        for (i in 0..n) {
            for (j in i..n) {
                if (i == j) {
                    if (!createLoops) {
                        continue
                    }
                }

                var s: ?V = None
                var t: ?V = None

                if (rng.nextFloat64() < p) {
                    s = vertices.get(i)
                    t = vertices.get(j)
                    target.addEdge(s.getOrThrow(), t.getOrThrow())
                }

                if (isDirected) {
                    if (rng.nextFloat64() < p) {
                        if (s.isNone()) {
                            s = vertices.get(i)
                            t = vertices.get(j)
                        }
                        target.addEdge(t.getOrThrow(), s.getOrThrow())
                    }
                }
            }
        }
    }
}
