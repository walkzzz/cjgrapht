package cjgrapht.generate

import cjgrapht.graph.*
import std.collection.*
import std.math.*
import std.format.*

public class HyperCubeGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString{
    private let dim : Int

    public init(dim : Int){
        this.dim = dim
    }

    public func generateGraph(target: Graph<V, E>, resultMap: ?Map<String, V>): Unit{
        // Vertices are created, and they are included in the resultmap as their
        // bitstring representation
        let order : Int = 2 ** UInt64(dim)
        let vertives : LinkedList<V> = LinkedList<V>()
        
        for(i in 0..order){
            let newVertex : V = target.addVertex().getOrThrow()

            vertives.append(newVertex)
            if(resultMap.isSome()){
                let s : StringBuilder = StringBuilder(i.format("b"))
                while(s.size < dim){
                    s.append(0, "0")
                }
                resultMap.getOrThrow().put(s.toString(), newVertex)
            }
        }

        // Two vertices will have an edge if their bitstrings differ by exactly
        // 1 element
        for(i in 0..order){
            for(j in (i + 1)..order){
                for(z in 0..dim){
                    if((j ^ i) == (1 <<  z)){
                        target.addEdge(vertives.nodeAt(i).getOrThrow().value, vertives.nodeAt(j).getOrThrow().value)
                        break
                    }
                }
            }
        }

    }
}