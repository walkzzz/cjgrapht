package cjgrapht.alg.interfaces

import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*

public class PatonCycleBase<V, E> <: CycleBasisAlgorithm<V, E> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString & Hashable {
    private let graph: Graph<V, E>

    public PatonCycleBase(graph: Graph<V, E>) {
        this.graph = GraphTests.requireUndirected(graph)
    }

    public func getCycleBasis(): CycleBasis<V, E> {
        GraphTests.requireUndirected(graph)
        if (GraphTests.hasMultipleEdges(graph)) {
            throw IllegalArgumentException("Graphs with multiple edges not supported")
        }

        let used = HashMap<V, Map<V, E>>()
        let parent = HashMap<V, E>()
        let stack = ArrayList<V>()
        let cycles: HashSet<HashArrayList<E>> = HashSet<HashArrayList<E>>()
        
        var totalLength = 0
        var totalWeight = 0.0
        for (root in graph.vertexSet()) {
            // Loop over the connected
            // components of the graph.
            if (parent.contains(root)) {
                continue
            }

            // Free some memory in case of
            // multiple connected components.
            used.clear()

            // Prepare to walk the spanning tree.
            parent[root] = unsafe {zeroValue<E>()}
            used[root] = HashMap<V, E>()
            stack.append(root)

            // Do the walk. It is a BFS with
            // a LIFO instead of the usual
            // FIFO. Thus it is easier to
            // find the cycles in the tree.
            while (!stack.isEmpty()) {
                let current = stack.remove(stack.size - 1)
                let currentUsed = used[current]
                for (e in graph.edgesOf(current)) {
                    let neighbor = Graphs.getOppositeVertex(graph, e, current)
                    if (!used.contains(neighbor)) {
                        parent[neighbor] = e
                        var neighbourUsed = HashMap<V, E>()
                        neighbourUsed[current] = e
                        used[neighbor] = neighbourUsed
                        stack.append(neighbor)
                    } else if (neighbor == current) {
                        // found a self loop
                        let cycle = ArrayList<E>()
                        cycle.append(e)
                        totalWeight += graph.getEdgeWeight(e)
                        totalLength += cycle.size
                        let HashCycle = HashArrayList<E>(cycle)
                        cycles.put(HashCycle)
                    } else if (!currentUsed.contains(neighbor)) {
                        // found a cycle
                        let neighborUsed = used[neighbor]

                        var weight = 0.0
                        let cycle = ArrayList<E>()

                        cycle.append(e)
                        weight += graph.getEdgeWeight(e)

                        var v = current
                        while (!neighborUsed.contains(v)) {
                            let p = parent[v]
                            cycle.append(p)
                            weight += graph.getEdgeWeight(p)
                            v = Graphs.getOppositeVertex(graph, p, v)
                        }
                        let a = neighborUsed[v]
                        cycle.append(a)
                        weight += graph.getEdgeWeight(a)

                        neighborUsed[current] = e

                        let HashCycle = HashArrayList<E>(cycle)
                        cycles.put(HashCycle)
                        totalLength += cycle.size
                        totalWeight += weight
                    }
                }
            }
        }
        let newCycleBasiaImpl = CycleBasisImpl(graph, cycles, totalLength, totalWeight)
        return newCycleBasiaImpl
    }
}
