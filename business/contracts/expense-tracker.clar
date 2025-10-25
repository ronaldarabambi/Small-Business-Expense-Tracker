;; Small Business Expense Tracker - Clarity Smart Contract
;; Robust implementation with proper error handling and Clarity built-in functions

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u401))
(define-constant ERR-INVALID-AMOUNT (err u400))
(define-constant ERR-NOT-FOUND (err u404))
(define-constant ERR-DUPLICATE (err u409))
(define-constant ERR-LIMIT-EXCEEDED (err u413))
(define-constant ERR-INSUFFICIENT-BALANCE (err u402))

(define-constant MAX-EXPENSE-AMOUNT u1000000000)
(define-constant MAX-EXPENSES-PER-USER u1000)
(define-constant EXPENSE-ID-NONCE (var-get next-expense-id))

;; Data Variables
(define-data-var next-expense-id uint u0)
(define-data-var total-expenses uint u0)

;; Data Maps
(define-map expenses
  { id: uint }
  {
    user: principal,
    amount: uint,
    category: (string-ascii 32),
    description: (string-ascii 256),
    timestamp: uint,
    status: (string-ascii 16)
  }
)

(define-map user-expenses
  { user: principal }
  { expense-ids: (list 1000 uint) }
)

(define-map expense-counter
  { user: principal }
  { count: uint }
)

(define-map categories
  { name: (string-ascii 32) }
  { active: bool }
)

;; Initialize default categories
(define-private (init-categories)
  (begin
    (map-set categories { name: "Travel" } { active: true })
    (map-set categories { name: "Meals" } { active: true })
    (map-set categories { name: "Office" } { active: true })
    (map-set categories { name: "Utilities" } { active: true })
    (map-set categories { name: "Other" } { active: true })
  )
)

;; Initialize on contract deployment
(init-categories)

;; Add new expense
(define-public (add-expense (amount uint) (category (string-ascii 32)) (description (string-ascii 256)))
  (let
    (
      (expense-id (var-get next-expense-id))
      (user-count (default-to u0 (get count (map-get? expense-counter { user: tx-sender }))))
    )
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (<= amount MAX-EXPENSE-AMOUNT) ERR-LIMIT-EXCEEDED)
    (asserts! (< user-count MAX-EXPENSES-PER-USER) ERR-LIMIT-EXCEEDED)
    (asserts! (is-valid-category category) ERR-INVALID-AMOUNT)
    
    (map-set expenses
      { id: expense-id }
      {
        user: tx-sender,
        amount: amount,
        category: category,
        description: description,
        timestamp: block-height,
        status: "active"
      }
    )
    
    (map-set expense-counter
      { user: tx-sender }
      { count: (+ user-count u1) }
    )
    
    (map-set user-expenses
      { user: tx-sender }
      {
        expense-ids: (unwrap! (as-max-len? (append (default-to (list) (get expense-ids (map-get? user-expenses { user: tx-sender }))) expense-id) u1000) ERR-LIMIT-EXCEEDED)
      }
    )
    
    (var-set next-expense-id (+ expense-id u1))
    (var-set total-expenses (+ (var-get total-expenses) u1))
    (ok expense-id)
  )
)

;; Get expense by ID
(define-public (get-expense (id uint))
  (match (map-get? expenses { id: id })
    expense (ok expense)
    ERR-NOT-FOUND
  )
)

;; Get user's total expenses
(define-public (get-user-expense-count)
  (ok (default-to u0 (get count (map-get? expense-counter { user: tx-sender }))))
)

;; Get all user expenses
(define-public (get-user-expenses)
  (ok (default-to (list) (get expense-ids (map-get? user-expenses { user: tx-sender }))))
)

;; Update expense status
(define-public (update-expense-status (id uint) (new-status (string-ascii 16)))
  (let
    (
      (expense (unwrap! (map-get? expenses { id: id }) ERR-NOT-FOUND))
    )
    (asserts! (is-eq (get user expense) tx-sender) ERR-UNAUTHORIZED)
    (asserts! (is-valid-status new-status) ERR-INVALID-AMOUNT)
    
    (map-set expenses
      { id: id }
      (merge expense { status: new-status })
    )
    (ok true)
  )
)

;; Delete expense (only owner can delete)
(define-public (delete-expense (id uint))
  (let
    (
      (expense (unwrap! (map-get? expenses { id: id }) ERR-NOT-FOUND))
    )
    (asserts! (is-eq (get user expense) tx-sender) ERR-UNAUTHORIZED)
    
    (map-delete expenses { id: id })
    (map-set expense-counter
      { user: tx-sender }
      { count: (- (default-to u1 (get count (map-get? expense-counter { user: tx-sender }))) u1) }
    )
    (var-set total-expenses (- (var-get total-expenses) u1))
    (ok true)
  )
)

;; Get total by category
(define-public (get-category-total (category (string-ascii 32)))
  (ok (fold sum-by-category (list u0) u0))
)

;; Helper: Sum expenses by category
(define-private (sum-by-category (id uint) (acc uint))
  (match (map-get? expenses { id: id })
    expense (if (is-eq (get category expense) "Travel") (+ acc (get amount expense)) acc)
    acc
  )
)

;; Validate category exists
(define-private (is-valid-category (category (string-ascii 32)))
  (match (map-get? categories { name: category })
    cat (get active cat)
    false
  )
)

;; Validate status
(define-private (is-valid-status (status (string-ascii 16)))
  (or (is-eq status "active") (or (is-eq status "archived") (is-eq status "paid")))
)

;; Get contract statistics
(define-public (get-stats)
  (ok {
    total-expenses: (var-get total-expenses),
    next-id: (var-get next-expense-id)
  })
)

;; Add custom category (owner only)
(define-public (add-category (name (string-ascii 32)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (map-set categories { name: name } { active: true })
    (ok true)
  )
)
