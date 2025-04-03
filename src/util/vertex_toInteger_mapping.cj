package cjgrapht.util

import std.collection.*

public class VertexToIntegerMapping<V> where V <: Equatable<V> & ToString & Hashable {
    private let vertexMap: Map<V, Int64>
    private let indexList: ArrayList<V>

    public init(vertices: ArrayList<V>) {
        vertexMap = HashMap<V, Int64>()
        indexList = vertices

        for (v in vertices) {
            if (!vertexMap.put(v, vertexMap.size).isNone()) {
                throw IllegalArgumentException("vertices are not distinct");
            }
        }
    }

    public init(vertices: Collection<V>) {
        this(ArrayList<V>(vertices))
    }

    public func getVertexMap(): Map<V, Int64> {
        return vertexMap
    }
    public func getIndexList(): ArrayList<V> {
        return indexList
    }
}
