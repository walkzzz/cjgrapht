package cjgrapht.generate

import cjgrapht.graph.*
import std.collection.*
import std.random.*
import std.math.*

public class GnmRandomBipartiteGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString{
        private let rng : Random
        private let n1 : Int
        private let n2 : Int
        private let m : Int

        private let partitionA : ArrayList<V>
        private let partitionB : ArrayList<V>

        public init(n1 : Int, n2 : Int, m : Int){
            this(n1, n2, m, Random())
        }

        public init(n1 : Int, n2 : Int, m : Int, seed : UInt){
            this(n1, n2, m, Random(seed))
        }

        public init(n1 : Int, n2 : Int, m : Int, rng : Random){
            if(n1 < 0){
                throw IllegalArgumentException("number of vertices must be non-negative")
            }
            this.n1 = n1

            if (n2 < 0) {
                throw IllegalArgumentException("number of vertices must be non-negative");
            }
            this.n2 = n2

            if (m < 0) {
                throw IllegalArgumentException("number of edges must be non-negative");
            }
            this.m = m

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

            var maxAllowedEdges : Int
            try {
                if(isDirected){
                    maxAllowedEdges = n1 * n2 * 2
                } else {
                    maxAllowedEdges = n1 * n2
                }
            } catch(e : ArithmeticException){
                maxAllowedEdges  = Int.Max
            }

            if (m > maxAllowedEdges) {
                throw IllegalArgumentException(
                    "number of edges not valid for bipartite graph with ${n1} and ${n2} vertices")
            }

            var edgesCounter = 0
            while(edgesCounter < m){
                var s : V = partitionA[rng.nextInt64(n1)]
                var t : V = partitionB[rng.nextInt64(n2)]

                if(isDirected && rng.nextBool()){
                    var tmp : V = s
                    s = t
                    t = tmp
                }

                if(!target.containsEdge(s, t)){
                    try {
                        let resultEdge : ?E = target.addEdge(s, t)
                        if (resultEdge.isSome()) {
                            edgesCounter++;
                        }                      
                    } catch(e : IllegalArgumentException){
                        // do nothing, just ignore the edge
                    }
                }
            }
        }

        // ToDo 函数：getFirstPartition、 getSecondPartition
}