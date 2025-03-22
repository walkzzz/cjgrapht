package cjgrapht.generate

import cjgrapht.graph.*
import std.collection.*

public class GridGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString{
    public static const CORNER_VERTEX : String = "Corner Vertex"

    private let rows : Int
    private let cols : Int

    public init(rows: Int , cols: Int){
        if (rows < 2) {
            throw IllegalArgumentException("illegal number of rows (${rows}). there must be at least two.");
        }

        if (cols < 2) {
            throw IllegalArgumentException("illegal number of columns (${cols}). there must be at least two.");
        }

        this.rows = rows
        this.cols = cols
    }

    public func generateGraph(target: Graph<V, E>, resultMap: ?Map<String, V>): Unit{
        let vertices : ArrayList<V> = ArrayList<V>(rows * cols)

        var cornerCtr : Int = 0
        for(i in 0..rows * cols){
            let vertex : V = target.addVertex().getOrThrow()
            vertices.append(vertex)

            let isCorner : Bool = (i == 0) || (i == (cols - 1)) || (i == (cols * (rows - 1))) || (i == ((rows * cols) - 1))
            
            if(isCorner && (resultMap.isSome())){
                cornerCtr++
                resultMap.getOrThrow().put(CORNER_VERTEX + ' ' + cornerCtr.toString() , vertex)
            }
        }

        // Iterating twice over the key set, for undirected graph edges are
        // added from upper vertices to lower, and from left to right. The
        // second addEdge call will return nothing; it will not add a the edge
        // at the opposite direction. For directed graph, edges in opposite
        // direction are also added.
        for(i in 1..= vertices.size){
            for(j in 1..= vertices.size){
                if((((i % cols) > 0) && ((i + 1) == j)) || ((i + cols) == j)){
                    target.addEdge(vertices[i-1], vertices[j-1])
                    target.addEdge(vertices[j-1], vertices[i-1])
                }
            }
        }

    }
}