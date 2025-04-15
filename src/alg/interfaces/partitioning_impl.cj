package cjgrapht.alg.interfaces

import cjgrapht.graph.*
import std.collection.*

public class PartitioningImpl<V> <: Partitioning<V> where V <: Equatable<V> & ToString & Hashable {
    private let classes: ArrayList<Set<V>>
    
    public init (classes: ArrayList<Set<V>>) {  
        this.classes = classes
    }

    public func getNumberPartitions(): Int {
        return classes.size
    }

    public func getPartition(index: Int): Set<V> {
        if (index < 0 || index >= classes.size) {
            throw Exception(index.toString() + "is not valid")
        }
        return classes[index]
    }

    public func toString(): String {
        // TODO
        // cangjie Set 没有实现tostring，暂时搁置
        /// return "Partition[number-of-partitions= ${getNumberPartitions()}, partitions=${classes}]"   
        throw Exception("not implemented")
    }

    public func iterator(): Iterator<Set<V>> {
        return classes.iterator()
    }
}
