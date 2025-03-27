package cjgrapht.generate

import cjgrapht.graph.*
import cjgrapht.util.*
import std.collection.*
import std.random.*

public class ScaleFreeGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString {
    
    private var size: Int
    private var rng: Random

    public init(size: Int){
        this(size, Random())
    }

    public init(size: Int, seed: UInt64){
        this(size, Random(seed))
    }

    public ScaleFreeGraphGenerator(size: Int, rng: Random){

        if (size < 0) {
            let sizeS: String = size.toString()
            throw IllegalArgumentException("invalid size: " + sizeS + " (must be non-negative)")
        }
        this.size = size
        this.rng = rng
        //TODO: 这里需要对这个传入Random的seed做一个非空判断，但是此处仓颉暂无方法处理

    }

    public func generateGraph(target: Graph<V, E>, _: ?Map<String, V>): Unit {

        let vertexList: ArrayList<V> = ArrayList<V>()
        let degrees: ArrayList<Int> = ArrayList<Int>()
        var degreeSum: Int = 0

        for (i in 0..size-1) {
            let newVertex: V = match (target.addVertex()) {
                case None => throw Exception("should not be null")
                case Some(v) => v
            }
            var newDegree: Int = 0
            while ((newDegree == 0) && (i != 0)) { // we want our graph to be connected
                for (j in 0..vertexList.size) {
                    if ((degreeSum == 0) || (rng.nextInt64(degreeSum) < degrees[j])) {
                        degrees[j] += 1 
                        newDegree++
                        degreeSum += 2
                        if (rng.nextBool()) {
                            target.addEdge(vertexList[j], newVertex)
                        } else {
                            target.addEdge(newVertex, vertexList[j])
                        }
                    }
                }
            }
            vertexList.append(newVertex)
            degrees.append(newDegree)
        }
        
    }

}