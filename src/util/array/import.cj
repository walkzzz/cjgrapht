package cjgrapht.util.array

public func mergeSortWithToString<T>(arr: Array<T>): Array<T> where T <: Equatable<T> & ToString {
    if (arr.size <= 1) {
        return arr
    }

    let mid: Int = arr.size / 2
    let left: Array<T> = mergeSortWithToString(arr[0..mid])
    let right: Array<T> = mergeSortWithToString(arr[mid..arr.size])

    return merge(left, right)
}

public func merge<T>(left: Array<T>, right: Array<T>): Array<T> where T <: Equatable<T> & ToString {
    var result: Array<T> = Array<T>()
    var i: Int = 0
    var j: Int = 0

    while (i < left.size && j < right.size) {
        if (left[i].toString() <= right[j].toString()) {
            result = result.concat(left[i])
            i += 1
        } else {
            result = result.concat(right[j])
            j += 1
        }
    }

    while (i < left.size) {
        result = result.concat(left[i])
        i += 1
    }

    while (j < right.size) {
        result = result.concat(right[j])
        j += 1
    }

    return result
}