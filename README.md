# mfiano.lib.dsa.priority-queue : A simple, fast min-heap priority queue for Common Lisp

This library implements a binary heap backed by **parallel arrays** (one for payload objects, one for fixnum priorities). It's designed to be small, predictable, and easy to embed in other data-structure-heavy code.

## Features

* **Min-heap semantics**: smaller numeric priority dequeues first
* **Array-backed**: good locality, low overhead
* **Resizable**: grows automatically when full
* **O(log n)** enqueue, **O(log n)** dequeue, **O(1)** peek
* **Copyable**: `copy` makes an independent queue

## Package

`mfiano.lib.dsa.priority-queue`

Exports:

* `queue`
* `make-queue`
* `enqueue`
* `dequeue`
* `peek`
* `copy`
* `size`

## Installation

```lisp
(asdf:load-system :mfiano.lib.dsa.priority-queue)
```

## Usage

```lisp
(defparameter *q* (mfiano.lib.dsa.priority-queue:make-queue))

(mfiano.lib.dsa.priority-queue:enqueue *q* "low"  100)
(mfiano.lib.dsa.priority-queue:enqueue *q* "high" 1)

(multiple-value-bind (value ok) (mfiano.lib.dsa.priority-queue:peek *q*)
  (when ok
    value))
;; => "high"

(multiple-value-bind (value ok) (mfiano.lib.dsa.priority-queue:dequeue *q*)
  (when ok
    value))
;; => "high"

(multiple-value-bind (value ok) (mfiano.lib.dsa.priority-queue:dequeue *q*)
  (when ok
    value))
;; => "low"
```

### Priority direction

This is a **min-heap**: *smaller* numbers come out first.

If you want "higher number = higher priority", you could negate your priorities at enqueue time (store `(- priority)`).

### Equal priorities

No stability guarantee is provided for items with equal priority. If you need a stable ordering for ties, include a monotonic counter in your priority key (e.g. pack `(priority, sequence)` into a fixnum, or store a composite in the payload and compare externally).

## API notes

### `(make-queue &optional initial-size) => queue`

Creates an empty queue. `initial-size` defaults to 256.

### `(enqueue queue object priority) => nil`

Adds `object` with `priority` (a `fixnum`). Runs in `O(log n)`.

### `(dequeue queue) => (values object ok)`

Removes and returns the first object. If empty, returns `nil`.

### `(peek queue) => (values object ok)`

Returns the first object without removing it. If empty, returns `nil`.

### `(copy queue) => queue`

Returns an independent copy (arrays are copied, not shared). Note: objects stored retain their identity so shared structure is possible (generic deep copy is not going to happen, obviously).

### `(size queue) => array-size`

Number of items currently stored.

## Complexity

* Enqueue: **O(log n)**
* Dequeue: **O(log n)**
* Peek: **O(1)**
* Space: **O(n)**

## Testing

```lisp
(asdf:test-system :mfiano.lib.dsa.priority-queue)
```

The test suite includes:

* API sanity checks (empty, peek/dequeue behavior)
* randomized / property-style sequences (enqueue/dequeue vs model)
* resize torture tests
* equal-priority multiset coverage
* copy independence checks

## License

Licensed under the MIT License.
