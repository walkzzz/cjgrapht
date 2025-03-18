package cjgrapht.alg.interfaces

import bandaid.collection.map.*
import std.collection.*

public interface VertexColoringAlgorithm<V> where V <: Equatable<V> {
    func getColoring(): Coloring<V>
}

sealed interface Coloring<V> where V <: Equatable<V> {
    func getNumberColors(): Int

    func getColors(): Map<V, Int>

    func getColorClasses(): ArrayList<Set<V>>
}

public class ColoringImpl<V> <: Coloring<V> where V <: Equatable<V> & Hashable & ToString {
    private let numberColors: Int
    private let colors: Map<V, Int>

    public ColoringImpl(colors: Map<V, Int>, numberColors: Int) {
        this.colors = colors
        this.numberColors = numberColors
    }

    public func getNumberColors(): Int {
        return numberColors
    }

    public func getColors(): Map<V, Int> {
        return colors
    }

    public func getColorClasses(): ArrayList<Set<V>> {
        let groups: Map<Int, Set<V>> = HashMap<Int, Set<V>>()

        colors
            .iterator()
            .forEach(
                {
                    item =>
                    let v: V = item[0]
                    let color: Int = item[1]
                    let g: ?Set<V> = computeIfAbsent<Int, Set<V>>(groups, color, {_ => HashSet<V>()})
                    g.getOrThrow().put(v)
                }
            )

        let classes: ArrayList<Set<V>> = ArrayList<Set<V>>(numberColors)
        classes.appendAll(groups.values())
        return classes
    }

    public func toString(): String {
        return "Coloring [number-of-colors=${numberColors}, colors=${collectHashMap<V, Int>(colors)}}]"
    }
}
