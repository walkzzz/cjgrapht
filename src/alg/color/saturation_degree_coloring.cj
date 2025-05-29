package cjgrapht.alg.color

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*
import std.core.*

public class SaturationDegreeColoring<V, E> <: VertexColoringAlgorithm<V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString {
    private let graph: Graph<V, E>

    public SaturationDegreeColoring(graph: Graph<V, E>) {
        this.graph = graph
    }

    public func getColoring(): Coloring<V> {
        let n: Int = graph.vertexSet().size
        var maxColor: Int64 = -1
        let colors: Map<V, Int> = HashMap<V, Int>(Int64(Float64(n) / 0.75f64 + 1.0f64))
        let adjColors: Map<V, Set<Int64>> = HashMap<V, Set<Int64>>(Int64(Float64(n) / 0.75f64 + 1.0f64))
        let saturation: Map<V, Int> = HashMap<V, Int>(Int64(Float64(n) / 0.75f64 + 1.0f64))
        var maxDegree: Int64 = 0
        let degree: Map<V, Int> = HashMap<V, Int>(Int64(Float64(n) / 0.75f64 + 1.0f64))

        for (v in graph.vertexSet()) {
            var d = graph.edgesOf(v).size;
            degree.put(v, d);
            maxDegree = max(maxDegree, d)
            adjColors.put(v, HashSet<Int64>())
            saturation.put(v, 0)
        }

        let heap: Heap<V> = Heap(n, DSaturComparator<V>(saturation, degree))
        let handles: Map<V, HeapHandle<V>> = HashMap<V, HeapHandle<V>>()

        for (v in graph.vertexSet()) {
            handles.put(v, HeapHandle<V>(v))
        }
        heap.bulkInsert(handles.values().toArray())
        while (heap.Size() > 0) {
            let v: V = heap.deleteMin().vertex
            let used: Set<Int64> = adjColors[v]
            var c: Int64 = 0
            while (used.contains(c)) {
                c++
            }
            maxColor = max(maxColor, c)
            colors.put(v, c)
            adjColors.remove(v)

            for (e in graph.edgesOf(v)) {
                let u: V = Graphs.getOppositeVertex(graph, e, v);
                if (!colors.contains(u)) {
                    let uSaturation: Int64 = saturation[u]
                    let uAdjColors: Set<Int64> = adjColors[u]
                    let uHandle: HeapHandle<V> = handles[u]

                    if (uAdjColors.contains(c)) {
                        heap.delete(uHandle)
                        degree.put(u, degree[u] - 1);
                        heap.insert(uHandle)
                    } else {
                        uAdjColors.put(c)
                        saturation.put(u, uSaturation + 1)
                        degree.put(u, degree[u] - 1)
                        heap.fixup(uHandle)
                    }
                }
            }
        }
        return ColoringImpl<V>(colors, maxColor + 1);
    }
}

private class DSaturComparator<V> where V <: Equatable<V> & ToString & Hashable {
    let saturation: Map<V, Int64>
    let degree: Map<V, Int64>

    public DSaturComparator(saturation: Map<V, Int64>, degree: Map<V, Int>) {
        this.saturation = saturation
        this.degree = degree
    }

    public func compare(o1: V, o2: V): Int {
        let sat1: Int64 = saturation[o1]
        let sat2: Int64 = saturation[o2]

        if (sat1 > sat2) {
            return -1;
        } else if (sat1 < sat2) {
            return 1;
        } else {
            if (degree[o1] < degree[o2]) {
                return 1;
            } else if (degree[o1] == degree[o2]) {
                return 0
            } else {
                return -1
            }
        }
    }
}

private class HeapHandle<V> where V <: Equatable<V> & ToString & Hashable {
    var index: Int64
    let vertex: V

    public init(vertex: V) {
        this.vertex = vertex
        this.index = -1
    }
}

private class Heap<V> where V <: Equatable<V> & ToString & Hashable {
    let comparator: DSaturComparator<V>
    private var size: Int64
    private var array: Array<HeapHandle<V>>

    public Heap(capacity: Int64, comparator: DSaturComparator<V>) {
        this.comparator = comparator
        this.size = 0
        this.array = Array<HeapHandle<V>>(capacity + 1, {_ => HeapHandle<V>(unsafe{zeroValue<V>()})})
    }

    func fixdown(k: Int64): Unit {
        var k1 = k;
        let h: HeapHandle<V> = array[k1]

        while (2 * k <= size) {
            var j = 2 * k;
            if (j < size &&
                comparator.compare(array[j].vertex,
                array[j + 1].vertex) > 0) {
                j++;
            }
            if (comparator.compare(h.vertex, array[j].vertex) <= 0) {
                break;
            }
            array[k1] = array[j]
            k1 = j
        }
        array[k1] = h
        h.index = k1
    }

    func fixup(k: Int64): Unit {
        var k1 = k;
        let h: HeapHandle<V> = array[k1]

        while (k1 > 1 && comparator.compare(array[k1 / 2].vertex, h.vertex) > 0) {
            array[k1] = array[k1 / 2]
            array[k1].index = k1
            k1 /= 2
        }
        array[k1] = h
        h.index = k1
    }

    func forceFixup(k: Int64): Unit {
        var k1 = k;
        let h: HeapHandle<V> = array[k1]

        while (k1 > 1) {
            array[k1] = array[k1 / 2]
            array[k1].index = k1
            k1 /= 2
        }
        array[k1] = h
        h.index = k1
    }

    public func deleteMin(): HeapHandle<V> {
        let result: HeapHandle<V> = array[1]
        if (size == 1) {
            array[1] = unsafe{zeroValue<HeapHandle<V>>()}
            size = 0
        } else {
            array[1] = array[size]
            array[size] =unsafe{zeroValue<HeapHandle<V>>()}
            size--
            var k1 = 1
            let h: HeapHandle<V> = array[k1]
            while (2 * k1 <= size) {
                var j = 2 * k1
                if (j < size &&
                    comparator.compare(array[j].vertex,
                    array[j + 1].vertex) > 0) {
                    j++
                }
                if (comparator.compare(h.vertex, array[j].vertex) <= 0) {
                    break
                }
                array[k1] = array[j]
                array[k1].index = k1
                k1 = j
            }
            array[k1] = h
            h.index = k1
        }
        result.index = -1
        return result
    }

    public func Size(): Int64 {
        return size
    }

    public func fixup(handle: HeapHandle<V>): Unit {
        let h: HeapHandle<V> = array[handle.index]
        while (handle.index > 1 &&
                comparator.compare(array[handle.index / 2].vertex, h.vertex) > 0) {
            array[handle.index] = array[handle.index / 2]
            array[handle.index].index = handle.index
            handle.index /= 2
        }
        array[handle.index] = h
        h.index = handle.index
    }

    public func delete(handle: HeapHandle<V>): Unit {
        let h: HeapHandle<V> = array[handle.index]

        while (handle.index > 1) {
            array[handle.index] = array[handle.index / 2]
            array[handle.index].index = handle.index
            handle.index /= 2
        }
        array[handle.index] = h
        h.index = handle.index
        deleteMin();
    }

    public func insert(handle: HeapHandle<V>): Unit {
        size++;
        array[size] = handle
        handle.index = size
        var k = size
        let h: HeapHandle<V> = array[k]
        while (k > 1 && comparator.compare(array[k / 2].vertex, h.vertex) > 0) {
            array[k] = array[k / 2]
            array[k].index = k
            k /= 2
        }
        array[k] = h
        h.index = k
    }

    public func bulkInsert(handles: Array<HeapHandle<V>>): Unit {
        var i: Int64 = 0
        while (i < handles.size) {
            size++;
            array[size] = handles[i]
            handles[i].index = size
            i++
        }
        i = size / 2
        while (i > 0) {
            let h: HeapHandle<V> = array[i]
            while (2 * i <= size) {
                var j = 2 * i
                if (j < size &&
                    comparator.compare(array[j].vertex,
                    array[j + 1].vertex) > 0) {
                    j++
                }
                if (comparator.compare(h.vertex, array[j].vertex) <= 0) {
                    break
                }
                array[i] = array[j]
                i = j
            }
            array[i] = h
            h.index = i
            i--
        }
    }
}
