package cjgrapht.test.util

import cjgrapht.util.*
import std.unittest.*
import std.unittest.testmacro.*

@Test
public class FixedSizeIntegerQueueTest {
    @TestCase
    public func testQueue() {
        let queue = FixedSizeIntegerQueue(10)
        @Expect(true, queue.isEmpty())
        @Expect(0, queue.size())

        queue.enqueue(1)
        @Expect(false, queue.isEmpty())
        @Expect(1, queue.size())

        let v = queue.poll()
        @Expect(1, v)
        @Expect(true, queue.isEmpty())
        @Expect(0, queue.size())
        let _ = @ExpectThrows[IllegalStateException]({
            queue.poll()
        })

        queue.enqueue(2)
        @Expect(false, queue.isEmpty())
        @Expect("2 ", queue.toString())
        queue.clear()
        @Expect(true, queue.isEmpty())

        let _ = @ExpectThrows[IndexOutOfBoundsException]({
            let queue1=FixedSizeIntegerQueue(2)
            queue1.enqueue(1)
            queue1.enqueue(2)
            queue1.enqueue(3)
        })

        let _ = @ExpectThrows[IllegalArgumentException]({
            let queue2=FixedSizeIntegerQueue(0)
        })
    }
}
