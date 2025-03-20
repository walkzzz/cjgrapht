package cjgrapht.alg.color

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*
import std.sort.*

public class SmallestDegreeLastColoring<V, E> <: GreedyColoring<V, E> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString & Hashable {
    public SmallestDegreeLastColoring(graph: Graph<V, E>) {
        super(graph)
    }

    public override func getVertexOrdering(): Iterable<V> {
        let n: Int = graph.vertexSet().size
        var maxDegree: Int = 0

        let degree: Map<V, Int> = HashMap<V, Int>(Int64(Float64(n) / 0.75f64 + 1.0f64))
        for (v in graph.vertexSet()) {
            var d: Int = graph.edgesOf(v).size
            degree[v] = d
            if (d > maxDegree) {
                maxDegree = d
            }
        }

        let bukets: ArrayList<HashSet<V>> = ArrayList<HashSet<V>>(maxDegree + 1, {_ => HashSet<V>()})

        for (v in graph.vertexSet()) {
            bukets[degree[v]].put(v)
        }

        let order: LinkedList<V> = LinkedList<V>()
        var i = 0
        while (i <= maxDegree) {
            while (bukets[i].size > 0) {
                let v: V = bukets[i].iterator().next().getOrThrow()
                bukets[i].remove(v)
                order.prepend(v)
                degree.remove(v)

                for (e in graph.edgesOf(v)) {
                    let u: V = Graphs.getOppositeVertex(graph, e, v)
                    if (v == u) {
                        throw IllegalArgumentException(SELF_LOOPS_NOT_ALLOWED)
                    }

                    var d: Int
                    if (degree.contains(u)) {
                        d = degree[u]
                    } else {
                        continue;
                    }

                    if (d > 0) {
                        bukets[d].remove(u)
                        d--
                        degree[u] = d
                        bukets[d].put(u)
                        if (d < i) {
                            i = d
                        }
                    }
                }
            }
            i++
        }
        return order
    }
}
