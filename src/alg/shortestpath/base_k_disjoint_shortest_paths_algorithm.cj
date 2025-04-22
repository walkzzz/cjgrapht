package cjgrapht.alg.shortestpath

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*

public abstract class BaseKDisjointShortestPathsAlgorithm<V, E> <: KShortestPathAlgorithm<V, E> where E <: Equatable<E> & ToString & Hashable,
V <: Equatable<V> & ToString & Hashable {
    protected var workingGraph: Graph<V, E>
    protected var pathList: ArrayList<ArrayList<E>> 
    protected let originalGraph: Graph<V, E>
    private var validEdges: Set<E>

    public BaseKDisjointShortestPathsAlgorithm(graph: Graph<V, E>) {
        this.workingGraph = graph
        this.pathList = ArrayList<ArrayList<E>>()
        this.originalGraph = graph
        this.validEdges = HashSet<E>()

        GraphTests.requireDirected(graph)
        if (!GraphTests.isSimple(graph)) {
            throw IllegalArgumentException("Graph must be simple")
        }
    }

    public override func getPaths(startVertex: V, endVertex: V, k: Int64): ArrayList<GraphPath<V, E>> {
        if (k <= 0) {
            throw IllegalArgumentException("Number of paths must be positive")
        }
        if (endVertex == startVertex) {
            throw IllegalArgumentException("The end vertex is the same as the start vertex!")
        }
        if (!originalGraph.containsVertex(startVertex)) {
            throw IllegalArgumentException("graph must contain the start vertex!")
        }
        if (!originalGraph.containsVertex(endVertex)) {
            throw IllegalArgumentException("graph must contain the end vertex!")
        }

        this.workingGraph = AsWeightedGraph<V, E>(
            DefaultDirectedWeightedGraph<V, E>(
                this.originalGraph.getVertexSupplier(), this.originalGraph.getEdgeSupplier()),
            HashMap<E, Float64>(), false)
        Graphs.addGraph(workingGraph, this.originalGraph)

        this.pathList = ArrayList<ArrayList<E>>()

        var currentPath = match (calculateShortestPath(startVertex, endVertex)) {
            case None => return ArrayList<GraphPath<V, E>>()
            case Some(v) => v
        }

        if (!currentPath.getEdgeList().isEmpty()) {
            pathList.append(currentPath.getEdgeList())
            for (i in 0..k-1) {
                transformGraph(this.pathList[i])
                currentPath = match (calculateShortestPath(startVertex, endVertex)) {
                    case None => break
                    case Some(v) => v
                }
                if (!currentPath.getEdgeList().isEmpty()) {
                    pathList.append(currentPath.getEdgeList())
                } else {
                    break
                }
            }
        }
        if (pathList.size > 0) {
            return resolvePaths(startVertex, endVertex)
        }else {
            return ArrayList<GraphPath<V, E>>()
        }
    }

    private func resolvePaths(startVertex: V, endVertex: V): ArrayList<GraphPath<V, E>> {
        findValidEdges()
        let paths = buildPaths(startVertex, endVertex)

        // 重写源项目的排序方法
        paths.sortBy() {a:GraphPath<V, E>, b:GraphPath<V, E> =>
		    if (a.getWeight() < b.getWeight()) {
			    return Ordering.LT
		    } else if (a.getWeight() > b.getWeight()) {
			    return Ordering.GT
		    }
		    return Ordering.EQ
	    }
        return paths
    }

    private func buildPaths(startVertex: V, endVertex: V): ArrayList<GraphPath<V, E>> {
        let sourceVertexToEdge = HashMap<V, ArrayList<E>>()
        
        for (validedge in validEdges){
            // 获取边的起点
            let source = getEdgeSource(validedge)
            // 如果起点不在映射中，添加一个新队列(列表)
            sourceVertexToEdge.putIfAbsent(source, ArrayList<E>())
            // 将边添加到对应起点的队列（列表）中
            sourceVertexToEdge[source].append(validedge)
        }
        
        let startEdges = sourceVertexToEdge[startVertex]
        let result = ArrayList<GraphPath<V, E>>()
        
        for (edge in startEdges) {
            let resultPath = ArrayList<E>()
            resultPath.append(edge)
            var edget = edge

            while (true) {
                let edgeTarget = getEdgeTarget(edget)
                if (edgeTarget == endVertex) {
                    break
                }
                let outgoingEdges = sourceVertexToEdge[edgeTarget]
                // 如果没有出边，结束当前路径构建
                if (outgoingEdges.isEmpty()) {
                    break
                }
                // 重写源项目队列poll方法
                edget = outgoingEdges.remove(0)
                resultPath.append(edget)
            }
            let graphPath = createGraphPath(resultPath, startVertex, endVertex)
            result.append(graphPath)
        }
        return result
    }

    private func findValidEdges() {
        let validEdgesMap = HashMap<IsomorphicUnorderedPair<V>, E>()
        let insertionOrder = ArrayList<IsomorphicUnorderedPair<V>>()
        for (path in pathList) {
            for (e in path) {
                let v = getEdgeSource(e)
                let u = getEdgeTarget(e)
                let edgePair = IsomorphicUnorderedPair<V>(v, u)
                // 如果边对之前没有出现过，记录插入顺序
                if (!validEdgesMap.contains(edgePair)) {
                    insertionOrder.append(edgePair)
                }
                if (validEdgesMap.get(edgePair) == None) {
                    validEdgesMap.put(edgePair, e)
                } else {
                    validEdgesMap.put(edgePair, unsafe{ zeroValue<E>()})
                }
            }
        }

        // 根据插入顺序构建 HashSet
        let validEdges =  HashSet<E>()
        for (edgePair in insertionOrder) {
            let edge = validEdgesMap.get(edgePair)
            if (edge != None) {
                validEdges.put(edge.getOrThrow())
            }
        }
        this.validEdges = validEdges
    }

    private func createGraphPath(edgeList: ArrayList<E>, startVertex: V, endVertex: V): GraphPath<V, E> {
        var weight: Float64 = 0.0
        for (edge in edgeList) {
            weight += originalGraph.getEdgeWeight(edge)
        }
        return GraphWalk<V, E>(originalGraph, startVertex, endVertex, edgeList, weight)
    }

    private func getEdgeSource(e: E): V {
        if (this.workingGraph.containsEdge(e)) {
            return this.workingGraph.getEdgeSource(e)
        } else {
            return this.originalGraph.getEdgeSource(e)
        }
    }

    private func getEdgeTarget(e: E): V {
        if (this.workingGraph.containsEdge(e)) {
            return this.workingGraph.getEdgeTarget(e)
        } else {
            return this.originalGraph.getEdgeTarget(e)
        }
    }

    protected func calculateShortestPath(startVertex: V, endVertex: V): ?GraphPath<V, E>
    protected func transformGraph(previousPath: ArrayList<E>): Unit
}