package cjgrapht.alg.tour

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*

public class PalmerHamiltonianCycle<V, E> <: HamiltonianCycleAlgorithmBase<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public func getTour(graph: Graph<V, E>): GraphPath<V, E> {
        if (!GraphTests.hasOreProperty(graph)) {
            throw Exception("Graph does not have Ore property")
        }

        let vertices = graph.vertexSet()
        let n = vertices.size
        let tourTemp = vertices.toArray()

        while (searchAndCloseGap(tourTemp, n, graph)) {
            // repeat until not gap exists anymore
        }

        let tour = Array<V>(n + 1, item: tourTemp[0])
        for (i in 0..n) {
            tour[i] = tourTemp[i]
        }

        return closedVertexListToTour(ArrayList<V>(tour), graph)
    }

    private static func searchAndCloseGap(tour: Array<V>, n: Int64, graph: Graph<V, E>): Bool {
        // search for a gap, i.e.: two consecutive vertices v and vN that are not adjacent in the
        // graph (connected by an edge)

        var v = tour[n - 1] // start with last so "last to first"-connection is checked first
        for (i in 0..n) {
            let vN = tour[i] // vN - the successor of v, i - its index

            // check if we found a gap in our cycle
            if (!graph.containsEdge(v, vN)) {

                // Search for a node 'u' such that the four vertices v, vN, u, and uN are all
                // distinct and that the graph contains edges from v to u and from vN to uN
                // ("a pair of crossing chords from the vertices of the gap to some other pair of
                // consecutive vertices that may or may not be adjacent")

                var u = tour[n - 1] // again, start with last vertex
                for (j in 0..n) {
                    let uN = tour[j] // uN - the successor of u, j - its index

                    let distinct = v != u && vN != u && v != uN; // v != u implies vN != uN 
                    if (distinct && graph.containsEdge(v, u) && graph.containsEdge(vN, uN)) {
                        // found "a pair of crossing chords"
                        reverseInCircle(tour, i, j - 1)
                        return true
                    }
                    u = uN
                }
                throw Exception("Found a gap but no mean to close it")
            }
            v = vN
        }
        return false
    }

    public static func reverseInCircle(array: Array<V>, start: Int64, end: Int64) {
        if (start < end) { // interval to reverse is completely contained in the array bounds
            array[start..=end].reverse()
        } else { // interval to reverse wraps around the array end

            // Happens if the first gap to swap is closer to the "end" than the second gap.
            // Since it is all relative, instead of swapping "over the end" the opposite segment
            // (within the array) is swapped.
            array[end + 1..=start - 1].reverse()
        }
    }
}
