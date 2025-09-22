
;; title: WaterPurity
;; version: 1.0.0
;; summary: Supply chain tracking smart contract for water quality and source verification
;; description: This contract enables tracking of water sources, quality testing, and supply chain transparency

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-WATER-SOURCE-NOT-FOUND (err u101))
(define-constant ERR-INVALID-QUALITY-SCORE (err u102))
(define-constant ERR-BATCH-NOT-FOUND (err u103))
(define-constant ERR-ALREADY-EXISTS (err u104))

;; data vars
(define-data-var next-source-id uint u1)
(define-data-var next-batch-id uint u1)

;; data maps
;; Water source information
(define-map water-sources
  { source-id: uint }
  {
    name: (string-ascii 100),
    location: (string-ascii 200),
    operator: principal,
    certified: bool,
    created-at: uint
  }
)

;; Water batch tracking
(define-map water-batches
  { batch-id: uint }
  {
    source-id: uint,
    volume: uint,
    quality-score: uint, ;; 1-100 scale
    ph-level: uint, ;; multiplied by 100 for precision (e.g., 7.5 = 750)
    tested-by: principal,
    tested-at: uint,
    distributor: (optional principal),
    distributed-at: (optional uint)
  }
)

;; Quality test results
(define-map quality-tests
  { batch-id: uint, test-id: uint }
  {
    tester: principal,
    bacteria-count: uint,
    chemical-levels: uint,
    turbidity: uint,
    passed: bool,
    timestamp: uint
  }
)

;; Authorization for testers and operators
(define-map authorized-testers principal bool)
(define-map authorized-operators principal bool)

;; public functions

;; Register a new water source
(define-public (register-water-source (name (string-ascii 100)) (location (string-ascii 200)) (operator principal))
  (let ((source-id (var-get next-source-id)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set water-sources
      { source-id: source-id }
      {
        name: name,
        location: location,
        operator: operator,
        certified: false,
        created-at: block-height
      }
    )
    (map-set authorized-operators operator true)
    (var-set next-source-id (+ source-id u1))
    (ok source-id)
  )
)

;; Certify a water source
(define-public (certify-water-source (source-id uint))
  (let ((source (unwrap! (map-get? water-sources { source-id: source-id }) ERR-WATER-SOURCE-NOT-FOUND)))
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set water-sources
      { source-id: source-id }
      (merge source { certified: true })
    )
    (ok true)
  )
)

;; Create a new water batch
(define-public (create-water-batch (source-id uint) (volume uint))
  (let ((batch-id (var-get next-batch-id))
        (source (unwrap! (map-get? water-sources { source-id: source-id }) ERR-WATER-SOURCE-NOT-FOUND)))
    (asserts! (or (is-eq tx-sender (get operator source)) (is-eq tx-sender CONTRACT-OWNER)) ERR-NOT-AUTHORIZED)
    (map-set water-batches
      { batch-id: batch-id }
      {
        source-id: source-id,
        volume: volume,
        quality-score: u0,
        ph-level: u0,
        tested-by: CONTRACT-OWNER, ;; placeholder until tested
        tested-at: u0,
        distributor: none,
        distributed-at: none
      }
    )
    (var-set next-batch-id (+ batch-id u1))
    (ok batch-id)
  )
)

;; Record quality test results
(define-public (record-quality-test (batch-id uint) (quality-score uint) (ph-level uint) (bacteria-count uint) (chemical-levels uint) (turbidity uint))
  (let ((batch (unwrap! (map-get? water-batches { batch-id: batch-id }) ERR-BATCH-NOT-FOUND)))
    (asserts! (or (default-to false (map-get? authorized-testers tx-sender)) (is-eq tx-sender CONTRACT-OWNER)) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= quality-score u1) (<= quality-score u100)) ERR-INVALID-QUALITY-SCORE)

    (let ((test-passed (>= quality-score u70))) ;; 70+ is considered passing
      ;; Update batch with test results
      (map-set water-batches
        { batch-id: batch-id }
        (merge batch {
          quality-score: quality-score,
          ph-level: ph-level,
          tested-by: tx-sender,
          tested-at: block-height
        })
      )

      ;; Store detailed test results
      (map-set quality-tests
        { batch-id: batch-id, test-id: u1 }
        {
          tester: tx-sender,
          bacteria-count: bacteria-count,
          chemical-levels: chemical-levels,
          turbidity: turbidity,
          passed: test-passed,
          timestamp: block-height
        }
      )
      (ok test-passed)
    )
  )
)

;; Record distribution
(define-public (record-distribution (batch-id uint) (distributor principal))
  (let ((batch (unwrap! (map-get? water-batches { batch-id: batch-id }) ERR-BATCH-NOT-FOUND)))
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER) (is-eq tx-sender (get tested-by batch))) ERR-NOT-AUTHORIZED)
    (asserts! (> (get quality-score batch) u0) ERR-INVALID-QUALITY-SCORE) ;; Must be tested first

    (map-set water-batches
      { batch-id: batch-id }
      (merge batch {
        distributor: (some distributor),
        distributed-at: (some block-height)
      })
    )
    (ok true)
  )
)

;; Authorize a tester
(define-public (authorize-tester (tester principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set authorized-testers tester true)
    (ok true)
  )
)

;; read only functions

;; Get water source information
(define-read-only (get-water-source (source-id uint))
  (map-get? water-sources { source-id: source-id })
)

;; Get water batch information
(define-read-only (get-water-batch (batch-id uint))
  (map-get? water-batches { batch-id: batch-id })
)

;; Get quality test results
(define-read-only (get-quality-test (batch-id uint) (test-id uint))
  (map-get? quality-tests { batch-id: batch-id, test-id: test-id })
)

;; Check if a tester is authorized
(define-read-only (is-authorized-tester (tester principal))
  (default-to false (map-get? authorized-testers tester))
)

;; Check if an operator is authorized
(define-read-only (is-authorized-operator (operator principal))
  (default-to false (map-get? authorized-operators operator))
)

;; Get next source ID
(define-read-only (get-next-source-id)
  (var-get next-source-id)
)

;; Get next batch ID
(define-read-only (get-next-batch-id)
  (var-get next-batch-id)
)

;; Check if water batch meets quality standards
(define-read-only (is-quality-approved (batch-id uint))
  (match (map-get? water-batches { batch-id: batch-id })
    batch (>= (get quality-score batch) u70)
    false
  )
)

;; Get supply chain info for a batch
(define-read-only (get-supply-chain-info (batch-id uint))
  (match (map-get? water-batches { batch-id: batch-id })
    batch (match (map-get? water-sources { source-id: (get source-id batch) })
      source (some {
        batch-id: batch-id,
        source-name: (get name source),
        source-location: (get location source),
        operator: (get operator source),
        certified: (get certified source),
        volume: (get volume batch),
        quality-score: (get quality-score batch),
        tested-by: (get tested-by batch),
        distributor: (get distributor batch),
        is-approved: (>= (get quality-score batch) u70)
      })
      none
    )
    none
  )
)
