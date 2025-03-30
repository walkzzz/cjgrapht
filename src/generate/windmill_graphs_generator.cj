package cjgrapht.generate

import cjgrapht.graph.*
import std.collection.*

/*
*WINDMILL and DUTCHWINDMILL Modes for the Constructor
*/
public enum WindmillGraphMode {
    | WINDMILL | DUTCHWINDMILL
}

public class WindmillGraphsGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString {
    private let mode: WindmillGraphMode
    private let m: Int
    private let n: Int

    public WindmillGraphsGenerator(mode: WindmillGraphMode, m: Int, n: Int) {
        if (m < 2) {
            throw IllegalArgumentException("m must be larger or equal than 2")
        }
        if (n < 3) {
            throw IllegalArgumentException("n must be larger or equal than 3")
        }
        this.mode = mode
        this.m = m
        this.n = n
    }

    public func generateGraph(target: Graph<V, E>, _: ?Map<String, V>): Unit {
        let center: V = target.addVertex().getOrThrow()
        let sub = ArrayList<V>(n)
        match (mode) {
            case WindmillGraphMode.DUTCHWINDMILL => for (_ in 0..m) { // Generate Dutch windmill graph ; m copies of cycle graph Cn
                sub.clear()
                sub.append(center)
                for (_ in (1..n)) {
                    sub.append(target.addVertex().getOrThrow())
                }
                for (i in (0..sub.size)) {
                    target.addEdge(sub[i], sub[(i + 1) % n])
                }
            }
            case WindmillGraphMode.WINDMILL => for (_ in 0..m) { // Generate windmill graph ; m copies of complete graph Kn
                sub.clear()
                sub.append(center)
                for (_ in (1..n)) {
                    sub.append(target.addVertex().getOrThrow())
                }
                for (i in (0..sub.size - 1)) {
                    for (j in i + 1..sub.size) {
                        target.addEdge(sub[i], sub[j])
                    }
                }
            }
        }
    }
}
