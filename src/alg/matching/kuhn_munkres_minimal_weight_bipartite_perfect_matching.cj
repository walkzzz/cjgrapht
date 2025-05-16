package cjgrapht.alg.matching

import cjgrapht.alg.*
import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*

public class KuhnMunkresMinimalWeightBipartitePerfectMatching<V, E> <: MatchingAlgorithm<V, E>
    where V <: Equatable<V> & ToString & Hashable, E <: Equatable<E> & ToString & Hashable {
    private let graph: Graph<V, E>
    private let partition1: Set<V>
    private let partition2: Set<V>

    public KuhnMunkresMinimalWeightBipartitePerfectMatching (
        graph: Graph<V, E>, partition1: Set<V>, partition2: Set<V>) {
        this.graph = graph
        this.partition1 = partition1
        this.partition2 = partition2
    }

    public override func getMatching(): Matching<V, E> {
        if (partition1.size != partition2.size) {
            throw IllegalArgumentException(
                "Graph supplied isn't complete bipartite with equally sized partitions!")
        }

        if (!AlgorithmTests.isBipartitePartition(graph, partition1, partition2)) {
            throw IllegalArgumentException("Invalid bipartite partition provided")
        }

        let partition = partition1.size
        let edges = graph.edgeSet().size
        if (edges != (partition * partition)) {
            throw IllegalArgumentException(
                "Graph supplied isn't complete bipartite with equally sized partitions!")
        }

        if (!GraphTests.isSimple(graph)) {
            throw IllegalArgumentException("Only simple graphs supported")
        }

        let firstPartition = ArrayList<V>(partition1)
        let secondPartition = ArrayList<V>(partition2)

        let matching: Array<Int64>
        if (graph.vertexSet().isEmpty()) {
            matching = Array<Int64>()
        } else {
            matching = KuhnMunkresMatrixImplementation<V, E>(
                graph, firstPartition, secondPartition).buildMatching()
        }

        let edgeSet: Set<E> = HashSet<E>()
        var weight = 0.0
        for (i in 0..matching.size) {
            let e = graph.getEdge(
                firstPartition.get(i).getOrThrow(), secondPartition.get(matching[i]).getOrThrow()).getOrThrow()
            weight += graph.getEdgeWeight(e)
            edgeSet.put(e)
        } 

        return MatchingImpl<V, E>(graph, edgeSet, weight)
    }
}

/**
 * KuhnMunkresMatrixImplementation原本是是KuhnMunkresMinimalWeightBipartitePerfectMatching的内部类
 */
protected class KuhnMunkresMatrixImplementation<V, E>
    where V <: Equatable<V> & ToString & Hashable, E <: Equatable<E> & ToString & Hashable {
    private let costMatrix: Array<Array<Float64>>
    private let excessMatrix: Array<Array<Float64>>
    private let rowsCovered: Array<Bool>
    private let columnsCovered: Array<Bool>
    private let columnMatched: Array<Int64>
    private let rowMatched: Array<Int64>

    public KuhnMunkresMatrixImplementation(let g: Graph<V, E>, let s: ArrayList<V>, let t: ArrayList<V>) {
        let partition: Int64 = s.size
        this.costMatrix = Array<Array<Float64>>(partition){_ => Array<Float64>(partition, {_ => 0.0}) }

        for (i in 0..s.size) {
            let source = s.get(i).getOrThrow()
            for (j in 0..t.size) {
                let target = t.get(j).getOrThrow()
                if (source != target) {
                    costMatrix[i][j] = g.getEdgeWeight(g.getEdge(source, target).getOrThrow())
                }
            }
        }

        let height = costMatrix.size
        let width = costMatrix[0].size
        
        this.excessMatrix = Array<Array<Float64>>(height){_ => Array<Float64>(width, {_ => 0.0}) }
        this.rowsCovered = Array<Bool>(height, item: false)
        this.columnsCovered = Array<Bool>(width, item: false)
        this.columnMatched = Array<Int64>(height, item: -1)
        this.rowMatched = Array<Int64>(width, item: -1)
    }

    protected func buildMatching(): Array<Int64> {
        let height = costMatrix.size
        let width = costMatrix[0].size

        excessMatrix[0..height] = makeExcessMatrix()

        while (buildMaximalMatching() < width) {
            buildVertexCoverage()
            extendEqualityGraph()
        }
        
        return columnMatched.clone(0..height)
    }

    private func makeExcessMatrix(): Array<Array<Float64>> {
        let excessMatrix = Array<Array<Float64>>(costMatrix.size){
            _ => Array<Float64>(costMatrix[0].size, {_ => 0.0}) }
        for (i in 0..excessMatrix.size) {
            excessMatrix[i] = costMatrix[i].clone()
        }

        for (i in 0..excessMatrix.size) {
            var cheapestTaskCost = Float64.Max
            for(j in 0..excessMatrix[i].size) {
                if (cheapestTaskCost > excessMatrix[i][j]) {
                    cheapestTaskCost = excessMatrix[i][j]
                }
            }
            for (j in 0..excessMatrix[i].size) {
                excessMatrix[i][j] -= cheapestTaskCost
            }
        }

        for (j in 0..excessMatrix[0].size) {
            var cheapestWorkerCost = Float64.Max
            for (i in 0..excessMatrix.size) {
                if (cheapestWorkerCost > excessMatrix[i][j]) {
                    cheapestWorkerCost = excessMatrix[i][j]
                }
            }
            for (i in 0..excessMatrix.size) {
                excessMatrix[i][j] -= cheapestWorkerCost
            }
        }
        
        return excessMatrix
    }

    private func buildMaximalMatching(): Int64 {
        var matchingSizeLowerBound = 0

        for (i in 0..columnMatched.size) {
            if (columnMatched[i] != -1) {
                matchingSizeLowerBound++
            }
        }
        
        for (j in 0..excessMatrix[0].size) {
            if (rowMatched[j] == -1) {
                for (i in 0..excessMatrix.size) {
                    if ((excessMatrix[i][j] == 0.0) && (columnMatched[i] == -1)) {
                        matchingSizeLowerBound++
                        columnMatched[i] = j
                        rowMatched[j] = i
                        break
                    }
                } 
            }
        }

        if (matchingSizeLowerBound == excessMatrix[0].size) {
            return matchingSizeLowerBound
        }

        let rowsVisited = Array<Bool>(excessMatrix.size, item: false)
        let colsVisited = Array<Bool>(excessMatrix[0].size, item: false)
        var matchingSize = 0
        var extending = true

        while (extending && (matchingSize < excessMatrix.size)) {
            rowsVisited[0..rowsVisited.size] = false
            colsVisited[0..colsVisited.size] = false
            extending = false

            for (j in 0..excessMatrix.size) {
                if ((rowMatched[j] == -1) && !colsVisited[j]) {
                    extending =  extending || MatchExtender(rowsVisited, colsVisited,
                        rowMatched, columnMatched, excessMatrix).extendMatch(j)
                }
            }

            matchingSize = 0
            for (j in 0..rowMatched.size) {
                if (rowMatched[j] != -1) {
                     matchingSize++
                }
            }
        }

        return matchingSize
    }

    private func buildVertexCoverage() {
        columnsCovered[0..columnsCovered.size] = false
        rowsCovered[0..rowsCovered.size] = false
        let invertible = Array<Bool>(rowsCovered.size, item: false)

        for (i in 0..excessMatrix.size) {
            if (columnMatched[i] != -1) {
                invertible[i] = true
                continue
            }
            for (j in 0..excessMatrix[i].size) {
                if(excessMatrix[i][j].compare(0.0) == Ordering.EQ) {
                    invertible[i] = true
                    rowsCovered[i] = true
                    break
                }
            }
        }

        var cont = true
        while (cont) {
            for (i in 0..excessMatrix.size) {
                if (rowsCovered[i]) {
                    for (j in 0..excessMatrix[i].size) {
                        if ((excessMatrix[i][j].compare(0.0) == Ordering.EQ) && !columnsCovered[j]) {
                            columnsCovered[j] = true
                        }
                    }
                }
            }

            cont = false

            for (j in 0..columnsCovered.size) {
                if (columnsCovered[j] && (rowMatched[j] != -1)) {
                    if (!rowsCovered[rowMatched[j]]) {
                        cont = true
                        rowsCovered[rowMatched[j]] = true
                    }
                }
            }
        }

        for (i in 0..rowsCovered.size) {
            if (invertible[i]) {
                rowsCovered[i] = !rowsCovered[i]
            }
        }

        if (uncovered(excessMatrix, rowsCovered, columnsCovered) != 0) {
            throw Exception("Uncovered vertices in the equality graph")
        }
        if (!minimal(rowMatched, rowsCovered, columnsCovered)) {
            throw Exception("Not a minimal matching")
        }
    }

    private func extendEqualityGraph() {
        var minExcess = Float64.Max

        for (i in 0..excessMatrix.size) {
            if (rowsCovered[i]) {
                continue
            }
            for (j in 0..excessMatrix[i].size) {
                if (columnsCovered[j]) {
                    continue
                }
                if (minExcess > excessMatrix[i][j]) {
                    minExcess = excessMatrix[i][j]
                }
            }
        }

        for (i in 0..excessMatrix.size) {
            if (!rowsCovered[i]) {
                continue
            }
            for (j in 0..excessMatrix[i].size) {
                excessMatrix[i][j] += minExcess
            }
        }

        for (j in 0..excessMatrix[0].size) {
            if (columnsCovered[j]) {
                continue
            }
            for (i in 0..excessMatrix.size) {
                excessMatrix[i][j] -= minExcess
            }
        }
    }
    
    private static func minimal(matchArray: Array<Int64>, rowsCovered: Array<Bool>, colsCovered: Array<Bool>): Bool {
        var matched = 0
        for (i in 0..matchArray.size) {
            if (matchArray[i] != -1) {
                matched++
            }
        }
        var covered = 0
        for (i in 0..rowsCovered.size) {
            if (rowsCovered[i]) {
                covered++
            }
            if (colsCovered[i]) {
                covered++
            }
        }
        return matched == covered
    }

    private static func uncovered(
        excessMatrix: Array<Array<Float64>>, rowsCovered: Array<Bool>, colsCovered: Array<Bool>): Int64 {
        
        var uncoveredZero = 0
        for (i in 0..excessMatrix.size) {
            if (rowsCovered[i]) {
                continue
            }
            for (j in 0..excessMatrix[i].size) {
                if (colsCovered[j]) {
                    continue
                }
                if (excessMatrix[i][j].compare(0.0) == Ordering.EQ) {
                    uncoveredZero++
                }
            }
        }
        return uncoveredZero
    }
}

/**
 * 原MatchExtender是KuhnMunkresMatrixImplementation的内部类，
 * 但由于Cangjie没有内部类，故将其提取出来。
 * 原MatchExtender只有rowsVisited和colsVisited两个成员变量，
 * 但extendMatchingEL和extendMatchingOL需要使用原外部类中的私有成员变量，
 * 所以在这里将rowMatched、columnMatched和excessMatrix也传入。
 */
protected class MatchExtender {
    private let rowsVisited: Array<Bool>
    private let colsVisited: Array<Bool>
    private let columnMatched: Array<Int64>
    private let rowMatched: Array<Int64>
    private let excessMatrix: Array<Array<Float64>>

    protected MatchExtender(
        let rVisited: Array<Bool>, let cVisited: Array<Bool>,
        let rMatched: Array<Int64>, let cMatched: Array<Int64>,
        let eMatrix: Array<Array<Float64>>) {
        
        this.columnMatched = cMatched
        this.rowMatched = rMatched
        this.rowsVisited = rVisited
        this.colsVisited = cVisited
        this.excessMatrix = eMatrix
    }

    protected func extendMatch(initialCol: Int64): Bool {return extendMatchingEL(initialCol)}

    private func extendMatchingOL(pathTailRow: Int64, pathTailCol: Int64): Bool {
        if (columnMatched[pathTailRow] == -1) {
            columnMatched[pathTailRow] = pathTailCol;
            rowMatched[pathTailCol] = pathTailRow;
            return true;
        } else {
            rowsVisited[pathTailRow] = true;
            if (colsVisited[columnMatched[pathTailRow]]) {
                return false;
            }
            let extending = extendMatchingEL(columnMatched[pathTailRow])
            if (extending) {
                columnMatched[pathTailRow] = pathTailCol;
                rowMatched[pathTailCol] = pathTailRow;
            }
            return extending;
        }
    }

    private func extendMatchingEL(pathTailCol: Int64): Bool {
        colsVisited[pathTailCol] = true
        for (i in 0..excessMatrix.size) {
            if ((excessMatrix[i][pathTailCol] == 0.0) && !rowsVisited[i]) {
                let extending = extendMatchingOL(i, pathTailCol)
                if (extending) {
                    return true;
                }
            }
        }
        return false
    }
}