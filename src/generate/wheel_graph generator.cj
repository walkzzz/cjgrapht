package cjgrapht.generate

import cjgrapht.graph.*
import std.collection.*

public class WheelGraphGenerator<V, E> <: GraphGenerator<V, E, V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString & Hashable {

    public static const HUB_VERTEX: String = "Hub Vertex";

    private let inwardSpokes: Bool;
    private let size: Int64;

    public init(size: Int64){
        if(size < 0){
            throw IllegalArgumentException("must be non-negative")
        }
        this.size = size;
        this.inwardSpokes = true;
    }

    public init(size: Int64, inwardSpokes: Bool) {
        if(size < 0){
            throw IllegalArgumentException("must be non-negative")
        }
        this.size = size;
        this.inwardSpokes = inwardSpokes;
    }

    public func generateGraph(target: Graph<V, E>, resultMap: ?Map<String, V>): Unit {
        // A little trickery to intercept the rim generation. This is
        // necessary since target may be initially non-empty, meaning we can't
        // rely on its vertex set after the rim is generated.
        let rim: ArrayList<V> = ArrayList<V>();
        let initialSupplier: ?() -> V = target.getVertexSupplier();
        
        let rimVertexSupplier: ?() -> V = {=>  
                let vertex: V = initialSupplier.getOrThrow()();
                rim.append(vertex);
                return vertex;
            }
        
        let targetWithRimVertexSupplier: Graph<V, E> = GraphDelegator<V, E>(target, 
            rimVertexSupplier, None);

        RingGraphGenerator<V, E>(size - 1).generateGraph(targetWithRimVertexSupplier, resultMap);

        let hubVertex = target.addVertex().getOrThrow();

        if(resultMap.isSome()){
            resultMap.getOrThrow().put(HUB_VERTEX, hubVertex);
        }

        for(rimVertex in rim){
            if(inwardSpokes){
                target.addEdge(rimVertex, hubVertex);
            }else{
                target.addEdge(hubVertex, rimVertex);
            }
        }
    };
}
