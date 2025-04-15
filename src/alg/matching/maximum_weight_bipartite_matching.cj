package cjgrapht.alg.matching

import cjgrapht.alg.*
import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*
import std.math.numeric.*

public class MaximumWeightBipartiteMatching<V, E> <: MatchingAlgorithm<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private var pot: Map<V, Decimal>
    private var matchedEdge: Map<V, E>
    private var heap: HashMap<Decimal, V>
    private var nodeInHeap: HashMap<V, HashMap<Decimal, V>>
    private var pred: Map<V, ?E>
    private var dist: Map<V, Decimal>
    private var matching: Set<E>
    private var matchingWeight: Decimal

    public init(graph: Graph<V, E>, partition1: Set<V>, partition2: Set<V>) {
        this(graph, partition1, partition2, {_ => HashMap<Decimal, V>()}, {_ => Ordering.EQ})
    }

    public MaximumWeightBipartiteMatching(
        private let graph: Graph<V, E>,
        private let partition1: Set<V>,
        private let partition2: Set<V>,
        private let heapSupplier: ((Decimal) -> Ordering) -> HashMap<Decimal, V>,
        private let comparator: (Decimal) -> Ordering
    ) {
        this.pot = HashMap<V, Decimal>()
        this.matchedEdge = HashMap<V, E>()
        this.heap = heapSupplier(comparator)
        this.nodeInHeap = HashMap<V, HashMap<Decimal, V>>()
        this.pred = HashMap<V, ?E>()
        this.dist = HashMap<V, Decimal>()
        this.matching = HashSet<E>()
        this.matchingWeight = Decimal(0)
    }

    public func getMatching(): Matching<V, E> {
        if (!GraphTests.isSimple(graph)) {
            throw IllegalArgumentException("Only simple graphs supported")
        }
        if (!AlgorithmTests.isBipartitePartition(graph, partition1, partition2)) {
            throw IllegalArgumentException("Graph partition is not bipartite")
        }

        matching = HashSet<E>()
        matchingWeight = Decimal(0)
        if (graph.edgeSet().isEmpty()) {
            return MatchingImpl<V, E>(graph, matching, matchingWeight.toFloat64());
        }

        pot = HashMap<V, Decimal>()
        dist = HashMap<V, Decimal>()
        matchedEdge = HashMap<V, E>()
        heap = heapSupplier(comparator)
        nodeInHeap = HashMap<V, HashMap<Decimal, V>>()
        pred = HashMap<V, ?E>()
        graph.vertexSet() |> forEach { v =>
            pot.put(v, Decimal(0))
            pred.put(v, None)
            dist.put(v, Decimal(0))
        }

        simpleHeuristic()

        for (v in partition1) {
            if (!matchedEdge.contains(v)) {
                augment(v)
            }
        }
        return MatchingImpl<V, E>(graph, matching, matchingWeight.toFloat64())
    }

    public func getPotentials(): Map<V, Decimal> {
        return pot
    }
    public func getMatchingWeight(): Decimal {
        return matchingWeight
    }

    private func augment(a: V): Unit {
        dist.put(a, Decimal(0))
        var bestInA: V = a
        var minA: Decimal = pot[a]
        var delta: Decimal = Decimal(0)
        let reachedA: ArrayList<V> = ArrayList<V>()
        reachedA.append(a)
        let reachedB: ArrayList<V> = ArrayList<V>()
        var a1: V = a

        for (e1 in graph.edgesOf(a1)) {
            if (!matching.contains(e1)) {
                var b1: V = Graphs.getOppositeVertex(graph, e1, a1)
                var db1: Decimal = dist[a1] + pot[a1] + pot[b1] - Decimal(graph.getEdgeWeight(e1))
                if (pred[b1] == None) {
                     if (!(graph.getEdgeSource(e1) == a1 || graph.getEdgeTarget(e1) == a1)) {
                        throw IllegalArgumentException("Edge " + e1.toString() + " does not connect to vertex " + a1.toString())
                    }
                    pred.put(b1, e1)
                    dist.put(b1, db1)
                    reachedB.append(b1)
                    heap.put(db1, b1)
                    nodeInHeap.put(b1, heap)
                } else {
                    if (db1 < dist[b1]) {
                        dist.put(b1, db1)
                        pred.put(b1, e1)
                        let addressHeap = nodeInHeap[b1]
                        let minKey = (addressHeap |> map {p => p[0]} |> min).getOrThrow()
                        let minValue = addressHeap.remove(minKey).getOrThrow()
                        addressHeap[db1] = minValue
                    }
                }
            }
        }
        while (true) {
            var b: ?V = None
            var db: Decimal = Decimal(0)
            if (!heap.isEmpty()) {
                let minValue = (heap |> map {p => p[0]} |> min).getOrThrow()
                b = heap.remove(minValue).getOrThrow()
                nodeInHeap.remove(b.getOrThrow())
                db = dist[b.getOrThrow()]
            }
            if (b.isNone() || db >= minA) {
                delta = minA
                augmentPathTo(bestInA)
                break
            } else {
                var e: ?E = matchedEdge.get(b.getOrThrow())
                if (e == None) {
                    delta = db
                    augmentPathTo(b.getOrThrow())
                    break
                } else {
                    a1 = Graphs.getOppositeVertex(graph, e.getOrThrow(), b.getOrThrow())
                    if (!(graph.getEdgeSource(e.getOrThrow()) == b.getOrThrow() || graph.getEdgeTarget(e.getOrThrow()) == b.getOrThrow())) {
                        throw IllegalArgumentException("Edge " + e.getOrThrow().toString() + " does not connect to vertex " + b.getOrThrow().toString())
                    }
                    pred.put(a1, e)
                    reachedA.append(a1)
                    dist.put(a1, db)
                    if ((db + pot[a1]) < minA) {
                        bestInA = a1
                        minA = db + pot[a1]
                    }

                    for (e1 in graph.outgoingEdgesOf(a1)) {
                        if (!matching.contains(e1)) {
                            let b1: V = Graphs.getOppositeVertex(graph, e1, a1)
                            let db1: Decimal = dist[a] + pot[a1] + pot[b1] - Decimal(graph.getEdgeWeight(e1))

                            if (pred.get(b1) == None) {
                                dist.put(b1, db1)
                                pred.put(b1, e1)
                                reachedB.append(b1)
                                heap.put(db1, b1)
                                nodeInHeap.put(b1, heap)
                            } else {
                                if (db1 < dist[b1]) {
                                    dist.put(b1, db1)
                                    pred.put(b1, e1)
                                    let addressHeap = nodeInHeap[b1]
                                    let minKey = (addressHeap |> map {p => p[0]} |> min).getOrThrow()
                                    let minValue = addressHeap.remove(minKey).getOrThrow()
                                    addressHeap[db1] = minValue
                                }
                            }
                        }
                    }
                }
            }
        }

        while (!reachedA.isEmpty()) {
            let v: V = reachedA.remove(reachedA.size - 1)
            pred.put(v, None)
            let potChange: Decimal = delta - dist[v]
            if (potChange <= Decimal(0)) {
                continue
            }
            pot.put(v, pot[v] - potChange)
        }

        while (!reachedB.isEmpty()) {
            let v: V = reachedB.remove(reachedB.size - 1)
            pred.put(v, None)
            if (nodeInHeap.contains(v)) {
                nodeInHeap.remove(v)
            }
            let potChange: Decimal = delta - dist[v]
            if (potChange <= Decimal(0)) {
                continue
            }
            pot.put(v, pot[v] + potChange)
        }
    }

    private func augmentPathTo(v: V): Unit {
        let matched: ArrayList<E> = ArrayList<E>()
        let free: ArrayList<E> = ArrayList<E>()
        var u = v
        var e1: ?E = pred[u]
        while (let Some(e1_1) <- e1) {
            if(!(graph.getEdgeSource(e1_1) == u || graph.getEdgeTarget(e1_1) == u)) {
                break
            }
            if (matching.contains(e1_1)) {
                matched.append(e1_1)
            } else {
                free.append(e1_1)
            }     
            u = Graphs.getOppositeVertex(graph, e1_1, u)
            e1 = pred[u]
        }

        for (e in matched) {
            let w: Decimal = Decimal(graph.getEdgeWeight(e))
            let s: V = graph.getEdgeSource(e)
            let t: V = graph.getEdgeTarget(e)
            matchedEdge.remove(s)
            matchedEdge.remove(t)
            matchingWeight = matchingWeight - w
            matching.remove(e)
        }

        for (e in free) {
            let w: Decimal = Decimal(graph.getEdgeWeight(e))
            let s: V = graph.getEdgeSource(e)
            let t: V = graph.getEdgeTarget(e)
            matchedEdge.put(s, e)
            matchedEdge.put(t, e)
            matchingWeight = matchingWeight + w
            matching.put(e)
        }
    }

    private func simpleHeuristic(): Unit {
        for (v in partition1) {
            var maxEdge: ?E = None
            var maxWeight: Decimal = Decimal(0)
            for (e in graph.edgesOf(v)) {
                let w: Decimal = Decimal(graph.getEdgeWeight(e))
                if (w > maxWeight) {
                    maxWeight = w
                    maxEdge = e
                }
            }

            pot.put(v, maxWeight)
            if (let Some(maxEdge) <- maxEdge) {
                var U: V = Graphs.getOppositeVertex(graph, maxEdge, v)
                if (!matchedEdge.contains(U)) {
                    matching.put(maxEdge)
                    matchingWeight = matchingWeight + maxWeight
                    matchedEdge.put(v, maxEdge)
                    matchedEdge.put(U, maxEdge)
                }
            }
        }
    }
}
