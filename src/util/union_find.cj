package cjgrapht.util

import std.collection.*

// TODO move to alg/util
public class UnionFind<T> where T <: Equatable<T> & Hashable & ToString {
    private let parentMap: HashMap<T, T>

    private let rankMap: HashMap<T, Int64>

    private var count: Int64

    public init(elements: Set<T>) {
        parentMap = HashMap<T, T>()
        rankMap = HashMap<T, Int64>()
        for (element in elements) {
            parentMap[element] = element
            rankMap[element] = 0
        }
        count = elements.size
    }

    public func addElement(element: T): Unit {
        if (parentMap.contains(element)) {
            throw IllegalArgumentException("element is already contained in UnionFind: ${element as String}")
        }
        parentMap[element] = element
        rankMap[element] = 0
        count++
    }

    protected func getParentMap(): HashMap<T, T> {
        return parentMap
    }

    protected func getRankMap(): HashMap<T, Int64> {
        return rankMap
    }

    public func find(element: T): T {
        if (!parentMap.contains(element)) {
            throw IllegalArgumentException(
                "element is not contained in this UnionFind data structure: ${element as String}")
        }

        var current: T = element
        while (true) {
            let parent: T = parentMap[current]
            if (parent == current) {
                break;
            }
            current = parent
        }
        let root: T = current

        current = element
        while (current != root) {
            let parent: T = parentMap[current]
            parentMap[current] = root
            current = parent
        }

        return root
    }

    public func union(element1: T, element2: T): Unit {
        if (!parentMap.contains(element1) || !parentMap.contains(element2)) {
            throw IllegalArgumentException("elements must be contained in given set")
        }

        let parent1: T = find(element1)
        let parent2: T = find(element2)

        if (parent1 == parent2) {
            return;
        }

        let rank1: Int64 = rankMap[parent1]
        let rank2: Int64 = rankMap[parent2]
        if (rank1 > rank2) {
            parentMap[parent2] = parent1
        } else if (rank1 < rank2) {
            parentMap[parent1] = parent2
        } else {
            parentMap[parent2] = parent1
            rankMap[parent1] = rank1 + 1
        }
        count--
    }

    public func inSameSet(element1: T, element2: T): Bool {
        return find(element1) == (find(element2))
    }

    public func numberOfSets(): Int64 {
        if (count >= 1 && count <= parentMap.size) {
            return count
        }
        throw IllegalArgumentException("Invalid count value: ${count}")
    }

    public func size(): Int64 {
        return parentMap.size
    }

    public func reset(): Unit {
        let keySet: Set<T> = HashSet<T>()
        for ((k, v) in parentMap) {
            keySet.put(k)
        }
        for (element in keySet) {
            parentMap[element] = element
            rankMap[element] = 0
        }
        count = parentMap.size
    }

    public func toString(): String {
        let setRep: HashMap<T, Set<T>> = HashMap<T, Set<T>>()
        let keySet: Set<T> = HashSet<T>()
        for ((k, v) in parentMap) {
            keySet.put(k)
        }
        for (t in keySet) {
            let representative: T = find(t)
            if (!setRep.contains(representative)) {
                setRep[representative] = HashSet<T>()
            }
            setRep[representative].put(t)
        }

        keySet.clear()
        for ((k, v) in setRep) {
            keySet.put(k)
        }
        //  使用std.collection函数模拟java流操作
        return "{" + String.join(
            keySet |>
                map {
                p: T => "{${p}:${ String.join(setRep[p] |> map{q: T => "${q}"} |> collectArray, delimiter: ",") }}"
            } |> collectArray,
            delimiter: ", "
        ) + "}"
    }
}
