;; title: AssessorScore
;; version: 1.0.0
;; summary: Insurance claim assessor reputation oracle
;; description: Tracks assessment accuracy, dispute rates, and settlement fairness
;; with oracular baseline comparisons for insurance claim assessors

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-value (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-assessor-not-registered (err u105))

;; Minimum scores to maintain good standing (out of 10000 for precision)
(define-constant min-accuracy-score u7000)
(define-constant min-fairness-score u7000)
(define-constant max-dispute-rate u3000)

;; Data Variables
(define-data-var oracle-baseline-accuracy uint u8500) ;; 85% baseline
(define-data-var oracle-baseline-fairness uint u8000) ;; 80% baseline
(define-data-var oracle-baseline-dispute-rate uint u1500) ;; 15% baseline
(define-data-var total-assessors uint u0)

;; Data Maps

;; Assessor profile and registration
(define-map assessors
    principal
    {
        registered: bool,
        registration-block: uint,
        total-claims-assessed: uint,
        active: bool
    }
)

;; Assessor performance metrics
(define-map assessor-metrics
    principal
    {
        accuracy-score: uint, ;; Out of 10000 (e.g., 8500 = 85%)
        dispute-rate: uint, ;; Out of 10000
        fairness-score: uint, ;; Out of 10000
        total-disputes: uint,
        resolved-disputes: uint,
        favorable-resolutions: uint, ;; Resolutions in favor of claimant
        last-updated: uint
    }
)

;; Individual claim assessments
(define-map claim-assessments
    {assessor: principal, claim-id: uint}
    {
        assessment-date: uint,
        claim-amount: uint,
        approved-amount: uint,
        disputed: bool,
        dispute-resolved: bool,
        resolution-outcome: (optional bool), ;; true if favorable to claimant
        accuracy-rating: (optional uint) ;; Post-resolution accuracy rating
    }
)

;; Track claim IDs per assessor
(define-map assessor-claim-count principal uint)

;; Authorized oracles that can submit updates
(define-map authorized-oracles principal bool)

;; Public Functions

;; Register a new assessor
(define-public (register-assessor (assessor principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (is-none (map-get? assessors assessor)) err-already-exists)

        (map-set assessors assessor {
            registered: true,
            registration-block: stacks-block-height,
            total-claims-assessed: u0,
            active: true
        })

        (map-set assessor-metrics assessor {
            accuracy-score: u0,
            dispute-rate: u0,
            fairness-score: u0,
            total-disputes: u0,
            resolved-disputes: u0,
            favorable-resolutions: u0,
            last-updated: stacks-block-height
        })

        (var-set total-assessors (+ (var-get total-assessors) u1))
        (ok true)
    )
)

;; Deactivate an assessor
(define-public (deactivate-assessor (assessor principal))
    (let ((assessor-data (unwrap! (map-get? assessors assessor) err-not-found)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (map-set assessors assessor
            (merge assessor-data {active: false})
        )
        (ok true)
    )
)

;; Add an authorized oracle
(define-public (add-oracle (oracle principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-oracles oracle true))
    )
)

;; Remove an authorized oracle
(define-public (remove-oracle (oracle principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-delete authorized-oracles oracle))
    )
)

;; Record a new claim assessment
(define-public (record-assessment
    (assessor principal)
    (claim-amount uint)
    (approved-amount uint))
    (let (
        (assessor-data (unwrap! (map-get? assessors assessor) err-assessor-not-registered))
        (claim-count (default-to u0 (map-get? assessor-claim-count assessor)))
        (new-claim-id (+ claim-count u1))
    )
        (asserts! (or (is-eq tx-sender contract-owner)
                     (is-oracle-authorized tx-sender)) err-unauthorized)
        (asserts! (get active assessor-data) err-unauthorized)
        (asserts! (<= approved-amount claim-amount) err-invalid-value)

        ;; Record the assessment
        (map-set claim-assessments
            {assessor: assessor, claim-id: new-claim-id}
            {
                assessment-date: stacks-block-height,
                claim-amount: claim-amount,
                approved-amount: approved-amount,
                disputed: false,
                dispute-resolved: false,
                resolution-outcome: none,
                accuracy-rating: none
            }
        )

        ;; Update assessor claim count
        (map-set assessor-claim-count assessor new-claim-id)

        ;; Update total claims assessed
        (map-set assessors assessor
            (merge assessor-data {
                total-claims-assessed: (+ (get total-claims-assessed assessor-data) u1)
            })
        )

        (ok new-claim-id)
    )
)

;; Record a dispute
(define-public (record-dispute
    (assessor principal)
    (claim-id uint))
    (let (
        (assessment (unwrap! (map-get? claim-assessments {assessor: assessor, claim-id: claim-id}) err-not-found))
        (metrics (unwrap! (map-get? assessor-metrics assessor) err-not-found))
    )
        (asserts! (or (is-eq tx-sender contract-owner)
                     (is-oracle-authorized tx-sender)) err-unauthorized)
        (asserts! (not (get disputed assessment)) err-already-exists)

        ;; Update assessment as disputed
        (map-set claim-assessments
            {assessor: assessor, claim-id: claim-id}
            (merge assessment {disputed: true})
        )

        ;; Update metrics
        (map-set assessor-metrics assessor
            (merge metrics {
                total-disputes: (+ (get total-disputes metrics) u1),
                last-updated: stacks-block-height
            })
        )

        (ok true)
    )
)

;; Resolve a dispute
(define-public (resolve-dispute
    (assessor principal)
    (claim-id uint)
    (favorable-to-claimant bool)
    (accuracy-rating uint))
    (let (
        (assessment (unwrap! (map-get? claim-assessments {assessor: assessor, claim-id: claim-id}) err-not-found))
        (metrics (unwrap! (map-get? assessor-metrics assessor) err-not-found))
    )
        (asserts! (or (is-eq tx-sender contract-owner)
                     (is-oracle-authorized tx-sender)) err-unauthorized)
        (asserts! (get disputed assessment) err-invalid-value)
        (asserts! (not (get dispute-resolved assessment)) err-already-exists)
        (asserts! (<= accuracy-rating u10000) err-invalid-value)

        ;; Update assessment with resolution
        (map-set claim-assessments
            {assessor: assessor, claim-id: claim-id}
            (merge assessment {
                dispute-resolved: true,
                resolution-outcome: (some favorable-to-claimant),
                accuracy-rating: (some accuracy-rating)
            })
        )

        ;; Update metrics
        (let (
            (new-resolved (+ (get resolved-disputes metrics) u1))
            (new-favorable (if favorable-to-claimant
                             (+ (get favorable-resolutions metrics) u1)
                             (get favorable-resolutions metrics)))
        )
            (map-set assessor-metrics assessor
                (merge metrics {
                    resolved-disputes: new-resolved,
                    favorable-resolutions: new-favorable,
                    last-updated: stacks-block-height
                })
            )
        )

        (ok true)
    )
)

;; Update assessor metrics (calculated by oracle)
(define-public (update-metrics
    (assessor principal)
    (accuracy-score uint)
    (dispute-rate uint)
    (fairness-score uint))
    (let (
        (metrics (unwrap! (map-get? assessor-metrics assessor) err-not-found))
    )
        (asserts! (or (is-eq tx-sender contract-owner)
                     (is-oracle-authorized tx-sender)) err-unauthorized)
        (asserts! (<= accuracy-score u10000) err-invalid-value)
        (asserts! (<= dispute-rate u10000) err-invalid-value)
        (asserts! (<= fairness-score u10000) err-invalid-value)

        (map-set assessor-metrics assessor
            (merge metrics {
                accuracy-score: accuracy-score,
                dispute-rate: dispute-rate,
                fairness-score: fairness-score,
                last-updated: stacks-block-height
            })
        )

        (ok true)
    )
)

;; Update oracle baselines
(define-public (update-baselines
    (accuracy uint)
    (fairness uint)
    (dispute-rate uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= accuracy u10000) err-invalid-value)
        (asserts! (<= fairness u10000) err-invalid-value)
        (asserts! (<= dispute-rate u10000) err-invalid-value)

        (var-set oracle-baseline-accuracy accuracy)
        (var-set oracle-baseline-fairness fairness)
        (var-set oracle-baseline-dispute-rate dispute-rate)

        (ok true)
    )
)

;; Read-only Functions

;; Get assessor profile
(define-read-only (get-assessor (assessor principal))
    (ok (map-get? assessors assessor))
)

;; Get assessor metrics
(define-read-only (get-assessor-metrics (assessor principal))
    (ok (map-get? assessor-metrics assessor))
)

;; Get claim assessment details
(define-read-only (get-claim-assessment (assessor principal) (claim-id uint))
    (ok (map-get? claim-assessments {assessor: assessor, claim-id: claim-id}))
)

;; Get assessor claim count
(define-read-only (get-assessor-claim-count (assessor principal))
    (ok (default-to u0 (map-get? assessor-claim-count assessor)))
)

;; Check if assessor is in good standing
(define-read-only (is-in-good-standing (assessor principal))
    (match (map-get? assessor-metrics assessor)
        metrics (ok (and
            (>= (get accuracy-score metrics) min-accuracy-score)
            (>= (get fairness-score metrics) min-fairness-score)
            (<= (get dispute-rate metrics) max-dispute-rate)
        ))
        (ok false)
    )
)

;; Compare assessor to oracle baseline
(define-read-only (compare-to-baseline (assessor principal))
    (match (map-get? assessor-metrics assessor)
        metrics (ok {
            accuracy-delta: (if (>= (get accuracy-score metrics) (var-get oracle-baseline-accuracy))
                              (- (get accuracy-score metrics) (var-get oracle-baseline-accuracy))
                              (- (var-get oracle-baseline-accuracy) (get accuracy-score metrics))),
            accuracy-above-baseline: (>= (get accuracy-score metrics) (var-get oracle-baseline-accuracy)),
            fairness-delta: (if (>= (get fairness-score metrics) (var-get oracle-baseline-fairness))
                              (- (get fairness-score metrics) (var-get oracle-baseline-fairness))
                              (- (var-get oracle-baseline-fairness) (get fairness-score metrics))),
            fairness-above-baseline: (>= (get fairness-score metrics) (var-get oracle-baseline-fairness)),
            dispute-delta: (if (<= (get dispute-rate metrics) (var-get oracle-baseline-dispute-rate))
                             (- (var-get oracle-baseline-dispute-rate) (get dispute-rate metrics))
                             (- (get dispute-rate metrics) (var-get oracle-baseline-dispute-rate))),
            dispute-below-baseline: (<= (get dispute-rate metrics) (var-get oracle-baseline-dispute-rate))
        })
        err-not-found
    )
)

;; Get oracle baselines
(define-read-only (get-oracle-baselines)
    (ok {
        accuracy: (var-get oracle-baseline-accuracy),
        fairness: (var-get oracle-baseline-fairness),
        dispute-rate: (var-get oracle-baseline-dispute-rate)
    })
)

;; Get total number of assessors
(define-read-only (get-total-assessors)
    (ok (var-get total-assessors))
)

;; Check if oracle is authorized
(define-read-only (is-oracle-authorized (oracle principal))
    (default-to false (map-get? authorized-oracles oracle))
)

;; Get comprehensive assessor report
(define-read-only (get-assessor-report (assessor principal))
    (let (
        (profile (unwrap! (map-get? assessors assessor) err-not-found))
        (metrics (unwrap! (map-get? assessor-metrics assessor) err-not-found))
        (claim-count (default-to u0 (map-get? assessor-claim-count assessor)))
    )
        (ok {
            profile: profile,
            metrics: metrics,
            total-claims: claim-count,
            in-good-standing: (and
                (>= (get accuracy-score metrics) min-accuracy-score)
                (>= (get fairness-score metrics) min-fairness-score)
                (<= (get dispute-rate metrics) max-dispute-rate)
            ),
            baseline-comparison: {
                accuracy-above-baseline: (>= (get accuracy-score metrics) (var-get oracle-baseline-accuracy)),
                fairness-above-baseline: (>= (get fairness-score metrics) (var-get oracle-baseline-fairness)),
                dispute-below-baseline: (<= (get dispute-rate metrics) (var-get oracle-baseline-dispute-rate))
            }
        })
    )
)
