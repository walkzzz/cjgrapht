package cjgrapht.util

public class FixedSizeIntegerQueue {
    private let vs: Array<Int>
    private var i: Int = 0
    private var n: Int = 0

    public FixedSizeIntegerQueue(capacity: Int) {
        if (capacity <= 0) {
            throw IllegalArgumentException("Capacity must be positive")
        }
        vs = Array<Int>(capacity, item: 0)
    }

    public func enqueue(e: Int): Unit {
        if (n >= vs.size) {
            throw IndexOutOfBoundsException("Index out of range")
        }
        vs[n] = e
        n += 1
    }

    public func isEmpty(): Bool {
        return i == n
    }

    public func poll(): Int {
        if (isEmpty()) {
            throw IllegalStateException("Container is empty")
        }
        let num = vs[i]
        i++
        return num
    }

    public func size(): Int {
        return n - i
    }

    public func clear(): Unit {
        i = 0
        n = 0
    }

    public func toString(): String {
        let s = StringBuilder()
        for (j in i..n) {
            s.append(vs[j], " ")
        }
        return s.toString()
    }
}
