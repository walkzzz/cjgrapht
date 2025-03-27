package cjgrapht.generate

import bandaid.collection.array_list.*
import bandaid.collection.map.*
import cjgrapht.graph.*
import cjgrapht.util.*
import cjgrapht.util.array.*
import std.collection.*
import std.random.*
import std.sort.*

public class RandomRegularGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> &ToString {
    private let n: Int
    private let d: Int
    private let rng: Random

    public init(n: Int, d: Int) {
        this(n, d, Random())
    }

    public init(n: Int, d: Int, seed: UInt64) {
        this(n, d, Random(seed))
    }

    public RandomRegularGraphGenerator(n: Int, d: Int, rng: Random) {
        if (n < 0) {
            throw IllegalArgumentException("number of nodes must be non-negative")
        }
        if (d < 0) {
            throw IllegalArgumentException("degree of nodes must be non-negative")
        }
        if (d > n) {
            throw IllegalArgumentException("degree of nodes must be smaller than or equal to number of nodes")
        }
        if ((n * d) % 2 != 0) {
            throw IllegalArgumentException("value 'n * d' must be even")
        }
        this.n = n
        this.d = d
        this.rng = rng
    }

    public func generateGraph(target: Graph<V, E>, _: ?Map<String, V>): Unit {
        if (!target.getType().isUndirected()) {
            throw IllegalArgumentException("target graph must be undirected")
        }

        if (target.getType().isSimple()) {
            if (n == 0 || d == 0) {
                EmptyGraphGenerator<V, E>(n).generateGraph(target, None)
            } else if (d == n) {
                throw IllegalArgumentException("target graph must be simple if 'n == d'")
            } else if (d == n - 1) {
                CompleteGraphGenerator<V, E>(n).generateGraph(target, None)
            } else {
                generateSimpleRegularGraph(target)
            }
        } else {
            generateNonSimpleRegularGraph(target)
        }
    }

    public func suitable(edges: Set<IsomorphicPair<V>>, potentialEdges: Map<V, Int>): Bool {
        if (potentialEdges.isEmpty()) {
            return true
        }

        let keys: Array<V> = potentialEdges.keys().toArray()
        let sortedkeys = mergeSortWithToString(keys)

        for (i in 0..sortedkeys.size) {
            let s2: V = sortedkeys[i]
            for (j in 0..i) {
                let s1: V = sortedkeys[j]
                let e: IsomorphicPair<V> = IsomorphicPair(s1, s2)
                if (!edges.contains(e)) {
                    return true
                }
            }
        }

        return false
    }

    public func generateSimpleRegularGraph(target: Graph<V, E>): Unit {
        let vertices: ArrayList<V> = ArrayList<V>(n)
        let vertexToIndex: HashMap<V, Int> = HashMap<V, Int>()
        for (i in 0..n) {
            let vertex: V = target.addVertex().getOrThrow()
            vertices.append(vertex)
            vertexToIndex[vertex] = i
        }

        let edges: Set<IsomorphicPair<V>> = HashSet<IsomorphicPair<V>>(n * d)
        do {
            let stubs: ArrayList<V> = ArrayList<V>(n * d)
            for (v in vertices) {
                for (_ in 0..d) {
                    stubs.append(v)
                }
            }

            while (!stubs.isEmpty()) {
                let potentialEdges: HashMap<V, Int> = HashMap<V, Int>()
                shuffle(stubs, rng)

                for (i in 0..(stubs.size - 1) : 2) {
                    let v1: V = stubs.get(i).getOrThrow()
                    let v2: V = stubs.get(i + 1).getOrThrow()
                    let index1: Int = vertexToIndex[v1]
                    let index2: Int = vertexToIndex[v2]
                    
                    let s1: V
                    let s2: V
                    if (index1 < index2) {
                        s1 = v1
                        s2 = v2
                    } else {
                        s1 = v2
                        s2 = v1
                    }

                    let edge: IsomorphicPair<V> = IsomorphicPair(s1, s2)
                    if (s1 != s2 && !edges.contains(edge)) {
                        edges.put(edge)
                    } else {
                        potentialEdges[s1] =  getOrDefault(potentialEdges, s1, 0) + 1
                        potentialEdges[s2] =  getOrDefault(potentialEdges, s2, 0) + 1
                    }
                }

                if (!suitable(edges, potentialEdges)) {
                    edges.clear()
                    break
                }

                stubs.clear()
                for (node in potentialEdges.keys()) {
                    let potential: Int = potentialEdges[node]
                    for (_ in 0..potential) {
                        stubs.append(node)
                    }
                }
            }
        } while (edges.isEmpty())

        let i = edges.iterator()
        while (let Some(edge) <- i.next()) {
            target.addEdge(edge.first, edge.second)
        }
    }

    public func generateNonSimpleRegularGraph(target: Graph<V, E>): Unit {
        let vertices: ArrayList<V> = ArrayList(n * d)
        for (i in 0..n) {
            let vertex: V = target.addVertex().getOrThrow()
            for (j in 0..d) {
                vertices.append(vertex)
            }
        }

        shuffle(vertices, rng)
        for (i in 0..(n * d) / 2) {
            let u: V = vertices.get(2 * i).getOrThrow()
            let v: V = vertices.get(2 * i + 1).getOrThrow()
            target.addEdge(u, v)
        }
    }
}