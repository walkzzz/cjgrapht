package cjgrapht.graph

public interface GraphType {
    func isDirected(): Bool

    func isUndirected(): Bool

    func isMixed(): Bool

    func isAllowingMultipleEdges(): Bool

    func isAllowingSelfLoops(): Bool

    func isAllowingCycles(): Bool

    func isWeighted(): Bool

    func isSimple(): Bool

    func isPseudograph(): Bool

    func isMultigraph(): Bool

    func isModifiable(): Bool

    func asDirected(): GraphType

    func asUndirected(): GraphType

    func asMixed(): GraphType

    func asUnweighted(): GraphType

    func asWeighted(): GraphType

    func asModifiable(): GraphType

    func asUnmodifiable(): GraphType
}
