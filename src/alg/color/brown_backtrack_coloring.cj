package cjgrapht.alg.color

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*

public class BrownBacktrackColoring<V, E> <: VertexColoringAlgorithm<V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString {
    private let vertexList: ArrayList<V>
    private let neighbors: Array<Array<Int>>
    private let indexMap: Map<V, Int>

    private let partialColorAssignment: Array<Int>
    private let colorCount: Array<Int>
    private let allowedColors: Array<Int>
    private var chi: Int

    private let completeColorAssignment: Array<Int>
    private var vertexColoring: Coloring<V>

    public init(graph: Graph<V, E>) {
        let numVertices: Int = graph.vertexSet().size
        vertexList = ArrayList<V>(numVertices)
        neighbors = Array<Array<Int>>(numVertices) {_ => unsafe { zeroValue<Array<Int>>() }}
        indexMap = HashMap<V, Int>(Int64(Float64(numVertices) / 0.75f64 + 1.0f64))
        for (v in graph.vertexSet()) {
            neighbors[vertexList.size] = Array<Int>(graph.edgesOf(v).size, {_ => 0})
            indexMap[v] = vertexList.size
            vertexList.append(v)
        }
        for (i in 0..numVertices) {
            var nbIndex: Int = 0
            let vertex: V = vertexList[i]
            for (e in graph.edgesOf(vertex)) {
                neighbors[i][nbIndex] = indexMap[Graphs.getOppositeVertex(graph, e, vertex)]
                nbIndex++
            }
        }

        chi = unsafe { zeroValue<Int>() }
        partialColorAssignment = Array<Int>(neighbors.size) {_ => unsafe { zeroValue<Int>() }}
        completeColorAssignment = Array<Int>(neighbors.size) {_ => unsafe { zeroValue<Int>() }}

        colorCount = Array<Int>(neighbors.size) {_ => unsafe { zeroValue<Int>() }}
        allowedColors = Array<Int>(neighbors.size) {_ => unsafe { zeroValue<Int>() }}

        vertexColoring = ColoringImpl<V>(HashMap<V, Int>(), 0)
    }

    private func recursiveColor(pos: Int): Unit {
        //为顶点 pos 构造一个颜色掩码，其中颜色编号 1 到 colorCount[pos] 标记为 1 可用
        //编号 0 保留为 0 不可用避免后续 (allowedColors[pos] & (1 << i)) != 0 时因 i = 0 误认为 0 号可用。
        colorCount[pos] = colorCount[pos - 1]
        allowedColors[pos] = (1 << (colorCount[pos] + 1)) - 2

        for (i in 0..neighbors[pos].size) {
            let nb = neighbors[pos][i]
            if (partialColorAssignment[nb] > 0) {
                allowedColors[pos] &= !(1 << partialColorAssignment[nb])
            }
        }

        if (colorCount[pos] < chi) {
            for (i in 1..=colorCount[pos]) {
                //判断第i个颜色能否使用
                if ((allowedColors[pos] & (1 << i)) != 0) {
                    partialColorAssignment[pos] = i
                    if (pos < neighbors.size - 1) {
                        recursiveColor(pos + 1)
                    } else {
                        chi = colorCount[pos]
                        partialColorAssignment.copyTo(completeColorAssignment, 0, 0, partialColorAssignment.size)
                    }
                }
            }
        }

        if (colorCount[pos] + 1 < chi) {
            colorCount[pos]++;
            partialColorAssignment[pos] = colorCount[pos]
            if (pos < neighbors.size - 1) {
                recursiveColor(pos + 1)
            } else {
                chi = colorCount[pos]
                partialColorAssignment.copyTo(completeColorAssignment, 0, 0, partialColorAssignment.size)
            }
        }
        partialColorAssignment[pos] = 0
    }

    private func lazyComputeColoring(): Unit {
        if (vertexColoring.getNumberColors() != 0) {
            return
        }

        chi = neighbors.size + 1
        partialColorAssignment[0] = 1
        colorCount[0] = 1

        for(i in 0..neighbors.size){
            allowedColors[i] = 0
        }
        
        recursiveColor(1)

        let colorMap: HashMap<V, Int> = HashMap<V, Int>()
        let vertexOrder: ArrayList<V> = ArrayList<V>(vertexList)

        for (i in 0..vertexList.size) {
            colorMap[vertexList[i]] = completeColorAssignment[i]
        }
        vertexColoring = ColoringImpl<V>(colorMap, chi)
    }

    public func getChromaticNumber(): Int {
        lazyComputeColoring()
        return vertexColoring.getNumberColors();
    }

    public func getColoring(): Coloring<V> {
        lazyComputeColoring()
        return vertexColoring
    }
}
