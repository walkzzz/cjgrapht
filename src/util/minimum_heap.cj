package cjgrapht.util

import std.collection.*

public class MinimumHeap<T> {
    private var heap: ArrayList<T>
    private let comparator: (T, T) -> Int64

    // 构造函数，传入比较函数
    public init(comparator: (T, T) -> Int64) {
        heap = ArrayList<T>()
        this.comparator = comparator
    }

    public func size(): Int {
        return heap.size
    }

    public func isEmpty(): Bool {
        return heap.isEmpty()
    }

    public func peek(): ?T {
        if (isEmpty()) {
            return None
        }
        return heap[0]
    }

    public func insert(value: T) {
        heap.append(value)
        siftUp(heap.size - 1)
    }

    public func remove(value: T): Bool {
        var index: ?Int64 = None // 记录待删除元素的索引

        // 用 comparator 查找 value 在堆中的索引
        for (i in 0..heap.size) {
            if (comparator(heap[i], value) == 0) { // 使用 comparator 判断相等
                index = i
                break
            }
        }

        if (index.isNone()) {
            return false // 没找到
        }

        let idx = index.getOrThrow()
        let lastIndex = heap.size - 1

        if (idx != lastIndex) {
            swap(idx, lastIndex) // 交换要删除的元素和最后一个元素
        }

        heap.remove(lastIndex) // 删除最后一个元素

        if (idx < heap.size) {
            siftUp(idx)
            siftDown(idx)
        }

        return true
    }

    public func removeAt(index: Int64): Bool {
        if (index < 0 || index >= heap.size) {
            return false // 索引超出范围
        }

        let lastIndex = heap.size - 1

        if (index != lastIndex) {
            swap(index, lastIndex) // 交换要删除的元素和最后一个元素
        }

        heap.remove(lastIndex) // 删除最后一个元素

        if (index < heap.size) {
            siftUp(index)
            siftDown(index)
        }

        return true
    }

    public operator func [](index: Int64): T {
        return heap.get(index).getOrThrow() // 使用 ArrayList 的 get 方法
    }

    public func extractMin(): ?T {
        if (isEmpty()) {
            return None
        }

        let minValue = heap[0]

        if (heap.size == 1) {
            heap.remove(0)
            return minValue
        }

        let lastElement = heap[heap.size - 1]
        heap[0] = lastElement
        heap.remove(heap.size - 1)
        siftDown(0)

        return minValue
    }

    private func siftUp(index: Int64) {
        var current = index
        while (current > 0) {
            let parent = (current - 1) / 2
            if (comparator(heap[current], heap[parent]) >= 0) {
                break
            }
            swap(current, parent)
            current = parent
        }
    }

    private func siftDown(index: Int64) {
        var current = index

        if (heap.isEmpty()) {
            return
        }

        while (true) {
            let leftChild = 2 * current + 1
            let rightChild = 2 * current + 2
            var minIndex = current

            if (leftChild < heap.size) {
                if (comparator(heap[leftChild], heap[minIndex]) < 0) {
                    minIndex = leftChild
                }
            }

            if (rightChild < heap.size) {
                if (comparator(heap[rightChild], heap[minIndex]) < 0) {
                    minIndex = rightChild
                }
            }

            if (minIndex == current) {
                break
            }

            swap(current, minIndex)
            current = minIndex
        }
    }

    private func swap(i: Int64, j: Int64) {
        let temp = heap[i]
        heap[i] = heap[j]
        heap[j] = temp
    }

    // 判断堆中是否包含某个元素
    public func contains(value: T): Bool {
        for (i in 0..heap.size) {
            if (comparator(heap[i], value) == 0) { // 使用 comparator 判断相等
                return true
            }
        }
        return false
    }

    // 获取比较函数
    public func getComparator(): (T, T) -> Int64 {
        return comparator
    }

    // 清空堆
    public func clear() {
        heap.clear()
    }

    //  decreaseKey()函数
    public func decreaseKey(value: T): Bool {
        var index: ?Int64 = None

        for (i in 0..heap.size) {
            if (comparator(heap[i], value) == 0) {
                index = i
                break
            }
        }

        if (index.isNone()) {
            return false
        }

        siftUp(index.getOrThrow())
        return true
    }
}
