package cjgrapht.alg.spanning

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*

public class BoruvkaMinimumSpanningTree<V, E> <: SpanningTreeAlgorithm<E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    private let graph: Graph<V, E>
    private let comparator: ToleranceDoubleComparator

    public init(graph: Graph<V, E>) {
        this.graph = graph
        this.comparator = ToleranceDoubleComparator()
    }

    public override func getSpanningTree(): SpanningTree<E> {
        let mstEdges: Set<E> = HashSet<E>()
        var mstWeight: Float64 = 0.0

        //  修正边的顺序，以便唯一比较边的权重
        let edgeOrder: Map<E, Int64> = HashMap<E, Int64>()
        var i: Int64 = 0
        for (e in graph.edgeSet()) {
            edgeOrder[e] = i
            i++
        }

        let forest: UnionFind<V> = UnionFind<V>(graph.vertexSet())
        let bestEdge: Map<V, E> = HashMap<V, E>()

        do {
            //  寻找最优边集
            bestEdge.clear()
            for (e in graph.edgeSet()) {
                let sTree: V = forest.find(graph.getEdgeSource(e))
                let tTree: V = forest.find(graph.getEdgeTarget(e))

                if (sTree == tTree) {
                    continue
                }

                let eWeight: Float64 = graph.getEdgeWeight(e)

                // 检查是否为更优的边
                if (!bestEdge.contains(sTree)) {
                    bestEdge[sTree] = e
                } else {
                    let sTreeEdge: E = bestEdge[sTree]
                    let sTreeEdgeWeight: Float64 = graph.getEdgeWeight(sTreeEdge)
                    let c: Int64 = comparator.compare(eWeight, sTreeEdgeWeight)

                    if (c < 0 || (c == 0 && edgeOrder[e] < edgeOrder[sTreeEdge])) {
                        bestEdge[sTree] = e
                    }
                }

                if (!bestEdge.contains(tTree)) {
                    bestEdge[tTree] = e
                } else {
                    let tTreeEdge: E = bestEdge[tTree]
                    let tTreeEdgeWeight: Float64 = graph.getEdgeWeight(tTreeEdge)
                    let c: Int64 = comparator.compare(eWeight, tTreeEdgeWeight)

                    if (c < 0 || (c == 0 && edgeOrder[e] < edgeOrder[tTreeEdge])) {
                        bestEdge[tTree] = e
                    }
                }
            }

            let keySet: Set<V> = HashSet<V>()
            for ((v, e) in bestEdge) {
                keySet.put(v)
            }

            // 将最优边加入到森林中
            for (v in keySet) {
                let e: E = bestEdge[v]
                let sTree: V = forest.find(graph.getEdgeSource(e))
                let tTree: V = forest.find(graph.getEdgeTarget(e))

                if (sTree == tTree) {
                    continue
                }

                mstEdges.put(e)
                mstWeight += graph.getEdgeWeight(e)
                forest.union(sTree, tTree)
            }
        } while (!bestEdge.isEmpty())

        return SpanningTreeImpl(mstEdges, mstWeight)
    }
}
