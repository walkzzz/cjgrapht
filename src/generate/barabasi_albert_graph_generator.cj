package cjgrapht.generate

import cjgrapht.*
import cjgrapht.graph.*
import std.collection.*
import std.random.*

public class BarabasiAlbertGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString {
    private let rng: Random
    private let m0: Int
    private let m: Int
    private let n: Int

    public init(m0: Int, m: Int, n: Int) {
        this(m0, m, n, Random())
    }

    public init(m0: Int, m: Int, n: Int, seed: UInt64) {
        this(m0, m, n, Random(seed))
    }

    public BarabasiAlbertGraphGenerator(m0: Int, m: Int, n: Int, rng: Random) {
        if (m0 < 1) {
            throw IllegalArgumentException("invalid initial nodes ( ${m0} < 1 )");
        }
        this.m0 = m0

        if (m <= 0) {
            throw IllegalArgumentException("invalid edges per node ( ${m} <= 0 )");
        }
        if (m > m0) {
            throw IllegalArgumentException("invalid edges per node ( ${m0} > ${m0} )");
        }
        this.m = m

        if (n < m0) {
            throw IllegalArgumentException("total number of nodes must be at least equal to the initial set");
        }
        this.n = n

        this.rng = rng
    }

    public func generateGraph(target: Graph<V, E>, resultMap: ?Map<String, V>): Unit {
        // Create complete graph with m0 nodes
        let oldNodes: Set<V> = HashSet<V>(target.vertexSet())
        let newNodes: Set<V> = HashSet<V>()
        CompleteGraphGenerator<V, E>(m0).generateGraph(target, resultMap)
        target.vertexSet() |> filter {v: V => !oldNodes.contains(v)} |> forEach<V> {v: V => newNodes.put(v)}

        let nodes: ArrayList<V> = ArrayList<V>(n * m)
        nodes.appendAll(newNodes)

        // Augment node list to have node multiplicity equal to min(1,m0-1)
        for (_ in 0..m0 - 2) {
            nodes.appendAll(newNodes)
        }
        
        // Grow network with preferential attachment
        for (i in m0..n) {
            let v: V = target.addVertex().getOrThrow()
            let newEndpoints: ArrayList<V> = ArrayList<V>()
            
            var added: Int = 0
            while (added < m) {
                let u: V = nodes[rng.nextInt64(nodes.size)]
                if (!target.containsEdge(v, u)) {
                    target.addEdge(v, u)
                    added++
                    newEndpoints.append(v)
                    if (i > 1) {
                        newEndpoints.append(u)
                    }
                }
            }
            nodes.appendAll(newEndpoints)
        }
    }
}
