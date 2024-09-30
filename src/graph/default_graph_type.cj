package cjgrapht.graph

public class DefaultGraphType <: GraphType {
    private let _directed: Bool
    private let _undirected: Bool
    private let _selfLoops: Bool
    private let _multipleEdges: Bool
    private let _weighted: Bool
    private let _allowsCycles: Bool
    private let _modifiable: Bool

    DefaultGraphType(directed: Bool, undirected: Bool, selfLoops: Bool, multipleEdges: Bool, weighted: Bool,
        allowsCycles: Bool, modifiable: Bool) {
        this._directed = directed
        this._undirected = undirected
        this._selfLoops = selfLoops
        this._multipleEdges = multipleEdges
        this._weighted = weighted
        this._allowsCycles = allowsCycles
        this._modifiable = modifiable
    }

    public func isDirected(): Bool {
        return _directed && !_undirected
    }

    public func isUndirected(): Bool {
        return _undirected && !_directed
    }

    public func isMixed(): Bool {
        return _undirected && _directed
    }

    public func isAllowingMultipleEdges(): Bool {
        return _multipleEdges
    }

    public func isAllowingSelfLoops(): Bool {
        return _selfLoops
    }

    public func isWeighted(): Bool {
        return _weighted
    }

    public func isAllowingCycles(): Bool {
        return _allowsCycles
    }

    public func isModifiable(): Bool {
        return _modifiable
    }

    public func isSimple(): Bool {
        return !isAllowingMultipleEdges() && !isAllowingSelfLoops()
    }

    public func isPseudograph(): Bool {
        return isAllowingMultipleEdges() && isAllowingSelfLoops()
    }

    public func isMultigraph(): Bool {
        return isAllowingMultipleEdges() && !isAllowingSelfLoops()
    }

    public func asDirected(): GraphType {
        return DefaultGraphTypeBuilder(this).directed().build()
    }

    public func asUndirected(): GraphType {
        return DefaultGraphTypeBuilder(this).undirected().build()
    }

    public func asMixed(): GraphType {
        return DefaultGraphTypeBuilder(this).mixed().build()
    }

    public func asUnweighted(): GraphType {
        return DefaultGraphTypeBuilder(this).weighted(false).build()
    }

    public func asWeighted(): GraphType {
        return DefaultGraphTypeBuilder(this).weighted(true).build()
    }

    public func asModifiable(): GraphType {
        return DefaultGraphTypeBuilder(this).modifiable(true).build()
    }

    public func asUnmodifiable(): GraphType {
        return DefaultGraphTypeBuilder(this).modifiable(false).build()
    }

    public static func builder(): DefaultGraphTypeBuilder {
        return DefaultGraphTypeBuilder()
    }

    public static func directedPseudograph(): DefaultGraphType {
        return DefaultGraphTypeBuilder().directed().allowSelfLoops(true).allowMultipleEdges(true).weighted(false).build(
        );
    }
}

public class DefaultGraphTypeBuilder {
    private var _directed: Bool
    private var _undirected: Bool
    private var _allowSelfLoops: Bool
    private var _allowMultipleEdges: Bool
    private var _weighted: Bool
    private var _allowCycles: Bool
    private var _modifiable: Bool

    public init() {
        this._directed = false
        this._undirected = true
        this._allowSelfLoops = true
        this._allowMultipleEdges = true
        this._weighted = false
        this._allowCycles = true
        this._modifiable = true
    }

    public init(`type`: GraphType) {
        this._directed = `type`.isDirected() || `type`.isMixed()
        this._undirected = `type`.isUndirected() || `type`.isMixed()
        this._allowSelfLoops = `type`.isAllowingSelfLoops()
        this._allowMultipleEdges = `type`.isAllowingMultipleEdges()
        this._weighted = `type`.isWeighted()
        this._allowCycles = `type`.isAllowingCycles()
        this._modifiable = `type`.isModifiable()
    }

    public init(directed: Bool, undirected: Bool) {
        if (!directed && !undirected) {
            throw Exception("At least one of directed or undirected must be true")
        }
        this._directed = directed
        this._undirected = undirected
        this._allowSelfLoops = true
        this._allowMultipleEdges = true
        this._weighted = false
        this._allowCycles = true
        this._modifiable = true
    }

    public func directed(): DefaultGraphTypeBuilder {
        this._directed = true
        this._undirected = false
        return this
    }

    public func undirected(): DefaultGraphTypeBuilder {
        this._directed = false
        this._undirected = true
        return this
    }

    public func mixed(): DefaultGraphTypeBuilder {
        this._directed = true
        this._undirected = true
        return this
    }

    public func allowSelfLoops(value: Bool): DefaultGraphTypeBuilder {
        this._allowSelfLoops = value
        return this
    }

    public func allowMultipleEdges(value: Bool): DefaultGraphTypeBuilder {
        this._allowMultipleEdges = value
        return this
    }

    public func weighted(value: Bool): DefaultGraphTypeBuilder {
        this._weighted = value
        return this
    }

    public func allowCycles(value: Bool): DefaultGraphTypeBuilder {
        this._allowCycles = value
        return this
    }

    public func modifiable(value: Bool): DefaultGraphTypeBuilder {
        this._modifiable = value
        return this
    }

    public func build(): DefaultGraphType {
        return DefaultGraphType(
            _directed,
            _undirected,
            _allowSelfLoops,
            _allowMultipleEdges,
            _weighted,
            _allowCycles,
            _modifiable
        )
    }
}
