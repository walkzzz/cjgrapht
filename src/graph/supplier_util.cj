package cjgrapht.graph

public class SupplierUtil<T> where T <: Hashable & ToString & Equatable<T> {
    public static let DEFAULT_EDGE_SUPPLIER: () -> DefaultEdge<T> = {=> DefaultEdge<T>()}

    public static let OBJECT_SUPPLIER: () -> Object = {=> Object()}

    public static let DEFAULT_WEIGHTED_EDGE_SUPPLIER: ?() -> DefaultWeightedEdge<T> = {=> DefaultWeightedEdge<T>()}

    // TODO: createSupplier(), getThrowingSupplier(), ConstructorSupplier<T>

    public static func createObjectSupplier(): () -> Object {
        return OBJECT_SUPPLIER
    }

    public static func createDefaultEdgeSupplier(): () -> DefaultEdge<T> {
        return DEFAULT_EDGE_SUPPLIER
    }

    public static func createIntegerSupplier(): () -> Int {
        return createIntegerSupplier(0)
    }

    public static func createIntegerSupplier(start: Int): () -> Int {
        let modifiableInt: Array<Int> = [start]
        return {
            =>
            modifiableInt[0]++
            return modifiableInt[0] - 1
        }
    }

    public static func createDefaultWeightedEdgeSupplier(): () -> DefaultWeightedEdge<T> {
        // TODO
        throw Exception("Not implemented yet")
    }

    public static func createLongSupplier(): () -> Int64 {
        // TODO
        throw Exception("Not implemented yet")
    }

    public static func createLongSupplier(_: Int64): () -> Int64 {
        // TODO
        throw Exception("Not implemented yet")
    }

    public static func createStringSupplier(): () -> String {
        return createStringSupplier(0)
    }

    public static func createStringSupplier(start: Int): () -> String {
        let container : Array<Int> = [start]
        return {
            =>
            container[0]++
            return ((container[0] - 1).toString())
        }
    }

    public static func createRandomUUIDStringSupplier(): () -> String {
        // TODO
        throw Exception("Not implemented yet")
    }
}
