package cjgrapht.graph

import std.collection.*

public class LiveIterableWrapper<E> <: Iterable<E> {
    public LiveIterableWrapper(let supplier: () -> Iterable<E>) {}

    public func iterator(): Iterator<E> {
        return supplier().iterator();
    }
}
