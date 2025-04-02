package cjgrapht.generate

import cjgrapht.graph.*
import std.collection.*
import std.random.*

public class PruferTreeGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString{
    private let n: Int
    private let rng: Random
    private let inputPruferSeq: ?Array<Int>

    public init(pruferSequence: Array<Int>){
        this.n = pruferSequence.size + 2
        this.rng = Random()
        this.inputPruferSeq = pruferSequence.clone()

        if(n <= 0){
            throw IllegalArgumentException("n must be greater than 0")
        }

        for(i in 0..(n-2)){
            if(pruferSequence[i]<0 || pruferSequence[i] >= n){
                throw IllegalArgumentException("invalid pruferSequence")
            }
        }
    }

    public init(n : Int){
        this(n, Random())
    }

    public init(n: Int, seed: UInt64){
        this(n, Random(seed))
    }

    public init(n: Int, rng: Random){
        if (n <= 0) {
            throw IllegalArgumentException("n must be greater than 0");
        }

        this.n = n
        this.rng = rng
        this.inputPruferSeq = None
    }

    public func generateGraph(target: Graph<V, E>, _: ?Map<String, V>): Unit{
        GraphTests.requireUndirected(target)

        if(!target.vertexSet().size == 0){
            throw IllegalArgumentException("target graph is not empty")
        }

        let vertexList = ArrayList<V>(n)

        for(_  in  0..n){
            vertexList.append(target.addVertex().getOrThrow())
        }

        if(n == 1){
            return
        }

        // degree stores the remaining degree (plus one) for each node. The
        // degree of a node in the decoded tree is one more than the number
        // of times it appears in the code.
        let degree = Array<Int>(n, item: 1)
        let pruferSeq: Array<Int>

        if(inputPruferSeq.isNone()){
            pruferSeq = Array<Int>(n-2, item: 0)

            for(i in 0..(n-2)){
                pruferSeq[i] = rng.nextInt64(n)
                degree[pruferSeq[i]]++
            }
        }else{
            pruferSeq = inputPruferSeq.getOrThrow()           
        }

        var index: Int = -1
        for(k in 0..n){
            if(degree[k] == 1){
                index = k
                break
            }
        }

        if(index == -1){
            throw IllegalArgumentException("index cannot be -1")
        }
        
        var x: Int = index
        let orphans = HashSet<V>(target.vertexSet())

        for(i in 0..(n-2)){
            let y = pruferSeq[i]
            orphans.remove(vertexList[x])
            target.addEdge(vertexList[x], vertexList[y])
            degree[y]--

            if(y < index && degree[y] == 1){
                x = y
            } else {
                for(k in (index + 1)..n){
                    if(degree[k] == 1){
                        x = k
                        index = x
                        break
                    }
                }
            }
        }

        if(orphans.size != 2){
            throw IllegalArgumentException("orphans.size must be 2")
        }
        let iterator: Iterator<V> = orphans.iterator()
        let u : V = iterator.next().getOrThrow()
        let v : V = iterator.next().getOrThrow()
        target.addEdge(u, v)
    }
}