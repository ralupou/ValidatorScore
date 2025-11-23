;; title: ValidatorScore
;; version: 1.0.0
;; summary: Validator reputation oracle for network security assessment
;; description: Tracks validator uptime, slashing events, and consensus participation
;;              with stake-weighted scoring for comprehensive reputation management

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-VALIDATOR-NOT-FOUND (err u101))
(define-constant ERR-VALIDATOR-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-PARAMETERS (err u103))
(define-constant ERR-SCORE-CALCULATION-FAILED (err u104))

;; Scoring weights (out of 100)
(define-constant UPTIME-WEIGHT u40)
(define-constant CONSENSUS-WEIGHT u35)
(define-constant SLASHING-PENALTY-WEIGHT u25)

;; Minimum threshold for good standing
(define-constant MIN-REPUTATION-SCORE u70)

;; data vars
;;
(define-data-var contract-active bool true)
(define-data-var total-validators uint u0)

;; data maps
;;

;; Validator registry with detailed metrics
(define-map validators
    { validator: principal }
    {
        stake-amount: uint,
        total-blocks: uint,
        missed-blocks: uint,
        consensus-participations: uint,
        total-consensus-opportunities: uint,
        slashing-count: uint,
        last-slashing-height: uint,
        registration-height: uint,
        reputation-score: uint,
        is-active: bool
    }
)

;; Track validator reputation history
(define-map reputation-history
    { validator: principal, epoch: uint }
    {
        score: uint,
        block-height: uint,
        timestamp: uint
    }
)

;; Oracle operators authorized to update validator metrics
(define-map oracle-operators
    { operator: principal }
    { authorized: bool }
)

;; Network-wide statistics
(define-map network-stats
    { stat-key: (string-ascii 50) }
    { value: uint }
)

;; public functions
;;

;; Initialize contract owner as first oracle operator
(map-set oracle-operators { operator: CONTRACT-OWNER } { authorized: true })

;; Register a new validator
(define-public (register-validator (validator principal) (stake-amount uint))
    (begin
        (asserts! (get-contract-active) ERR-NOT-AUTHORIZED)
        (asserts! (is-authorized-oracle tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (> stake-amount u0) ERR-INVALID-PARAMETERS)
        (asserts! (is-none (map-get? validators { validator: validator })) ERR-VALIDATOR-ALREADY-EXISTS)

        (map-set validators
            { validator: validator }
            {
                stake-amount: stake-amount,
                total-blocks: u0,
                missed-blocks: u0,
                consensus-participations: u0,
                total-consensus-opportunities: u0,
                slashing-count: u0,
                last-slashing-height: u0,
                registration-height: stacks-block-height,
                reputation-score: u100,
                is-active: true
            }
        )

        (var-set total-validators (+ (var-get total-validators) u1))
        (ok true)
    )
)

;; Update validator stake amount
(define-public (update-stake (validator principal) (new-stake uint))
    (let
        (
            (validator-data (unwrap! (map-get? validators { validator: validator }) ERR-VALIDATOR-NOT-FOUND))
        )
        (asserts! (get-contract-active) ERR-NOT-AUTHORIZED)
        (asserts! (is-authorized-oracle tx-sender) ERR-NOT-AUTHORIZED)
        (asserts! (> new-stake u0) ERR-INVALID-PARAMETERS)

        (map-set validators
            { validator: validator }
            (merge validator-data { stake-amount: new-stake })
        )
        (ok true)
    )
)

;; Record block production (increments total blocks)
(define-public (record-block-production (validator principal))
    (let
        (
            (validator-data (unwrap! (map-get? validators { validator: validator }) ERR-VALIDATOR-NOT-FOUND))
        )
        (asserts! (get-contract-active) ERR-NOT-AUTHORIZED)
        (asserts! (is-authorized-oracle tx-sender) ERR-NOT-AUTHORIZED)

        (map-set validators
            { validator: validator }
            (merge validator-data
                { total-blocks: (+ (get total-blocks validator-data) u1) }
            )
        )

        ;; Recalculate reputation score
        (calculate-and-update-score validator)
    )
)

;; Record missed block
(define-public (record-missed-block (validator principal))
    (let
        (
            (validator-data (unwrap! (map-get? validators { validator: validator }) ERR-VALIDATOR-NOT-FOUND))
        )
        (asserts! (get-contract-active) ERR-NOT-AUTHORIZED)
        (asserts! (is-authorized-oracle tx-sender) ERR-NOT-AUTHORIZED)

        (map-set validators
            { validator: validator }
            (merge validator-data
                {
                    missed-blocks: (+ (get missed-blocks validator-data) u1),
                    total-blocks: (+ (get total-blocks validator-data) u1)
                }
            )
        )

        ;; Recalculate reputation score
        (calculate-and-update-score validator)
    )
)

;; Record consensus participation
(define-public (record-consensus-participation (validator principal) (participated bool))
    (let
        (
            (validator-data (unwrap! (map-get? validators { validator: validator }) ERR-VALIDATOR-NOT-FOUND))
            (new-participations (if participated
                (+ (get consensus-participations validator-data) u1)
                (get consensus-participations validator-data)
            ))
        )
        (asserts! (get-contract-active) ERR-NOT-AUTHORIZED)
        (asserts! (is-authorized-oracle tx-sender) ERR-NOT-AUTHORIZED)

        (map-set validators
            { validator: validator }
            (merge validator-data
                {
                    consensus-participations: new-participations,
                    total-consensus-opportunities: (+ (get total-consensus-opportunities validator-data) u1)
                }
            )
        )

        ;; Recalculate reputation score
        (calculate-and-update-score validator)
    )
)

;; Record slashing event
(define-public (record-slashing (validator principal))
    (let
        (
            (validator-data (unwrap! (map-get? validators { validator: validator }) ERR-VALIDATOR-NOT-FOUND))
        )
        (asserts! (get-contract-active) ERR-NOT-AUTHORIZED)
        (asserts! (is-authorized-oracle tx-sender) ERR-NOT-AUTHORIZED)

        (map-set validators
            { validator: validator }
            (merge validator-data
                {
                    slashing-count: (+ (get slashing-count validator-data) u1),
                    last-slashing-height: stacks-block-height
                }
            )
        )

        ;; Recalculate reputation score
        (calculate-and-update-score validator)
    )
)

;; Deactivate a validator
(define-public (deactivate-validator (validator principal))
    (let
        (
            (validator-data (unwrap! (map-get? validators { validator: validator }) ERR-VALIDATOR-NOT-FOUND))
        )
        (asserts! (is-authorized-oracle tx-sender) ERR-NOT-AUTHORIZED)

        (map-set validators
            { validator: validator }
            (merge validator-data { is-active: false })
        )
        (ok true)
    )
)

;; Reactivate a validator
(define-public (reactivate-validator (validator principal))
    (let
        (
            (validator-data (unwrap! (map-get? validators { validator: validator }) ERR-VALIDATOR-NOT-FOUND))
        )
        (asserts! (is-authorized-oracle tx-sender) ERR-NOT-AUTHORIZED)

        (map-set validators
            { validator: validator }
            (merge validator-data { is-active: true })
        )
        (ok true)
    )
)

;; Add oracle operator (only contract owner)
(define-public (add-oracle-operator (operator principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (map-set oracle-operators { operator: operator } { authorized: true })
        (ok true)
    )
)

;; Remove oracle operator (only contract owner)
(define-public (remove-oracle-operator (operator principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (map-set oracle-operators { operator: operator } { authorized: false })
        (ok true)
    )
)

;; Pause/unpause contract (only contract owner)
(define-public (set-contract-active (active bool))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (var-set contract-active active)
        (ok true)
    )
)

;; Save reputation score to history
(define-public (save-reputation-snapshot (validator principal) (epoch uint))
    (let
        (
            (validator-data (unwrap! (map-get? validators { validator: validator }) ERR-VALIDATOR-NOT-FOUND))
        )
        (asserts! (is-authorized-oracle tx-sender) ERR-NOT-AUTHORIZED)

        (map-set reputation-history
            { validator: validator, epoch: epoch }
            {
                score: (get reputation-score validator-data),
                block-height: stacks-block-height,
                timestamp: burn-block-height
            }
        )
        (ok true)
    )
)

;; read only functions
;;

;; Get validator details
(define-read-only (get-validator-info (validator principal))
    (map-get? validators { validator: validator })
)

;; Get validator reputation score
(define-read-only (get-reputation-score (validator principal))
    (match (map-get? validators { validator: validator })
        validator-data (ok (get reputation-score validator-data))
        ERR-VALIDATOR-NOT-FOUND
    )
)

;; Check if validator is in good standing
(define-read-only (is-good-standing (validator principal))
    (match (map-get? validators { validator: validator })
        validator-data
            (ok (and
                (>= (get reputation-score validator-data) MIN-REPUTATION-SCORE)
                (get is-active validator-data)
            ))
        ERR-VALIDATOR-NOT-FOUND
    )
)

;; Get uptime percentage
(define-read-only (get-uptime-percentage (validator principal))
    (match (map-get? validators { validator: validator })
        validator-data
            (let
                (
                    (total (get total-blocks validator-data))
                    (missed (get missed-blocks validator-data))
                )
                (if (> total u0)
                    (ok (/ (* (- total missed) u100) total))
                    (ok u100)
                )
            )
        ERR-VALIDATOR-NOT-FOUND
    )
)

;; Get consensus participation rate
(define-read-only (get-consensus-rate (validator principal))
    (match (map-get? validators { validator: validator })
        validator-data
            (let
                (
                    (participations (get consensus-participations validator-data))
                    (opportunities (get total-consensus-opportunities validator-data))
                )
                (if (> opportunities u0)
                    (ok (/ (* participations u100) opportunities))
                    (ok u100)
                )
            )
        ERR-VALIDATOR-NOT-FOUND
    )
)

;; Get historical reputation score
(define-read-only (get-historical-score (validator principal) (epoch uint))
    (map-get? reputation-history { validator: validator, epoch: epoch })
)

;; Check if oracle operator is authorized
(define-read-only (is-authorized-oracle (operator principal))
    (default-to false (get authorized (map-get? oracle-operators { operator: operator })))
)

;; Get contract active status
(define-read-only (get-contract-active)
    (var-get contract-active)
)

;; Get total validators count
(define-read-only (get-total-validators)
    (var-get total-validators)
)

;; Get stake-weighted network average score
(define-read-only (get-stake-weighted-average (validators-list (list 100 principal)))
    (let
        (
            (result (fold calculate-weighted-contribution validators-list { total-stake: u0, weighted-sum: u0 }))
        )
        (if (> (get total-stake result) u0)
            (ok (/ (get weighted-sum result) (get total-stake result)))
            (ok u0)
        )
    )
)

;; private functions
;;

;; Helper function to get minimum of two values
(define-private (min (a uint) (b uint))
    (if (< a b) a b)
)

;; Calculate and update reputation score
(define-private (calculate-and-update-score (validator principal))
    (match (map-get? validators { validator: validator })
        validator-data
            (let
                (
                    ;; Calculate uptime score (0-100)
                    (total-blocks (get total-blocks validator-data))
                    (missed-blocks (get missed-blocks validator-data))
                    (uptime-score (if (> total-blocks u0)
                        (/ (* (- total-blocks missed-blocks) u100) total-blocks)
                        u100
                    ))

                    ;; Calculate consensus participation score (0-100)
                    (participations (get consensus-participations validator-data))
                    (opportunities (get total-consensus-opportunities validator-data))
                    (consensus-score (if (> opportunities u0)
                        (/ (* participations u100) opportunities)
                        u100
                    ))

                    ;; Calculate slashing penalty (deduct 10 points per slash, max 100 points)
                    (slashing-penalty (min (* (get slashing-count validator-data) u10) u100))
                    (slashing-score (- u100 slashing-penalty))

                    ;; Weighted average calculation
                    (weighted-uptime (/ (* uptime-score UPTIME-WEIGHT) u100))
                    (weighted-consensus (/ (* consensus-score CONSENSUS-WEIGHT) u100))
                    (weighted-slashing (/ (* slashing-score SLASHING-PENALTY-WEIGHT) u100))

                    (final-score (+ weighted-uptime (+ weighted-consensus weighted-slashing)))
                )

                (map-set validators
                    { validator: validator }
                    (merge validator-data { reputation-score: final-score })
                )
                (ok final-score)
            )
        ERR-VALIDATOR-NOT-FOUND
    )
)

;; Helper for stake-weighted average calculation
(define-private (calculate-weighted-contribution
    (validator principal)
    (acc { total-stake: uint, weighted-sum: uint }))
    (match (map-get? validators { validator: validator })
        validator-data
            (let
                (
                    (stake (get stake-amount validator-data))
                    (score (get reputation-score validator-data))
                    (contribution (* stake score))
                )
                {
                    total-stake: (+ (get total-stake acc) stake),
                    weighted-sum: (+ (get weighted-sum acc) contribution)
                }
            )
        acc
    )
)
