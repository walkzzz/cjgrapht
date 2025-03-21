package cjgrapht.alg.cycle

import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.random.*

public abstract class Cycles<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public static func simpleCycleToGraphPath(graph: Graph<V, E>, cycle: ArrayList<E>): GraphPath<V, E> {
        // index
        let firstEdge = HashMap<V, E>()
        let secondEdge = HashMap<V, E>()
        for (e in cycle) {
            let s: V = graph.getEdgeSource(e)

            if (!firstEdge.contains(s)) {
                firstEdge.put(s, e)
            } else {
                if (!secondEdge.contains(s)) {
                    secondEdge.put(s, e)
                } else {
                    throw IllegalArgumentException("Not a simple cycle")
                }
            }

            let t: V = graph.getEdgeTarget(e)

            if (!firstEdge.contains(t)) {
                firstEdge.put(t, e)
            } else {
                if (!secondEdge.contains(t)) {
                    secondEdge.put(t, e)
                } else {
                    throw IllegalArgumentException("Not a simple cycle")
                }
            }
        }

        // traverse
        let edges: ArrayList<E> = ArrayList<E>()
        var weight: Float64 = 0.0
        let random: Random = Random()
        var e: E = cycle.get(random.nextInt64(cycle.size)).getOrThrow()
        edges.append(e)
        weight += graph.getEdgeWeight(e)
        let start: V = graph.getEdgeSource(e)

        var cur: V = Graphs.getOppositeVertex(graph, e, start)
        while (!(cur == start)) {
            if (let Some(fe) <- firstEdge.get(cur)) {
                if (let Some(se) <- secondEdge.get(cur)) {
                    if (fe == e) {
                        e = se
                    } else if (se == e) {
                        e = fe
                    } else {
                        throw IllegalArgumentException("Not a simple cycle");
                    }
                }
            }

            edges.append(e);
            weight += graph.getEdgeWeight(e)
            cur = Graphs.getOppositeVertex(graph, e, cur)
        }

        // return result
        return GraphWalk<V, E>(graph, start, start, edges, weight);
    }
}
