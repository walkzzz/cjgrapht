package cjgrapht.alg.color

import cjgrapht.alg.interfaces.*
import cjgrapht.graph.*
import std.collection.*
import std.math.*
import std.sort.*

public class ColorRefinementAlgorithm<V, E> <: VertexColoringAlgorithm<V> where V <: Equatable<V> & ToString & Hashable,
    E <: Equatable<E> & ToString {
    private let graph: Graph<V, E>
    private let alpha: Coloring<V>

    public init(graph: Graph<V, E>, alpha: Coloring<V>) {
        this.graph = graph
        this.alpha = alpha
        if (!isAlphaConsistent(alpha, graph)) {
            throw IllegalArgumentException("alpha is not a valid surjective l-coloring for the given graph.")
        }
    }

    public init(graph: Graph<V, E>) {
        this(graph, getDefaultAlpha(graph.vertexSet()))
    }

    public override func getColoring(): Coloring<V> {
        let rep: ColoringRepresentation<V, E> = ColoringRepresentation(graph, alpha)
        let refineStack: ArrayList<Int64> = getSortedStack(alpha)

        while (!refineStack.isEmpty()) {
            let currentColor = refineStack[0]
            refineStack.remove(0)

            let adjacentColors: Set<Int64> = calculateColorDegrees(currentColor, rep)

            let list = adjacentColors |> filter {c => rep.minColorDegree[c] < rep.maxColorDegree[c]} |> collectArrayList
            list.sort(stable: true)
            for (color in list) {
                splitUpColor(color, refineStack, rep)
            }

            cleanupColorDegrees(adjacentColors, rep)
        }

        return ColoringImpl<V>(rep.coloring, rep.coloring.size)
    }

    private func calculateColorDegrees(refiningColor: Int64, rep: ColoringRepresentation<V, E>): Set<Int64> {
        let n = graph.vertexSet().size
        let adjacentColors: Set<Int64> = HashSet<Int64>(n)

        for (v in rep.colorClasses[refiningColor]) {
            let inNeighborhood: Set<V> = graph.incomingEdgesOf(v) |> map {
                e => Graphs.getOppositeVertex(graph, e, v)
            } |> collectHashSet

            for (w in inNeighborhood) {
                rep.colorDegree[w] = rep.colorDegree[w] + 1
                if (rep.colorDegree[w] == 1) {
                    rep.positiveDegreeColorClasses[rep.coloring[w]].append(w)
                }
                adjacentColors.put(rep.coloring[w])

                if (rep.colorDegree[w] > rep.maxColorDegree[rep.coloring[w]]) {
                    rep.maxColorDegree[rep.coloring[w]] = rep.colorDegree[w]
                }
            }
        }

        for (c in adjacentColors) {
            if (rep.colorClasses[c].size != rep.positiveDegreeColorClasses[c].size) {
                rep.minColorDegree[c] = 0
            } else {
                rep.minColorDegree[c] = rep.maxColorDegree[c]
                for (v in rep.positiveDegreeColorClasses[c]) {
                    if (rep.colorDegree[v] < rep.minColorDegree[c]) {
                        rep.minColorDegree[c] = rep.colorDegree[v]
                    }
                }
            }
        }

        return adjacentColors
    }

    private func cleanupColorDegrees(adjacentColors: Set<Int64>, rep: ColoringRepresentation<V, E>): Unit {
        for (c in adjacentColors) {
            for (v in rep.positiveDegreeColorClasses[c]) {
                rep.colorDegree[v] = 0
            }
            rep.maxColorDegree[c] = 0
            rep.positiveDegreeColorClasses[c] = ArrayList<V>()
        }
    }

    private func splitUpColor(color: Int64, refineStack: ArrayList<Int64>, rep: ColoringRepresentation<V, E>): Unit {
        let positiveDegreeColorClasses: ArrayList<V> = rep.positiveDegreeColorClasses[color]
        let maxColorDegree: Int64 = rep.maxColorDegree[color]

        let numColorDegree = Array<Int64>(maxColorDegree + 1, item: 0)
        numColorDegree[0] = rep.colorClasses[color].size - positiveDegreeColorClasses.size

        for (v in positiveDegreeColorClasses) {
            let degree = rep.colorDegree[v]
            numColorDegree[degree] += 1
        }

        var maxColorDegreeIndex = 0
        for (i in 1..=maxColorDegree) {
            if (numColorDegree[i] > numColorDegree[maxColorDegreeIndex]) {
                maxColorDegreeIndex = i
            }
        }

        let newMapping = Array<Int64>(maxColorDegree + 1, item: 0)
        let isCurrentColorInStack: Bool = refineStack.contains(color)
        for (i in 0..=maxColorDegree) {
            if (numColorDegree[i] >= 1) {
                if (i == rep.minColorDegree[color]) {
                    newMapping[i] = color // keep current color

                    if (!isCurrentColorInStack && maxColorDegreeIndex != i) {
                        refineStack.insert(0, newMapping[i]);
                    }
                } else {
                    rep.lastUsedColor++
                    newMapping[i] = rep.lastUsedColor // new color

                    if (isCurrentColorInStack || i != maxColorDegreeIndex) {
                        refineStack.insert(0, newMapping[i]);
                    }
                }
            }
        }

        // Update colors classes if some color has changed
        for (v in positiveDegreeColorClasses) {
            let value: Int64 = newMapping[rep.colorDegree[v]];
            if (value != color) {
                var targetIndex = 0
                for (i in 0..rep.colorClasses[color].size) {
                    if (rep.colorClasses[color][i] == v) {
                        targetIndex = i
                        break
                    }
                }
                rep.colorClasses[color].remove(targetIndex);
                rep.colorClasses[value].append(v);
                rep.coloring[v] = value
            }
        }
    }

    private func isAlphaConsistent(alpha: Coloring<V>, graph: Graph<V, E>): Bool {
        if (alpha.getColors().size != graph.vertexSet().size) {
            return false
        }

        if (alpha.getColorClasses().size != alpha.getNumberColors()) {
            return false;
        }

        for (v in graph.vertexSet()) {
            if (!alpha.getColors().contains(v)) {
                return false;
            }

            let currentColor: Int64 = alpha.getColors()[v];
            if (currentColor + 1 > alpha.getNumberColors() || currentColor < 0) {
                return false;
            }
        }
        return true;
    }

    private static func getDefaultAlpha(vertices: Set<V>): Coloring<V> {
        let alpha = HashMap<V, Int64>()
        for (v in vertices) {
            alpha[v] = 0
        }
        return ColoringImpl<V>(alpha, 1)
    }

    private func getSortedStack(alpha: Coloring<V>): ArrayList<Int64> {
        let numberColors: Int64 = alpha.getNumberColors()
        let stack = ArrayList<Int64>(graph.vertexSet().size)

        // for (i in numberColors-1 ..= 0 : -1) {
        //     stack.prepend(i)
        // }
        // 逆序头插就相当于顺序尾插
        for (i in 0..=numberColors - 1) {
            stack.append(i)
        }
        return stack
    }
}

protected class ColoringRepresentation<V, E> where V <: Equatable<V> & ToString & Hashable, E <: Equatable<E> & ToString {
    protected let colorClasses: ArrayList<ArrayList<V>>
    protected let positiveDegreeColorClasses: ArrayList<ArrayList<V>>
    protected let maxColorDegree: Array<Int64>
    protected let minColorDegree: Array<Int64>

    protected let colorDegree: Map<V, Int64>
    protected let coloring: Map<V, Int64>
    protected var lastUsedColor: Int64

    public init(graph: Graph<V, E>, alpha: Coloring<V>) {
        let n = graph.vertexSet().size
        this.colorClasses = ArrayList<ArrayList<V>>(n)
        this.positiveDegreeColorClasses = ArrayList<ArrayList<V>>(n)
        this.maxColorDegree = Array<Int64>(n, item: 0)
        this.minColorDegree = Array<Int64>(n, item: 0)
        this.colorDegree = HashMap<V, Int64>()
        this.coloring = HashMap<V, Int64>()

        for (_ in 0..n) {
            colorClasses.append(ArrayList<V>())
            positiveDegreeColorClasses.append(ArrayList<V>())
        }

        for (v in graph.vertexSet()) {
            colorClasses[alpha.getColors()[v]].append(v)
            colorDegree[v] = 0
            coloring[v] = alpha.getColors()[v]
        }

        lastUsedColor = alpha.getNumberColors() - 1
    }
}
