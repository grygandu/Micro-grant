;; ------------------------------------------------
;; Contract: micro-grant
;; Trustless Community Crowdfunding with Refunds
;; ------------------------------------------------

(define-constant ERR_NOT_FOUND (err u100))
(define-constant ERR_DEADLINE_PASSED (err u101))
(define-constant ERR_ALREADY_CLAIMED (err u102))
(define-constant ERR_GOAL_NOT_MET (err u103))
(define-constant ERR_NOT_PROPOSER (err u104))
(define-constant ERR_NO_DONATION (err u105))

;; Track proposals
(define-map proposals
  { id: uint }
  { proposer: principal,
    description: (string-ascii 100),
    goal: uint,
    deadline: uint,
    funds-raised: uint,
    claimed: bool })

;; Track donations (per donor per proposal)
(define-map donations
  { proposal-id: uint, donor: principal }
  { amount: uint })

(define-data-var proposal-counter uint u0)

;; ------------------------------
;; Public Functions
;; ------------------------------

;; Create a new funding proposal
(define-public (create-proposal (description (string-ascii 100)) (goal uint) (deadline uint))
  (begin
    (var-set proposal-counter (+ (var-get proposal-counter) u1))
    (map-set proposals { id: (var-get proposal-counter) }
      { proposer: tx-sender,
        description: description,
        goal: goal,
        deadline: deadline,
        funds-raised: u0,
        claimed: false })
    (ok (var-get proposal-counter))))

;; Donate STX to a proposal
(define-public (donate (proposal-id uint) (amount uint))
  (let ((proposal (map-get? proposals { id: proposal-id })))
    (match proposal
      p
        ;; Fixed block-height reference and donation logic
        (if (<= stacks-block-height (get deadline p))
          (begin
            (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
            ;; Use map-set instead of map-insert to handle existing donations properly
            (map-set donations { proposal-id: proposal-id, donor: tx-sender }
              { amount: (+ amount (default-to u0 (get amount (map-get? donations { proposal-id: proposal-id, donor: tx-sender })))) })
            (map-set proposals { id: proposal-id }
              { proposer: (get proposer p),
                description: (get description p),
                goal: (get goal p),
                deadline: (get deadline p),
                funds-raised: (+ (get funds-raised p) amount),
                claimed: (get claimed p) })
            (ok true))
          ERR_DEADLINE_PASSED)
      ERR_NOT_FOUND)))

;; Claim funds if goal met and deadline not passed
(define-public (claim-funds (proposal-id uint))
  (let ((proposal (map-get? proposals { id: proposal-id })))
    (match proposal
      p
        (if (is-eq tx-sender (get proposer p))
          (if (and (>= (get funds-raised p) (get goal p)) (not (get claimed p)))
            (begin
              (map-set proposals { id: proposal-id }
                { proposer: (get proposer p),
                  description: (get description p),
                  goal: (get goal p),
                  deadline: (get deadline p),
                  funds-raised: (get funds-raised p),
                  claimed: true })
              (stx-transfer? (get funds-raised p) (as-contract tx-sender) (get proposer p)))
            ERR_GOAL_NOT_MET)
          ERR_NOT_PROPOSER)
      ERR_NOT_FOUND)))

;; Refund donation if proposal failed
(define-public (refund (proposal-id uint))
  (let (
        (proposal (map-get? proposals { id: proposal-id }))
        (donation (map-get? donations { proposal-id: proposal-id, donor: tx-sender }))
       )
    (match proposal
      p
        ;; Fixed block-height reference
        (if (and (> (get goal p) (get funds-raised p)) (> stacks-block-height (get deadline p)))
          (match donation
            d
              (begin
                (try! (stx-transfer? (get amount d) (as-contract tx-sender) tx-sender))
                (map-delete donations { proposal-id: proposal-id, donor: tx-sender })
                (ok true))
            ERR_NO_DONATION)
          ERR_GOAL_NOT_MET)
      ERR_NOT_FOUND)))

;; ------------------------------
;; Read-Only Functions
;; ------------------------------

;; View proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { id: proposal-id }))

;; View donor's contribution  
(define-read-only (get-donation (proposal-id uint) (donor principal))
  (map-get? donations { proposal-id: proposal-id, donor: donor }))
