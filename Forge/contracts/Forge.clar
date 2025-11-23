;; Forge - Bitcoin-Powered Protocol for Decentralized Resource Distribution and Community Building
;; A smart contract for transparent resource allocation with initiative tracking and collective governance

;; Constants
(define-constant FORGE-MANAGER tx-sender)
(define-constant ALLOCATION-CYCLE u1008) ;; ~7 days in blocks
(define-constant MIN-PARTICIPANT-STAKE u1000000) ;; Minimum tokens to submit resource initiative
(define-constant ERR-PERMISSION-DENIED (err u100))
(define-constant ERR-INITIATIVE-NOT-FOUND (err u101))
(define-constant ERR-ALLOCATION-EXPIRED (err u102))
(define-constant ERR-PARTICIPANT-ALREADY-ENGAGED (err u103))
(define-constant ERR-INSUFFICIENT-PARTICIPANT-STAKE (err u104))
(define-constant ERR-INVALID-INITIATIVE-CLASS (err u105))

;; Data Maps
(define-map resource-initiatives
  { initiative-ref: uint }
  {
    proposer: principal,
    initiative-title: (string-ascii 256),
    initiative-description: (string-ascii 1024),
    support-total: uint,
    opposition-total: uint,
    created-at: uint,
    closes-at: uint,
    initiative-state: (string-ascii 16),
    initiative-class: (string-ascii 32),
    additional-data: (optional (buff 256))
  }
)

(define-map participant-engagements
  { initiative-ref: uint, participant: principal }
  { engagement-type: (string-ascii 8), engagement-weight: uint }
)

(define-map participant-stakes
  { participant: principal }
  { stake-amount: uint, stake-block: uint }
)

(define-map resource-vault
  { vault-owner: principal }
  { vault-balance: uint }
)

;; Data Variables
(define-data-var initiative-counter uint u0)
(define-data-var total-staked-amount uint u0)

;; Get next initiative reference
(define-private (get-next-initiative-ref)
  (let ((counter (var-get initiative-counter)))
    (var-set initiative-counter (+ counter u1))
    counter
  )
)

;; Submit a new resource initiative
(define-public (submit-resource-initiative (title (string-ascii 256)) (description (string-ascii 1024)) (class (string-ascii 32)))
  (let (
    (proposer-stake (default-to u0 (get stake-amount (map-get? participant-stakes { participant: tx-sender }))))
    (iref (get-next-initiative-ref))
    (closing-time (+ burn-block-height ALLOCATION-CYCLE))
  )
    (asserts! (>= proposer-stake MIN-PARTICIPANT-STAKE) ERR-INSUFFICIENT-PARTICIPANT-STAKE)
    (asserts! (or (is-eq class "community-grant") (is-eq class "development-fund") (is-eq class "ecosystem-support")) ERR-INVALID-INITIATIVE-CLASS)
    (map-insert resource-initiatives
      { initiative-ref: iref }
      {
        proposer: tx-sender,
        initiative-title: title,
        initiative-description: description,
        support-total: u0,
        opposition-total: u0,
        created-at: burn-block-height,
        closes-at: closing-time,
        initiative-state: "open",
        initiative-class: class,
        additional-data: none
      }
    )
    (ok iref)
  )
)

;; Register participant stake
(define-public (register-participant-stake (amount uint))
  (let ((current-stake (default-to u0 (get stake-amount (map-get? participant-stakes { participant: tx-sender })))))
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (map-set participant-stakes
      { participant: tx-sender }
      { stake-amount: (+ current-stake amount), stake-block: burn-block-height }
    )
    (var-set total-staked-amount (+ (var-get total-staked-amount) amount))
    (ok true)
  )
)

;; Engage with a resource initiative
(define-public (engage-with-initiative (initiative-ref uint) (engagement-type (string-ascii 8)))
  (let (
    (initiative (unwrap! (map-get? resource-initiatives { initiative-ref: initiative-ref }) ERR-INITIATIVE-NOT-FOUND))
    (participant-stake (default-to u0 (get stake-amount (map-get? participant-stakes { participant: tx-sender }))))
    (prior-engagement (map-get? participant-engagements { initiative-ref: initiative-ref, participant: tx-sender }))
  )
    (asserts! (is-eq (get initiative-state initiative) "open") ERR-ALLOCATION-EXPIRED)
    (asserts! (< burn-block-height (get closes-at initiative)) ERR-ALLOCATION-EXPIRED)
    (asserts! (is-none prior-engagement) ERR-PARTICIPANT-ALREADY-ENGAGED)
    (asserts! (> participant-stake u0) ERR-INSUFFICIENT-PARTICIPANT-STAKE)
    (asserts! (or (is-eq engagement-type "endorse") (is-eq engagement-type "reject")) ERR-INITIATIVE-NOT-FOUND)
    
    (if (is-eq engagement-type "endorse")
      (map-set resource-initiatives
        { initiative-ref: initiative-ref }
        (merge initiative { support-total: (+ (get support-total initiative) participant-stake) })
      )
      (map-set resource-initiatives
        { initiative-ref: initiative-ref }
        (merge initiative { opposition-total: (+ (get opposition-total initiative) participant-stake) })
      )
    )
    
    (map-insert participant-engagements
      { initiative-ref: initiative-ref, participant: tx-sender }
      { engagement-type: engagement-type, engagement-weight: participant-stake }
    )
    (ok true)
  )
)

;; Conclude resource initiative allocation
(define-public (conclude-initiative-allocation (initiative-ref uint))
  (let ((initiative (unwrap! (map-get? resource-initiatives { initiative-ref: initiative-ref }) ERR-INITIATIVE-NOT-FOUND)))
    (asserts! (>= burn-block-height (get closes-at initiative)) ERR-ALLOCATION-EXPIRED)
    (asserts! (is-eq (get initiative-state initiative) "open") ERR-INITIATIVE-NOT-FOUND)
    
    (if (> (get support-total initiative) (get opposition-total initiative))
      (map-set resource-initiatives
        { initiative-ref: initiative-ref }
        (merge initiative { initiative-state: "approved" })
      )
      (map-set resource-initiatives
        { initiative-ref: initiative-ref }
        (merge initiative { initiative-state: "denied" })
      )
    )
    (ok true)
  )
)

;; Deregister participant stake
(define-public (deregister-participant-stake (amount uint))
  (let ((stake-record (unwrap! (map-get? participant-stakes { participant: tx-sender }) ERR-INSUFFICIENT-PARTICIPANT-STAKE)))
    (asserts! (>= (get stake-amount stake-record) amount) ERR-INSUFFICIENT-PARTICIPANT-STAKE)
    (try! (stx-transfer? amount (as-contract tx-sender) tx-sender))
    (map-set participant-stakes
      { participant: tx-sender }
      { stake-amount: (- (get stake-amount stake-record) amount), stake-block: (get stake-block stake-record) }
    )
    (var-set total-staked-amount (- (var-get total-staked-amount) amount))
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-initiative-details (initiative-ref uint))
  (map-get? resource-initiatives { initiative-ref: initiative-ref })
)

(define-read-only (get-participant-engagement (initiative-ref uint) (participant principal))
  (map-get? participant-engagements { initiative-ref: initiative-ref, participant: participant })
)

(define-read-only (get-participant-stake (participant principal))
  (map-get? participant-stakes { participant: participant })
)

(define-read-only (get-total-staked)
  (var-get total-staked-amount)
)

(define-read-only (get-total-initiatives)
  (var-get initiative-counter)
)