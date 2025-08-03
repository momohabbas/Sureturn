;; Sureturn - Guaranteed Return Investment Contract
;; A smart contract that provides guaranteed returns on STX deposits

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INSUFFICIENT_BALANCE (err u101))
(define-constant ERR_INVALID_AMOUNT (err u102))
(define-constant ERR_DEPOSIT_NOT_FOUND (err u103))
(define-constant ERR_DEPOSIT_NOT_MATURE (err u104))
(define-constant ERR_ALREADY_WITHDRAWN (err u105))
(define-constant ERR_CONTRACT_PAUSED (err u106))

;; Data Variables
(define-data-var contract-paused bool false)
(define-data-var total-deposits uint u0)
(define-data-var total-payouts uint u0)
(define-data-var return-rate uint u10) ;; 10% return rate
(define-data-var maturity-period uint u144) ;; ~24 hours in blocks (10min blocks)

;; Data Maps
(define-map deposits 
  { depositor: principal, deposit-id: uint }
  {
    amount: uint,
    deposit-block: uint,
    maturity-block: uint,
    withdrawn: bool,
    return-amount: uint
  }
)

(define-map user-deposit-count principal uint)

;; Private Functions
(define-private (calculate-return (amount uint))
  (+ amount (/ (* amount (var-get return-rate)) u100))
)

(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT_OWNER)
)

;; Read-only Functions
(define-read-only (get-deposit (depositor principal) (deposit-id uint))
  (map-get? deposits { depositor: depositor, deposit-id: deposit-id })
)

(define-read-only (get-user-deposit-count (user principal))
  (default-to u0 (map-get? user-deposit-count user))
)

(define-read-only (get-contract-stats)
  {
    total-deposits: (var-get total-deposits),
    total-payouts: (var-get total-payouts),
    return-rate: (var-get return-rate),
    maturity-period: (var-get maturity-period),
    contract-paused: (var-get contract-paused)
  }
)

(define-read-only (get-return-rate)
  (var-get return-rate)
)

(define-read-only (get-maturity-period)
  (var-get maturity-period)
)

(define-read-only (is-deposit-mature (depositor principal) (deposit-id uint))
  (match (get-deposit depositor deposit-id)
    deposit-info 
      (>= stacks-block-height (get maturity-block deposit-info))
    false
  )
)

(define-read-only (calculate-deposit-return (amount uint))
  (calculate-return amount)
)

;; Public Functions
(define-public (make-deposit (amount uint))
  (let (
    (current-count (get-user-deposit-count tx-sender))
    (new-deposit-id (+ current-count u1))
    (maturity-block (+ stacks-block-height (var-get maturity-period)))
    (return-amount (calculate-return amount))
  )
    (asserts! (not (var-get contract-paused)) ERR_CONTRACT_PAUSED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (>= (stx-get-balance tx-sender) amount) ERR_INSUFFICIENT_BALANCE)
    
    ;; Transfer STX from user to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    ;; Record the deposit
    (map-set deposits 
      { depositor: tx-sender, deposit-id: new-deposit-id }
      {
        amount: amount,
        deposit-block: stacks-block-height,
        maturity-block: maturity-block,
        withdrawn: false,
        return-amount: return-amount
      }
    )
    
    ;; Update user deposit count
    (map-set user-deposit-count tx-sender new-deposit-id)
    
    ;; Update total deposits
    (var-set total-deposits (+ (var-get total-deposits) amount))
    
    (ok new-deposit-id)
  )
)

(define-public (withdraw-deposit (deposit-id uint))
  (let (
    (deposit-info (unwrap! (get-deposit tx-sender deposit-id) ERR_DEPOSIT_NOT_FOUND))
    (return-amount (get return-amount deposit-info))
  )
    (asserts! (not (var-get contract-paused)) ERR_CONTRACT_PAUSED)
    (asserts! (not (get withdrawn deposit-info)) ERR_ALREADY_WITHDRAWN)
    (asserts! (>= stacks-block-height (get maturity-block deposit-info)) ERR_DEPOSIT_NOT_MATURE)
    (asserts! (>= (stx-get-balance (as-contract tx-sender)) return-amount) ERR_INSUFFICIENT_BALANCE)
    
    ;; Mark as withdrawn
    (map-set deposits 
      { depositor: tx-sender, deposit-id: deposit-id }
      (merge deposit-info { withdrawn: true })
    )
    
    ;; Transfer return amount to user
    (try! (as-contract (stx-transfer? return-amount tx-sender tx-sender)))
    
    ;; Update total payouts
    (var-set total-payouts (+ (var-get total-payouts) return-amount))
    
    (ok return-amount)
  )
)

;; Admin Functions
(define-public (set-return-rate (new-rate uint))
  (begin
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    (asserts! (<= new-rate u100) ERR_INVALID_AMOUNT) ;; Max 100% return
    (var-set return-rate new-rate)
    (ok true)
  )
)

(define-public (set-maturity-period (new-period uint))
  (begin
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    (asserts! (> new-period u0) ERR_INVALID_AMOUNT)
    (var-set maturity-period new-period)
    (ok true)
  )
)

(define-public (pause-contract)
  (begin
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    (var-set contract-paused true)
    (ok true)
  )
)

(define-public (unpause-contract)
  (begin
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    (var-set contract-paused false)
    (ok true)
  )
)

(define-public (fund-contract (amount uint))
  (begin
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (ok true)
  )
)

(define-public (emergency-withdraw (amount uint))
  (begin
    (asserts! (is-contract-owner) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (>= (stx-get-balance (as-contract tx-sender)) amount) ERR_INSUFFICIENT_BALANCE)
    (try! (as-contract (stx-transfer? amount tx-sender CONTRACT_OWNER)))
    (ok true)
  )
)