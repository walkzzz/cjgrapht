package cjgrapht.test.util

import cjgrapht.util.*
import std.collection.*
import std.unittest.*
import std.unittest.mock.*
import std.unittest.mock.mockmacro.*
import std.unittest.testmacro.*

@Test
public class collectionUtilTest {
    let num1 = 5;
    let num2 = 6;
    let num3 = 7;
    let size1 = 7;
    let size2 = 9;
    let size3 = 10;

    @TestCase
    public func testNewHashMapWithExpectedSize(): Unit {
        let map1 = CollectionUtil.newHashMapWithExpectedSize<String, Int64>(num1);
        let map2 = CollectionUtil.newHashMapWithExpectedSize<Int64, String>(num2);
        let map3 = CollectionUtil.newHashMapWithExpectedSize<Int64, String>(num3);
        map1["hello"] = 1
        map2[0] = "nice"
        map3[0] = "cj"
        @Expect(map1.capacity() == size1 && map1["hello"] == 1)
        @Expect(map2.capacity() == size2 && map2[0] == "nice")
        @Expect(map3.capacity() == size3 && map3[0] == "cj")
    }

    @TestCase
    public func testNewHashSetWithExpectedSize(): Unit {
        let set1 = CollectionUtil.newHashSetWithExpectedSize<Int64>(num1);
        let set2 = CollectionUtil.newHashSetWithExpectedSize<Int64>(num2);
        let set3 = CollectionUtil.newHashSetWithExpectedSize<Int64>(num3);
        @Expect(set1.capacity() == size1)
        @Expect(set2.capacity() == size2)
        @Expect(set3.capacity() == size3)
    }

    @TestCase
    public func testNewLinkedHashSetWithExpectedSize(): Unit {
        let _ = @ExpectThrows(CollectionUtil.newLinkedHashSetWithExpectedSize())
    }

    @TestCase
    public func testNewLinkedHashMapWithExpectedSize(): Unit {
        let _ = @ExpectThrows(CollectionUtil.newLinkedHashMapWithExpectedSize())
    }

    @TestCase
    public func testGetElement(): Unit {
        let arr = ArrayList<Int64>([1, 2, 3]);
        let it1 = arr.iterator();
        let result1 = CollectionUtil.getElement<Int64>(it1, 0);
        let it2 = arr.iterator();
        let result2 = CollectionUtil.getElement<Int64>(it2, 1);
        let it3 = arr.iterator();
        let result3 = CollectionUtil.getElement<Int64>(it3, 2);
        @Expect(result1 == arr[0])
        @Expect(result2 == arr[1])
        @Expect(result3 == arr[2])
    }
}
