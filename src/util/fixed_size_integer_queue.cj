package cjgrapht.util

public class FixedSizeIntegerQueue {
    private let vs: Array<Int>
    private var i: Int = 0
    private var n: Int = 0

    public FixedSizeIntegerQueue(capacity: Int) {
        if (capacity <= 1) {
            throw IllegalArgumentException("Capacity must be greater than 1")
        }
        vs = Array<Int>(capacity, item: 0)
    }

    public func enqueue(e: Int): Unit {
        if ((n + 1) % vs.size == i) {
            throw IndexOutOfBoundsException("Queue is full")
        }
        vs[n] = e
        n = (n + 1) % vs.size
    }

    public func isEmpty(): Bool {
        return i == n
    }

    public func poll(): Int {
        if (isEmpty()) {
            throw IllegalStateException("Container is empty")
        }
        let num = vs[i]
        i = (i + 1) % vs.size
        return num
    }

    public func size(): Int {
       if (n >= i) {
            return n - i
        } else {
            return vs.size - i + n
        }
    }

    public func clear(): Unit {
        i = 0
        n = 0
    }

    public func toString(): String {
        let s = StringBuilder()
        var j = i
        while (j != n) {
            s.append(vs[j], " ")
            j = (j + 1) % vs.size
        }
        return s.toString()
    }
}

