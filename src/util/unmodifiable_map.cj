package cjgrapht.util

import std.collection.*

public interface UnmodifiableMap<K, V> <: Map<K, V> where K <: Equatable<K> {
    func clear() {
        throw UnsupportedException("The map is unmodifiable")
    }

    func put(_: K, _: V): ?V {
        throw UnsupportedException("The map is unmodifiable")
    }

    func putAll(_: Collection<(K, V)>) {
        throw UnsupportedException("The map is unmodifiable")
    }

    func remove(_: K) {
        throw UnsupportedException("The map is unmodifiable")
    }

    func removeAll(_: Collection<K>) {
        throw UnsupportedException("The map is unmodifiable")
    }

    func removeIf(_: (K, V) -> Bool) {
        throw UnsupportedException("The map is unmodifiable")
    }

    func clone(): Map<K, V> {
        throw UnsupportedException("This operation is currently unsuppored")
    }

    static func from(m: Map<K, V>): UnmodifiableMap<K, V> {
        return MapAsUnmodifiableMap<K, V>(m)
    }
}

public class MapAsUnmodifiableMap<K, V> <: UnmodifiableMap<K, V> where K <: Equatable<K> {
    public MapAsUnmodifiableMap(let map: Map<K, V>) {
    }

    public operator func [](k: K): V {
        return map[k]
    }

    public operator func [](_: K, value!: V): Unit {
        let _ = value // avoid warning
    }

    public func get(k: K): Option<V> {
        return map[k]
    }

    public func keys(): EquatableCollection<K> {
        return map.keys()
    }

    public func values(): Collection<V> {
        return map.values()
    }

    public func isEmpty(): Bool {
        return map.isEmpty()
    }

    public func iterator(): Iterator<(K, V)> {
        return map.iterator()
    }

    public prop size: Int64 {
        get() {
            return map.size
        }
    }

    public func contains(k: K): Bool {
        return map.contains(k)
    }

    public func containsAll(k: Collection<K>): Bool {
        return map.containsAll(k)
    }
}
