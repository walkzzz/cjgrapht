package cjgrapht.graph

public class IntrusiveEdgeException<V> <: Exception where V <: ToString {
    public IntrusiveEdgeException(source: V, target: V) {
        super("Edge already associated with source <${source}> and target <${target}>")
    }
}
