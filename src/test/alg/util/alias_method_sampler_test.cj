package cjgrapht.test.alg.util

import cjgrapht.util.*
import std.random.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class AliasMethodSamplerTest {
    @TestCase
    public func test1() {
        const seed: UInt64 = 5
        let prob: Array<Float64> = [0.1, 0.2, 0.3, 0.4]
        let am = AliasMethodSampler(prob, Random(seed))

        let counts = Array<Int64>(4, item: 0)
        for (_ in 0..1000000) {
            counts[am.next()]++
        }

        @Expect(99500 <= counts[0] && counts[0] <= 100500, true)
        @Expect(199500 <= counts[1] && counts[0] <=200500, true)
        @Expect(299500 <= counts[2] && counts[2] <= 300500, true)
        @Expect(399500 <= counts[3] && counts[3] <= 400500, true)
    }

    @TestCase
    public func test2() {
        const seed: UInt64 = 17
        let prob: Array<Float64> = [0.05, 0.05, 0.05, 0.05, 0.8]
        let am = AliasMethodSampler(prob, Random(seed))

        let counts = Array<Int64>(5, item: 0)
        for (_ in 0..1000000) {
            counts[am.next()]++
        }

        @Expect(49500 <= counts[0] && counts[0] <=50500, true)
        @Expect(49500 <= counts[1] && counts[1] <=50500, true)
        @Expect(49500 <= counts[2] && counts[2] <=50500, true)
        @Expect(49500 <= counts[3] && counts[3] <=50500, true)
        @Expect(799500 <= counts[4] && counts[4] <=800500, true)
    }

    @TestCase
    public func testNonValid() {
        let _ = @ExpectThrows[IllegalArgumentException]({
            let prob: Array<Float64> = [0.5, 0.6]
            AliasMethodSampler(prob, Random(15))
        })
    }
}
