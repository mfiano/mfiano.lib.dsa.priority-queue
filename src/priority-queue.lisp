(in-package #:mfiano.lib.base.pkg)

(define-package #:mfiano.lib.dsa.priority-queue
  (:use #:mfiano.lib.base.util)
  (:export
   #:copy
   #:dequeue
   #:enqueue
   #:make-queue
   #:peek
   #:queue
   #:size))

(in-package #:mfiano.lib.dsa.priority-queue)

(deftype data () '(simple-array t (*)))

(defstruct (queue
            (:constructor %make-queue)
            (:conc-name nil)
            (:predicate nil)
            (:copier nil))
  (data (make-array 256) :type data)
  (priorities (make-fixnum-array 256) :type (fixnum-array *))
  (size 0 :type array-size))

(define-printer (queue stream :type t)
  (format stream "(~d)" (size queue)))

(define-ftype make-queue (&optional array-index) queue)
(defun make-queue (&optional (initial-size 256))
  (%make-queue :data (make-array initial-size) :priorities (make-fixnum-array initial-size)))

(define-ftype copy (queue) queue)
(defun copy (queue)
  (%make-queue :size (size queue)
               :data (copy-seq (data queue))
               :priorities (copy-seq (priorities queue))))

(define-ftype %heapify-up (data (fixnum-array *) array-size) null)
(declaim (inline %heapify-up))
(defun %heapify-up (data priorities index)
  (declare (optimize (speed 3)))
  (do ((child-index index parent-index)
       (parent-index (ash (1- index) -1) (ash (1- parent-index) -1)))
      ((zerop child-index))
    (let ((child-priority (aref priorities child-index))
          (parent-priority (aref priorities parent-index)))
      (cond ((< child-priority parent-priority)
             (rotatef (aref priorities parent-index) (aref priorities child-index))
             (rotatef (aref data parent-index) (aref data child-index)))
            (t (return))))))

(define-ftype %heapify-down (data (fixnum-array *) array-index) null)
(declaim (inline %heapify-down))
(defun %heapify-down (data priorities size)
  (declare (optimize (speed 3)))
  (let ((parent-index 0))
    (flet ((swap-left (parent-index left-index)
             (rotatef (aref priorities parent-index) (aref priorities left-index))
             (rotatef (aref data parent-index) (aref data left-index))
             left-index)
           (swap-right (parent-index right-index)
             (rotatef (aref priorities parent-index) (aref priorities right-index))
             (rotatef (aref data parent-index) (aref data right-index))
             right-index))
      (declare (inline swap-left swap-right))
      (loop
        (let* ((left-index (+ (* parent-index 2) 1))
               (left-index-valid-p (< left-index size))
               (right-index (+ (* parent-index 2) 2))
               (right-index-valid-p (< right-index size)))
          (when (and (not left-index-valid-p)
                     (not right-index-valid-p))
            (return))
          (let ((parent-priority (aref priorities parent-index))
                (left-priority (aref priorities left-index))
                (right-priority (aref priorities right-index)))
            (when (and left-index-valid-p
                       (< parent-priority left-priority)
                       (or (not right-index-valid-p)
                           (< parent-priority right-priority)))
              (return))
            (if (and right-index-valid-p
                     (<= right-priority left-priority))
                (setf parent-index (swap-right parent-index right-index))
                (setf parent-index (swap-left parent-index left-index)))))))))

(define-ftype enqueue (queue t fixnum) null)
(declaim (inline enqueue))
(defun enqueue (queue object priority)
  (declare (optimize (speed 3)))
  (symbol-macrolet ((data (data queue))
                    (priorities (priorities queue)))
    (let ((size (size queue))
          (length (length data)))
      (when (>= size length)
        (let ((new-length (max 1 (mod (* length 2) #.max/u64))))
          (declare (type array-size new-length))
          (setf data (adjust-array data new-length)
                priorities (adjust-array priorities new-length))))
      (setf (aref data size) object
            (aref priorities size) priority)
      (%heapify-up data priorities size)
      (incf (size queue))
      nil)))

(define-ftype dequeue (queue) (values t boolean))
(declaim (inline dequeue))
(defun dequeue (queue)
  (declare (optimize (speed 3)))
  (unless (zerop (size queue))
    (let ((data (data queue))
          (priorities (priorities queue)))
      (multiple-value-prog1 (values (aref data 0) t)
        (decf (size queue))
        (let ((size (size queue)))
          (setf (aref data 0) (aref data size)
                (aref priorities 0) (aref priorities size)))
        (%heapify-down data priorities (size queue))))))

(define-ftype peek (queue) (values t boolean))
(declaim (inline peek))
(defun peek (queue)
  (declare (optimize (speed 3)))
  (unless (zerop (size queue))
    (values (aref (data queue) 0) t)))
