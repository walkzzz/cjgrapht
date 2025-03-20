package cjgrapht.alg.matching

import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*

public class DynamicProgrammingPathSolver {
    private static const WORK_ARRAY_INITIAL_SIZE: Int64 = 256

    private var a = Array<Float64>(WORK_ARRAY_INITIAL_SIZE, item: 0.0)

    private let comparator: ToleranceDoubleComparator

    public DynamicProgrammingPathSolver(comparator: ToleranceDoubleComparator) {
        this.comparator = comparator
    }

    public func getMaximumWeightMatching<V, E>(g: Graph<V, E>, path: LinkedList<E>): (Float64, HashSet<E>) where E <: Equatable<E> & Hashable & ToString,
        V <: Equatable<V> & Hashable & ToString {
        let pathLength = path.size

        // special cases
        if (pathLength == 0) {
            return (0.0, HashSet<E>())
        } else if (pathLength == 1) {
            let e = path.first.getOrThrow()
            let eWeight = g.getEdgeWeight(e)
            if (comparator.compare(eWeight, 0.0) > 0) {
                return (eWeight, HashSet<E>([e]))
            } else {
                return (0.0, HashSet<E>())
            }
        }

        // make sure work array has enough space
        if (a.size < pathLength + 1) {
            a = Array<Float64>(pathLength + 1, item: 0.0)
        }

        // first pass to find solution
        var it = path.iterator()
        var e = it.next()
        var eWeight = g.getEdgeWeight(e.getOrThrow())
        a[0] = 0.0
        a[1] = (if (comparator.compare(eWeight, 0.0) > 0) {
            eWeight
        } else {
            0.0 
        })
        for (i in 2..=pathLength) {
            e = it.next()
            eWeight = g.getEdgeWeight(e.getOrThrow())
            if (comparator.compare(a[i - 1], a[i - 2] + eWeight) > 0) {
                a[i] = a[i - 1]
            } else {
                a[i] = a[i - 2] + eWeight
            }
        }

        // reverse second pass to build solution
        let matching = HashSet<E>()
        path.reverse()
        it = path.iterator()
        var i = pathLength
        while (i >= 1) {
            e = it.next()
            if (comparator.compare(a[i], a[i - 1]) > 0) {
                matching.put(e.getOrThrow())
                // skip next edge
                if (i > 1) {
                    e = it.next()
                }
                i--
            }
            i--
        }

        // return solution
        return (a[pathLength], matching)
    }
}
