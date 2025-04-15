package cjgrapht.alg.similarity

import cjgrapht.graph.Graph
import cjgrapht.graph.Graphs
import cjgrapht.graph.GraphTests
import cjgrapht.util.*
import std.collection.*
import std.math.*

public class ZhangShashaTreeEditDistance<V, E> where E <: Equatable<E> & ToString & Hashable, V <: Equatable<V> & ToString & Hashable {

    private let tree1: Graph<V, E>

    private let root1: V

    private let tree2: Graph<V, E>

    private let root2: V

    // 插入第二棵树节点的花费
    private let insertCost: (V) -> Float64

    // 从第一棵树删除节点的花费
    private let removeCost: (V) -> Float64

    // 将第一棵树的节点更改为第二棵树的节点的花费
    private let changeCost: (V, V) -> Float64

    // 存储两子树间编辑距离的数组，其中 treeDistances[i][j] 表示以顶点 i+1 为根的第一子树与以顶点 j+1 为根的第二子树之间的编辑距离
    private let treeDistances: ArrayList<ArrayList<Float64>>

    // 该三维数组存储所有子树转换操作序列，元素 [i][j] 表示将以 i 节点为根的第一子树转换为以 j 为根的第二子树所需的具体编辑步骤
    private let editOperationLists: ArrayList<ArrayList<ArrayList<EditOperation<V>>>>

    // 辅助字段，用于指示算法是否已执行过计算。
    private var algorithmExecuted: Bool = false

    public init(tree1: Graph<V, E>, root1: V, tree2: Graph<V, E>, root2: V) {
        this.tree1 = tree1
        this.root1 = root1
        this.tree2 = tree2
        this.root2 = root2
        insertCost = { _ => 1.0 }
        removeCost = { _ => 1.0 }
        changeCost = { V1, V2 => 
            if (V1 == V2) {
                return 0.0
            } else {
                return 1.0
            }
        }

        let m = tree1.vertexSet().size
        let n = tree2.vertexSet().size
        treeDistances = ArrayList<ArrayList<Float64>>(m, { _ => ArrayList<Float64>(n, {_ => 0.0})})
        editOperationLists = ArrayList<ArrayList<ArrayList<EditOperation<V>>>>(m, { _ => ArrayList<ArrayList<EditOperation<V>>>(n, { _ => ArrayList<EditOperation<V>>()})})
    }

    public init(tree1: Graph<V, E>, root1: V, tree2: Graph<V, E>, root2: V, insertCost: (V) -> Float64, removeCost: (V) -> Float64, changeCost: (V, V) -> Float64) {
        this.tree1 = tree1
        this.root1 = root1
        this.tree2 = tree2
        this.root2 = root2
        this.insertCost = insertCost
        this.removeCost = removeCost
        this.changeCost = changeCost
        //TODO isTree方法待实现
        // if (!GraphTests<V, E>.isTree(tree1)) {
        //     throw IllegalArgumentException("The first graph must be a tree!")
        // }
        // if (!GraphTests<V, E>.isTree(tree2)) {
        //     throw IllegalArgumentException("The second graph must be a tree!")
        // }

        let m = tree1.vertexSet().size
        let n = tree2.vertexSet().size
        treeDistances = ArrayList<ArrayList<Float64>>(m, { _ => ArrayList<Float64>(n, {_ => 0.0})})
        editOperationLists = ArrayList<ArrayList<ArrayList<EditOperation<V>>>>(m, { _ => ArrayList<ArrayList<EditOperation<V>>>(n, { _ => ArrayList<EditOperation<V>>()})})
    }

    // 计算两棵树之间的编辑距离
    public func getDistance(): Float64{
        lazyRunAlgorithm()
        let m = tree1.vertexSet().size
        let n = tree2.vertexSet().size
        return treeDistances[m - 1][n - 1]
    }

    // 计算将 tree1 转换为 tree2 所需的编辑操作的列表。
    public func getEditOperationLists(): ArrayList<EditOperation<V>> {
        lazyRunAlgorithm()
        let m = tree1.vertexSet().size
        let n = tree2.vertexSet().size
        return editOperationLists[m - 1][n - 1]
    }

    // 执行算法的惰性计算，并将缓存数据存储到 treeDistances 和 editOperationList中。
    private func lazyRunAlgorithm(){
        if (!algorithmExecuted){
            let ordering1 = TreeOrdering<V, E>(tree1, root1)
            let ordering2 = TreeOrdering<V, E>(tree2, root2)

            for (keyroot1 in ordering1.keyroots) {
                for (keyroot2 in ordering2.keyroots) {
                    treeDistance(keyroot1, keyroot2, ordering1, ordering2)
                }
            }

            algorithmExecuted = true
        }
    }

    // 计算树1中排序索引为 i 的 keyroots 与树2中排序索引为 j 的 keyroots 之间的编辑距离及操作列表 
    private func treeDistance(i: Int64, j: Int64, ordering1: TreeOrdering<V, E>, ordering2: TreeOrdering<V, E>) {
        let li = ordering1.indexToLValueList[i]
        let lj = ordering2.indexToLValueList[j]

        let m = i - li + 2
        let n = j - lj + 2
        let forestDist = ArrayList<ArrayList<Float64>>(m, { _ => ArrayList<Float64>(n, { _ => 0.0})})
        let cachedOperations = ArrayList<ArrayList<CacheEntry<V>>>(m, {
             _ => ArrayList<CacheEntry<V>>(n, {
                 _ => CacheEntry<V>(-1, -1, EditOperation<V>(OperationType.NOTHING, root1, root2))
            })
        })
        
        let ioffset = li - 1
        let joffset = lj - 1

        for (i1 in li..=i) {
            let i1Vertex = ordering1.indexToVertexList[i1]
            let iIndex = i1 - ioffset
            forestDist[iIndex][0] = forestDist[iIndex - 1][0] + removeCost(i1Vertex)
            let entry = CacheEntry<V>(iIndex - 1, 0, EditOperation<V>(OperationType.REMOVE, i1Vertex, None))
            cachedOperations[iIndex][0] = entry
        }
        for (j1 in lj..=j) {
            let j1Vertex = ordering2.indexToVertexList[j1]
            let jIndex = j1 - joffset
            forestDist[0][jIndex] = forestDist[0][jIndex - 1] + insertCost(j1Vertex)
            let entry = CacheEntry<V>(0, jIndex - 1, EditOperation<V>(OperationType.INSERT, j1Vertex, None))
            cachedOperations[0][jIndex] = entry
        }

        for (i1 in li..=i) {
            let i1Vertex = ordering1.indexToVertexList[i1]
            let li1 = ordering1.indexToLValueList[i1]

            for (j1 in lj..=j) {
                let j1Vertex = ordering2.indexToVertexList[j1]
                let lj1 = ordering2.indexToLValueList[j1]

                let iIndex = i1 - ioffset
                let jIndex = j1 - joffset
                if (li1 == li && lj1 == lj) {
                    let dist1 = forestDist[iIndex - 1][jIndex] + removeCost(i1Vertex)
                    let dist2 = forestDist[iIndex][jIndex - 1] + insertCost(j1Vertex)
                    let dist3 = forestDist[iIndex - 1][jIndex - 1] + changeCost(i1Vertex, j1Vertex)
                    let result = min(dist1, min(dist2, dist3))

                    let entry: CacheEntry<V>
                    if (result == dist1) {
                        entry = CacheEntry<V>(iIndex - 1, jIndex, EditOperation<V>(OperationType.REMOVE, i1Vertex, None))
                    } else if (result == dist2) {
                        entry = CacheEntry<V>(iIndex, jIndex - 1, EditOperation<V>(OperationType.INSERT, j1Vertex, None))
                    } else {
                       entry = CacheEntry<V>(iIndex - 1, jIndex - 1, EditOperation<V>(OperationType.CHANGE, i1Vertex, j1Vertex))
                    }
                    cachedOperations[iIndex][jIndex] = entry

                    forestDist[iIndex][jIndex] = result
                    treeDistances[i1 - 1][j1 - 1] = result
                    editOperationLists[i1 - 1][j1 - 1] = restoreOperationsList(cachedOperations, iIndex, jIndex)
                } else {
                    let i2 = li1 - 1 - ioffset
                    let j2 = lj1 - 1 - joffset
                    let dist1 = forestDist[iIndex - 1][jIndex] + removeCost(i1Vertex)
                    let dist2 = forestDist[iIndex][jIndex - 1] + insertCost(j1Vertex)
                    let dist3 = forestDist[i2][j2] + treeDistances[i1 - 1][j1 - 1]
                    let result = min(dist1, min(dist2, dist3))
                    forestDist[iIndex][jIndex] = result

                    let entry: CacheEntry<V>
                    if (result == dist1) {
                        entry = CacheEntry<V>(iIndex - 1, jIndex, EditOperation<V>(OperationType.REMOVE, i1Vertex, None))
                    } else if (result == dist2) {
                        entry = CacheEntry<V>(iIndex, jIndex - 1, EditOperation<V>(OperationType.INSERT, j1Vertex, None))
                    } else {
                        entry = CacheEntry<V>(i2, j2, EditOperation<V>(OperationType.NOTHING, root1, root2))
                        entry.treeDistanceI = i1 - 1
                        entry.treeDistanceJ = j1 - 1
                    }
                    cachedOperations[iIndex][jIndex] = entry
                }
            }
        }
    }

    /**
    * 从缓存的二维操作列表中恢复编辑操作序列。该方法通过回溯缓存结构，
    * 从指定位置 (i,j) 开始重构完整的编辑操作链。
    * 算法实现要点: 
    *   逆向遍历缓存链：从动态规划矩阵的终点 (i,j) 开始，沿着指针逆向追溯
    *   操作合并策略：当遇到包含子树编辑操作记录的条目时，进行列表合并操作
    *   时间复杂度：O(k) 其中 k 为操作链长度，与树结构复杂度线性相关
    * 存储动态规划中间结果的二维缓存结构，每个条目包含：
    *   - 前驱节点位置
    *   - 当前编辑操作
    *   - 子树操作列表索引
    */
    private func restoreOperationsList(cachedOperations: ArrayList<ArrayList<CacheEntry<V>>>, i: Int64, j: Int64): ArrayList<EditOperation<V>> {
        let result = ArrayList<EditOperation<V>>()

        var it = cachedOperations[i][j]
        while (!it.isNone()) {
            match (it.editOperation.getType()) {
                case OperationType.NOTHING =>
                    result.appendAll(editOperationLists[it.treeDistanceI][it.treeDistanceJ])
                case _ =>
                    result.append(it.editOperation)
                }
            it = cachedOperations[it.cachePreviousPosI][it.cachePreviousPosJ]
        }

        return result
    }
}

/**
* 辅助类，用于计算特定树的keyroot、树排序以及l()函数。
* 树的keyroot是指具有左兄弟节点的顶点。树排序通过后序遍历为每个顶点分配一个整数索引。
* l()函数为树中的每个顶点返回其最左子节点的后序遍历索引，对于叶节点则返回其自身的索引。
*/
private class TreeOrdering<V, E> where V <: Equatable<V> & ToString & Hashable ,E <: Equatable<E> & ToString & Hashable {

    let tree: Graph<V, E>

    let treeRoot: V
    
    // 该树的 keyroot 表
    let keyroots: ArrayList<Int64>

    // 该列表的每个位置 i 对应该树中排序索引等于 i 的顶点
    let indexToVertexList: ArrayList<V>

    // 该列表的每个位置 i 存储该树中排序索引等于 i 的顶点的 l() 函数值
    let indexToLValueList: ArrayList<Int64>

    // 即将分配给下一个待遍历顶点的排序索引
    var currentIndex: Int64 = 1

    public init(tree: Graph<V, E>, treeRoot: V) {
        this.tree = tree
        this.treeRoot = treeRoot
        
        let numberOfVertices = tree.vertexSet().size
        keyroots = ArrayList<Int64>()
        indexToLValueList = ArrayList<Int64>(numberOfVertices+1, {_ => 0})
        indexToVertexList = ArrayList<V>(numberOfVertices+1, {_ => treeRoot})

        computeKeyrootsAndMapping(treeRoot)
    }

    /**
    * 在指定树的根节点上执行后序遍历的深度优先搜索(DFS)。
    * 该方法执行两个核心功能：
    * 1. 为每个遍历到的顶点分配连续的整数索引(按后序遍历顺序)
    * 2. 计算该树的关键根(keyroots)集合
    */
    private func computeKeyrootsAndMapping(treeRoot: V) {
        let stack = ArrayList<StackEntry<V>>()
        stack.append(StackEntry(treeRoot, true, Graphs<V, E>.successorListOf(tree, treeRoot).iterator()))
        
        while (!stack.isEmpty()) {
            let entry = stack[stack.size - 1]
            if (entry.state == 0) {
                if (stack.size > 1) {
                    entry.vParent = stack[stack.size - 2].v
                }
                entry.state = 1
            } else if (entry.state == 1) {
                let temp0 = entry.vChildIterator.next()
                if (let Some(temp1) <- temp0) {
                    entry.vChild = temp1
                    match (entry.vParent) {
                        case None =>
                            stack.append(StackEntry(entry.vChild, entry.isKeyrootArg, Graphs<V, E>.successorListOf(tree, entry.vChild).iterator()))
                            entry.state = 2
                        case Some(temp2) =>
                            if (entry.vChild != temp2) {
                                stack.append(StackEntry(entry.vChild, entry.isKeyrootArg, Graphs<V, E>.successorListOf(tree, entry.vChild).iterator()))
                                entry.state = 2
                            }
                    }
                } else {
                    entry.state = 3
                }
            } else if (entry.state == 2) {
                entry.isKeyrootArg = true
                if (entry.lValue == -1) {
                    entry.lValue = entry.lVChild
                }
                entry.state = 1
            } else if (entry.state == 3) {
                if (entry.lValue == -1) {
                    entry.lValue = currentIndex
                }
                if (entry.isKeyroot) {
                    keyroots.append(currentIndex)
                }
                indexToVertexList[currentIndex] = entry.v
                indexToLValueList[currentIndex] = entry.lValue
                currentIndex++
                if (stack.size > 1) {
                    stack[stack.size - 2].lVChild = entry.lValue
                }
                stack.remove(stack.size - 1)
            }
        }
    }
}

/**
* 辅助类，用于存储模拟 computeKeyrootsAndMapping() 方法中递归DFS算法所需的所有状态变量
* 该类通过维护以下核心状态实现递归行为的迭代模拟:
*  当前遍历节点 v 及其父子关系
*  遍历状态机标识 state (0-初始化，1-子节点遍历中，2-子节点返回，3-后序处理）
*  关键根标记 isKeyroot 和左值函数结果 lValue
*/
private class StackEntry<V> where V <: Equatable<V> & ToString & Hashable {
    let v: V

    // 表明其是否是相对于树的 keyroot
    var isKeyroot: Bool = false

    // 节点 v 的父节点，若 v 是根节点则为None
    var vParent: ?V = None

    // 指示通过 vChildIterator 返回的下一个顶点是否将作为 keyroot
    var isKeyrootArg: Bool = false

    // l() 函数处理 v 节点后的值
    var lValue: Int64 = -1

    // 用于遍历树中节点 v 所有子节点的迭代器
    let vChildIterator: Iterator<V>

    // 正在处理的节点 v 的子节点
    var vChild: V

    // l() 函数处理 vChild 的值
    var lVChild: Int64 = 0

    // 辅助字段，用于标识该栈条目接下来应执行递归过程的哪个阶段
    var state: Int64 = 0

    public init(v: V, isKeyroot: Bool, vChildIterator: Iterator<V>) {
        this.v = v
        this.vChild = v
        this.isKeyroot = isKeyroot
        this.vChildIterator = vChildIterator
    }
}

// 根据给定的操作类型、第一个操作数及第二个操作数构建编辑操作实例
public class EditOperation<V> <: Hashable & ToString & Equatable<EditOperation<V>> where V <: Equatable<V> & ToString & Hashable {
    // 操作类型
    private let type0: OperationType

    // 操作用到的第一个树节点
    private let firstOperand: V

    // 操作用到的第二个树节点，添加/删除 操作时为空
    private let secondOperand: ?V

    public func getType(): OperationType {
        return type0
    }
    
    public func getFirstOperand(): V {
        return firstOperand
    }

    public func getSecondOperand(): ?V {
        return secondOperand ?? None
    }

    // 若设置不操作，则将 OperationType 设置为 OperationType.NOTHING 即可
    public init(type0: OperationType, operand1: V, operand2: ?V){
        this.type0 = type0
        this.firstOperand = operand1
        this.secondOperand = operand2
    }

    public operator func ==(o: EditOperation<V>): Bool {
        let oType = o.getType()
        let s: Int64
        match (oType) {
            case OperationType.INSERT =>
                s = 1
            case OperationType.REMOVE =>
                s = 2
            case OperationType.CHANGE =>
                s = 3
            case _ =>
                s = 0
        }
        if (firstOperand == o.firstOperand && secondOperand == o.secondOperand){
            match (type0) {
                case OperationType.INSERT =>
                    if (s == 1) {
                        return true
                    }
                case OperationType.REMOVE =>
                    if (s == 2) {
                        return true
                    }
                case OperationType.CHANGE =>
                    if (s == 3) {
                        return true
                    }
                case _ =>
                    if (s == 0) {
                        return true
                    }
            }
        }
        return false
    }

    public operator func !=(o: EditOperation<V>): Bool {
        let oType = o.getType()
        let s: Int64
        match (oType) {
            case OperationType.INSERT =>
                s = 1
            case OperationType.REMOVE =>
                s = 2
            case OperationType.CHANGE =>
                s = 3
            case _ =>
                s = 0
        }
        if (firstOperand == o.firstOperand && secondOperand == o.secondOperand){
             match (type0) {
                case OperationType.INSERT =>
                    if (s == 1) {
                        return false
                    }
                case OperationType.REMOVE =>
                    if (s == 2) {
                        return false
                    }
                case OperationType.CHANGE =>
                    if (s == 3) {
                        return false
                    }
                case _ =>
                    if (s == 0) {
                        return false
                    }
            }
        }
        return true
    }

    public override func hashCode(): Int64 {
        var result: Int64 = 0
        match (type0) {
            case OperationType.INSERT =>
                result = 1
            case OperationType.REMOVE =>
                result = 2
            case OperationType.CHANGE =>
                result = 3
            case _ =>
                result = 0
        }
        result = result * 31 + firstOperand.hashCode()
        match (secondOperand) {
            case None =>
                result = result * 31
            case _ =>
                result = result * 31 + secondOperand.hashCode()
        }
        return result
    }

    public override func toString(): String {
        match (type0) {
            case OperationType.INSERT =>
                return "Insert " + firstOperand.toString()
            case OperationType.REMOVE =>
                return "Remove " + firstOperand.toString()
            case OperationType.CHANGE =>
                return "Change " + firstOperand.toString() + " -> " + secondOperand.toString()
            case _ =>
                return "Do Nothing"
        }
    }
}

// 编辑操作类型
public enum OperationType {
    INSERT | REMOVE | CHANGE | NOTHING
}

// 辅助类，用于在 treeDistance() 方法执行过程中存储动态规划计算中产生的编辑操作
private class CacheEntry<V> where V <: Equatable<V> & ToString & Hashable {
    // 已计算出最优解的前一条目所在的外层索引
    let cachePreviousPosI: Int64

    // 已计算出最优解的前一条目所在的内层索引
    let cachePreviousPosJ: Int64

    // 当前条目存储的编辑操作。当该字段为空时，表示操作需从 editOperationLists[treeDistanceI][treeDistanceJ] 中获取
    let editOperation: EditOperation<V>

    // 当 editOperation 为 null 时，在 editOperationLists 中获取操作列表时使用的外层索引
    var treeDistanceI: Int64 = 0

    // 当 editOperation 为 null 时，在 editOperationLists 中获取操作列表时使用的内层索引
    var treeDistanceJ: Int64 = 0

    // 若需要 None，即空操作，应将 cachePreviousPosI 与 cachePreviousPosJ 均设为 -1
    public CacheEntry(cachePreviousPosI: Int64, cachePreviousPosJ: Int64, editOperation: EditOperation<V>) {
        this.cachePreviousPosI = cachePreviousPosI
        this.cachePreviousPosJ = cachePreviousPosJ
        this.editOperation = editOperation
    }

    // 若i与j都为-1，则返回true
    public func isNone(): Bool {
        return cachePreviousPosJ == -1 && cachePreviousPosI == -1
    }
}