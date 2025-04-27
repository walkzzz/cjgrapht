package cjgrapht.generate

import cjgrapht.graph.*
import std.collection.*
import std.random.*
import std.math.*

public class GnpRandomBipartiteGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString{
        private let rng : Random
        private let n1 : Int
        private let n2 : Int
        private let p : Float64

        private let partitionA : ArrayList<V>
        private let partitionB : ArrayList<V>

        public init(n1 : Int, n2 : Int, p : Float64){
            this(n1, n2, p, Random())
        }

        public init(n1 : Int, n2 : Int, p : Float64, seed : UInt){
            this(n1, n2, p, Random(seed))
        }

        public init(n1 : Int, n2 : Int, p : Float64, rng : Random){
            if(n1 < 0){
                throw IllegalArgumentException("number of vertices must be non-negative")
            }
            this.n1 = n1

            if (n2 < 0) {
                throw IllegalArgumentException("number of vertices must be non-negative");
            }
            this.n2 = n2

            if (p < 0.0 || p  > 1.0) {
                throw IllegalArgumentException("not valid probability of edge existence");
            }
            this.p = p

            this.rng = rng
            partitionA = ArrayList<V>(n1)
            partitionB = ArrayList<V>(n2)
        }

        public func generateGraph(target: Graph<V, E>, _: ?Map<String, V>): Unit{
            if(n1 + n2 == 0){
                return
            }

            let previousVertexSetSize = target.vertexSet().size
            
            for(_ in 0..n1){
                partitionA.append(target.addVertex().getOrThrow())
            }
            
            for(_ in 0..n2){
                partitionB.append(target.addVertex().getOrThrow())
            }

            if (target.vertexSet().size != previousVertexSetSize + n1 + n2) {
                throw IllegalArgumentException(
                    "Vertex factory did not produce ${n1 + n2} distinct vertices.");
            }

            let isDirected : Bool = target.getType().isDirected()

            for(i in 0..n1){
                let s : V = partitionA[i]
                for(j in 0..n2){
                    let t = partitionB[j]

                    if(rng.nextFloat64() < p){
                        target.addEdge(s, t)
                    }

                    if(isDirected){
                        if(rng.nextFloat64() < p){
                            target.addEdge(t, s)
                        }
                    }
                }
            }

        }
        // 原版的函数：getFirstPartition、 getSecondPartition用linkedhashset实现
        // 仓颉没有linkedhashset，用hashset实现
        public func getFirstPartition(): HashSet<V>{
            if(partitionA.size <= partitionB.size){               
                return HashSet<V>(partitionA)
            }else{
                return HashSet<V>(partitionB)
            }
        }

        public func getSecondPartition(): HashSet<V>{
            if(partitionA.size >= partitionB.size){               
                return HashSet<V>(partitionB)
            }else{
                return HashSet<V>(partitionA)
            }
        }
}
