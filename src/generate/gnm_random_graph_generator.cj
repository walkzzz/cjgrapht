package cjgrapht.generate

import cjgrapht.graph.*
import std.collection.*
import std.random.*
import std.math.*

public class GnmRandomGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString {
    private static const DEFAULT_ALLOW_LOOPS: Bool = false
    private static const DEFAULT_ALLOW_MULTIPLE_EDGES: Bool = false

    private let rng: Random
    private let n: Int
    private let m: Int
    private let loops: Bool
    private let multipleEdges: Bool

    public init(n: Int, m: Int) {
        this(n, m, Random(), DEFAULT_ALLOW_LOOPS, DEFAULT_ALLOW_MULTIPLE_EDGES)
    }

    public init(n: Int, m: Int, seed: UInt64) {
        this(n, m, Random(seed), DEFAULT_ALLOW_LOOPS, DEFAULT_ALLOW_MULTIPLE_EDGES)
    }

    public init(n: Int, m: Int, seed: UInt64, loops: Bool, multipleEdges: Bool) {
        this(n, m, Random(seed), loops, multipleEdges)
    }

    public GnmRandomGraphGenerator(n: Int, m: Int, rng: Random, loops: Bool, multipleEdges: Bool) {
        if (n < 0) {
            throw IllegalArgumentException("number of vertices must be non-negative")
        }
        this.n = n
        if (m < 0) {
            throw IllegalArgumentException("number of edges must be non-negative")
        }
        this.m = m
        this.rng = rng
        this.loops = loops
        this.multipleEdges = multipleEdges
    }

    public func generateGraph(target: Graph<V, E>, _: ?Map<String, V>): Unit {
        if (n == 0) {
            return
        }

        if (loops && !target.getType().isAllowingSelfLoops()) {
            throw IllegalArgumentException("Provided graph does not support self-loops")
        }

        if (multipleEdges && !target.getType().isAllowingMultipleEdges()) {
            throw IllegalArgumentException("Provided graph does not support multiple edges between the same vertices")
        }

        // compute maximum allowed edges
        if (m > computeMaximumAllowedEdges(n, target.getType().isDirected(), loops, multipleEdges)) {
            throw IllegalArgumentException(
                "number of edges is not valid for the graph type \n" +
                    "-> invalid number of edges=${m}, number of vertices=${n}")
        }

        let vertices: ArrayList<V> = ArrayList<V>(n)
        let previousVertexSetSize: Int = target.vertexSet().size

        for (_ in 0..n) {
            vertices.append(target.addVertex().getOrThrow())
        }

        if (target.vertexSet().size != previousVertexSetSize + n) {
            throw IllegalArgumentException("Vertex factory did not produce ${n} distinct vertices.")
        }

        // create edges
        var edgesCounter = 0
        while (edgesCounter < m) {
            let sIndex = rng.nextInt64(n)
            let tIndex = rng.nextInt64(n)

            var s: V
            var t: V
            var addEdge: Bool = false
            if (sIndex == tIndex) {
                if (loops) {
                    addEdge = true
                }
            } else {
                if (multipleEdges) {
                    addEdge = true
                } else {
                    s = vertices[sIndex]
                    t = vertices[tIndex]
                    if (!target.containsEdge(s, t)) {
                        addEdge = true
                    }
                }
            }

            if (addEdge) {
                try {
                    s = vertices[sIndex]
                    t = vertices[tIndex]

                    let resultEdge = target.addEdge(s, t)
                    if (resultEdge.isSome()) {
                        edgesCounter++;
                    }
                } catch (e: IllegalArgumentException) {
                    // do nothing
                }
            }
        }
    }

    public static func computeMaximumAllowedEdges(n: Int, isDirected: Bool, createLoops: Bool, createMultipleEdges: Bool): Int {
        if (n == 0) {
            return 0;
        }

        var maxAllowedEdges = 0;
        try {
            if (isDirected) {
                maxAllowedEdges = n * (n - 1)
            } else {
                maxAllowedEdges = match (n % 2 == 0) {
                    case true => (n / 2) * (n - 1)
                    case false => n * ((n - 1) / 2)
                }
            }

            if (createLoops) {
                if (createMultipleEdges) {
                    return Int64.Max;
                } else {
                    maxAllowedEdges = match (isDirected) {
                        case true => maxAllowedEdges + 2 * n
                        case false => maxAllowedEdges + n
                    }
                }
            } else {
                if (createMultipleEdges && n > 1) {
                    return Int64.Max;
                }
            }
        } catch (e: ArithmeticException) {
            return Int64.Max;
        }

        return maxAllowedEdges;
    }
}
