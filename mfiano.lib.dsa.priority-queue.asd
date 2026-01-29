(asdf:defsystem #:mfiano.lib.dsa.priority-queue
  :description "Priority queue data structure"
  :author "Michael Fiano <michael.fiano@gmail.com>"
  :license "MIT"
  :homepage "https://github.com/mfiano/mfiano.lib.dsa.priority-queue"
  :encoding :utf-8
  :depends-on
  (#:mfiano.lib.base)
  :in-order-to ((test-op (test-op #:mfiano.lib.dsa.priority-queue/test)))
  :pathname "src"
  :serial t
  :components
  ((:file "priority-queue")))


(asdf:defsystem #:mfiano.lib.dsa.priority-queue/test
  :description "Unit tests for mfiano.lib.dsa.priority-queue"
  :author "Michael Fiano <michael.fiano@gmail.com>"
  :license "MIT"
  :homepage "https://github.com/mfiano/mfiano.lib.dsa.priority-queue"
  :encoding :utf-8
  :depends-on
  (#:1am
   #:mfiano.lib.dsa.priority-queue)
  :perform (test-op (o c) (symbol-call '#:1am '#:run))
  :pathname "test"
  :serial t
  :components
  ((:file "test")))
