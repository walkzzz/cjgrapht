package cjgrapht.graph

import std.collection.*

/**
*ParanoidGraph作为包装器，其目标是验证添加到图的对象是否遵循Equals/hashCode约束条件.
*在调试阶段可以使用ParanoidGraph为其他图包装并测试功能.
*此外ParanoidGraph重写了父类的addEdge方法，重点验证重复边的添加.
*因为ParanoidGraph需要确保被包装的图的对象满足Equals约束.
*值得注意的是ParanoidGraph更推荐在不允许重复边的图中使用并调试.
*原因是允许重复边的图本身就没必要去检查是否有重复边.
*若坚持在可重复边的图中使用ParanoidGraph，请调用父类addEdge方法
*/
public open class ParanoidGraph<V, E> <: GraphDelegator<V, E> where E <: Equatable<E> & ToString & Hashable,
    V <: Equatable<V> & ToString & Hashable {
    public ParanoidGraph(g: Graph<V, E>) {
        super(g)
    }

    public func addEdge(sourceVertex: V, targetVertex: V, e: E) {
        if (edgeSet().contains(e)) {
            throw IllegalArgumentException("Attempted to add a duplicate edge: " + e.toString())
        }
        verifyAdd(edgeSet(), e)
        return super.addEdge(sourceVertex, targetVertex, e)
    }

    public func addVertex(v: V) {
        if (vertexSet().contains(v)) {
            throw IllegalArgumentException("Attempted to add a duplicate vertex: " + v.toString())
        }
        verifyAdd(vertexSet(), v)
        return super.addVertex(v)
    }

    private static func verifyAdd<T>(set: Set<T>, t: T) where T <:Equatable<T> & Hashable & Any {
        for (o in set) {
            if (o == t && (o.hashCode() != t.hashCode())) {
                throw IllegalArgumentException("ParanoidGraph detected objects " + "o1 (hashCode=" + o.hashCode().toString() + ") and o2 (hashCode=" + t.hashCode().toString() + ") where o1.equals(o2) " + "but o1.hashCode() != o2.hashCode()")
            }
        }
    }

    // 重写父类GraphDelegator的addEdge方法，检查是否有无重复边
    public override func addEdge(sourceVertex: V, targetVertex: V): ?E {
    if (getEdge(sourceVertex, targetVertex).isSome()) {
        throw IllegalArgumentException("Duplicate edge detected between: " + sourceVertex.toString() + " and " + targetVertex.toString() + "\n" +
                                        "The graph wrapped by ParanoidGraph does not allow duplicate edges\n" + 
                                        "For more details, please refer to the annotations at ParanoidGraph")
    }
    return super.addEdge(sourceVertex, targetVertex)
}
}