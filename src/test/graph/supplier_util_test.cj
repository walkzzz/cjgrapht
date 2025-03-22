package cjgrapht.test.graph

import cjgrapht.graph.*
import std.collection.*
import std.unittest.*
import std.unittest.testmacro.*


@Test
public class SupplierUtilTest {
    private static let TESTED_SUPPLIED_VALUES: Int = 5

    @TestCase
    public func testDEFAULT_EDGE_SUPPLIER(): Unit {
        let supplier: () -> DefaultEdge<String> = SupplierUtil<String>.DEFAULT_EDGE_SUPPLIER

        let suppliedValues: Set<DefaultEdge<String>> = HashSet<DefaultEdge<String>>()
        while (suppliedValues.size < TESTED_SUPPLIED_VALUES) {
            let value = supplier()
            @Expect(!suppliedValues.contains(value))
            suppliedValues.put(value)
        }
    }

    @TestCase
    public func testCreateDefaultEdgeSupplier(): Unit {
        let supplier: () -> DefaultEdge<String> = SupplierUtil<String>.createDefaultEdgeSupplier()

        let suppliedValues: Set<DefaultEdge<String>> = HashSet<DefaultEdge<String>>()
        while (suppliedValues.size < TESTED_SUPPLIED_VALUES) {
            let value = supplier()
            @Expect(!suppliedValues.contains(value))
            suppliedValues.put(value)
        }
    }

    @TestCase
    public func testCreateIntegerSupplier(): Unit {
        let supplier = SupplierUtil<String>.createIntegerSupplier()

        let exceptedValues = [0, 1, 2, 3, 4]

        let suppliedValues = HashSet<Int>()

        for (i in exceptedValues) {
            let value = supplier()
            @Expect(value == i)
            @Expect(!suppliedValues.contains(value))
            suppliedValues.put(value)
        }
    }

    @TestCase
    public func testCreateIntegerSupplierInt(): Unit {
        let supplier = SupplierUtil<String>.createIntegerSupplier(4)

        let exceptedValues = [4, 5, 6, 7]

        let suppliedValues = HashSet<Int>()

        for (i in exceptedValues) {
            let value = supplier()
            @Expect(value == i)
            @Expect(!suppliedValues.contains(value))
            suppliedValues.put(value)
        }
    }

    @TestCase
    public func testCreateStringSupplier(): Unit {
        let supplier = SupplierUtil<String>.createStringSupplier()

        let exceptedValues = ["0","1","2","3","4"]

        let suppliedValues = HashSet<String>()

        for(i in exceptedValues) {
            let value = supplier()
            @Expect(value == i)
            @Expect(!suppliedValues.contains(value))
            suppliedValues.put(value)
        }
    }

    @TestCase
    public func testCreateStringSupplierInt(): Unit {
        let supplier = SupplierUtil<String>.createStringSupplier(4)

        let exceptedValues = ["4", "5", "6", "7"]

        let suppliedValues = HashSet<String>()

        for(i in exceptedValues) {
            let value = supplier()
            @Expect(value == i)
            @Expect(!suppliedValues.contains(value))
            suppliedValues.put(value)
        }
    }

    // TODO: testAllPredefinedPublicSupplieres, testCreateSupplier, testCreateSupplier_classWithoutNoArgumentConstructor

    // TODO: testCreateDefaultWeightedEdgeSupplier, testCreateLongSupplier, testCreateLongSupplierLong, testCreateStringSupplier

    // TODO: testCreateStringSupplierInt, testCreateRandomUUIDStringSupplier, testSupplier
}
