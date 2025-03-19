package cjgrapht.alg.color

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*
import std.sort.*

public class LargestDegreeFirstColoring<V, E> <: GreedyColoring<V, E> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString & Hashable {
    public LargestDegreeFirstColoring(graph: Graph<V, E>) {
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

        let nodes: ArrayList<V>
        
        // 根据最大度选择是否用桶排
        if (maxDegree > 3 * n) {
            nodes = ArrayList<V>(graph.vertexSet())
            nodes.sortBy(stable: true) {
                u: V, v: V =>
                if (degree[u] < degree[v]) {
                    return Ordering.GT
                }
                if (degree[u] > degree[v]) {
                    return Ordering.LT
                }
                return Ordering.EQ
            }
        } else {
            nodes = ArrayList<V>(n)

            let bukets: ArrayList<HashSet<V>> = ArrayList<HashSet<V>>(maxDegree + 1, { _ => HashSet<V>()})

            for (v in graph.vertexSet()) {
                bukets[degree[v]].put(v)
            }

            for (i in maxDegree..=0 : -1) {
                nodes.appendAll(bukets[i])
            }
        }

        return nodes
    }
}
