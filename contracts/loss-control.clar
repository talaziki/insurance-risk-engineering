;; Insurance Risk Engineering Contract
;; Property surveys, safety recommendations, training programs, and follow-up tracking

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-status (err u102))

(define-data-var survey-nonce uint u0)
(define-data-var training-nonce uint u0)

(define-map property-surveys
  { survey-id: uint }
  {
    property-owner: principal,
    location: (string-ascii 100),
    risk-level: (string-ascii 20),
    surveyed-at: uint,
    surveyor: principal
  }
)

(define-map safety-recommendations
  { survey-id: uint }
  {
    recommendations: (string-ascii 300),
    priority: (string-ascii 20),
    status: (string-ascii 20),
    issued-at: uint
  }
)

(define-map training-programs
  { training-id: uint }
  {
    survey-id: uint,
    program-type: (string-ascii 50),
    participants: uint,
    scheduled-at: uint,
    completed: bool
  }
)

(define-map follow-ups
  { survey-id: uint }
  {
    follow-up-date: uint,
    compliance-status: (string-ascii 30),
    notes: (string-ascii 200),
    inspector: principal
  }
)

(define-read-only (get-survey (survey-id uint))
  (map-get? property-surveys { survey-id: survey-id })
)

(define-read-only (get-recommendations (survey-id uint))
  (map-get? safety-recommendations { survey-id: survey-id })
)

(define-read-only (get-training (training-id uint))
  (map-get? training-programs { training-id: training-id })
)

(define-read-only (get-follow-up (survey-id uint))
  (map-get? follow-ups { survey-id: survey-id })
)

(define-public (conduct-survey (property-owner principal) (location (string-ascii 100)) (risk-level (string-ascii 20)))
  (let
    (
      (new-id (+ (var-get survey-nonce) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set property-surveys
      { survey-id: new-id }
      {
        property-owner: property-owner,
        location: location,
        risk-level: risk-level,
        surveyed-at: stacks-block-height,
        surveyor: tx-sender
      }
    )
    (var-set survey-nonce new-id)
    (ok new-id)
  )
)

(define-public (issue-recommendations (survey-id uint) (recommendations (string-ascii 300)) (priority (string-ascii 20)))
  (let
    (
      (survey (unwrap! (map-get? property-surveys { survey-id: survey-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set safety-recommendations
      { survey-id: survey-id }
      {
        recommendations: recommendations,
        priority: priority,
        status: "open",
        issued-at: stacks-block-height
      }
    )
    (ok true)
  )
)

(define-public (schedule-training (survey-id uint) (program-type (string-ascii 50)) (participants uint) (scheduled-at uint))
  (let
    (
      (new-id (+ (var-get training-nonce) u1))
      (survey (unwrap! (map-get? property-surveys { survey-id: survey-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set training-programs
      { training-id: new-id }
      {
        survey-id: survey-id,
        program-type: program-type,
        participants: participants,
        scheduled-at: scheduled-at,
        completed: false
      }
    )
    (var-set training-nonce new-id)
    (ok new-id)
  )
)

(define-public (complete-training (training-id uint))
  (let
    (
      (training (unwrap! (map-get? training-programs { training-id: training-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set training-programs
      { training-id: training-id }
      (merge training { completed: true })
    )
    (ok true)
  )
)

(define-public (record-follow-up (survey-id uint) (compliance-status (string-ascii 30)) (notes (string-ascii 200)))
  (let
    (
      (survey (unwrap! (map-get? property-surveys { survey-id: survey-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set follow-ups
      { survey-id: survey-id }
      {
        follow-up-date: stacks-block-height,
        compliance-status: compliance-status,
        notes: notes,
        inspector: tx-sender
      }
    )
    (ok true)
  )
)

(define-public (update-recommendation-status (survey-id uint) (new-status (string-ascii 20)))
  (let
    (
      (recommendation (unwrap! (map-get? safety-recommendations { survey-id: survey-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set safety-recommendations
      { survey-id: survey-id }
      (merge recommendation { status: new-status })
    )
    (ok true)
  )
)

