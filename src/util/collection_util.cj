package cjgrapht.util

import std.collection.*
import std.core

public class CollectionUtil {
    private CollectionUtil() {}

    public static func newHashMapWithExpectedSize<E, V>(expceptedSize: Int64) where E <: Equatable<E> & Hashable {
        return HashMap<E, V>(capacityForSize(expceptedSize))
    }

    public static func newHashSetWithExpectedSize<T>(exceptedSize: Int64) where T <: Equatable<T> & Hashable {
        return HashSet<T>(capacityForSize(exceptedSize));
    }

    public static func newLinkedHashMapWithExpectedSize(): Unit {
        // TODO
        throw Exception("Not implemented , because cangji(0.53.18) doesn't have LinkedHashMap")
    }

    public static func newLinkedHashSetWithExpectedSize(): Unit {
        // TODO
        throw Exception("Not implemented , because cangji(0.53.18) doesn't have LinkedHashSet")
    }

    private static func capacityForSize(size: Int64): Int64 {
        // consider default load factor 0.75f of HashMap
        let a: Float64 = 0.75;
        let b: Float64 = 1.0;
        // let HashMap limit it if it's too large
        return Int64(Float64(size) / a + b);
    }
    
    public static func getElement<E>(iterable: Iterable<E>, index: Int64): E {
        var it = iterable.iterator();
        var i = 0;
        while (i < index) {
            match (it.next()) {
                case Some(it) => i++
                case None => throw IndexOutOfBoundsException("index out of bound Exception");
            }
        }
        return collectArray(it)[0];
    }
}
