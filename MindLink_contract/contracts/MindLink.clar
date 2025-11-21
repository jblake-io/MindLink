;; title: MindLink
;; version: 1.0.0
;; summary: Neurotechnology protocol tracking brain-computer interface development
;; description: A smart contract for tracking direct cognition tech and neural symbiosis
;;              advancement through tokenized exposure

;; token definitions
(define-fungible-token mindlink-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-milestone-exists (err u104))
(define-constant err-milestone-not-found (err u105))
(define-constant err-invalid-parameters (err u106))

;; Token constants
(define-constant token-name "MindLink Token")
(define-constant token-symbol "MIND")
(define-constant token-decimals u6)
(define-constant token-uri u"https://mindlink.network/token-metadata.json")

;; data vars
(define-data-var total-milestones uint u0)
(define-data-var total-contributions uint u0)
(define-data-var protocol-paused bool false)
(define-data-var neural-symbiosis-index uint u0)

;; data maps
;; Track BCI development milestones
(define-map milestones
    uint
    {
        title: (string-ascii 100),
        description: (string-ascii 500),
        category: (string-ascii 50),
        achievement-date: uint,
        contributor: principal,
        verified: bool,
        reward-amount: uint
    }
)

;; Track individual researcher/contributor progress
(define-map contributor-stats
    principal
    {
        total-contributions: uint,
        milestones-achieved: uint,
        reputation-score: uint,
        last-contribution: uint
    }
)

;; Technology advancement categories
(define-map tech-categories
    (string-ascii 50)
    {
        total-milestones: uint,
        advancement-level: uint,
        active: bool
    }
)

;; Authorized verifiers for milestone validation
(define-map authorized-verifiers principal bool)

;; Token holder staking for governance
(define-map staked-tokens
    principal
    {
        amount: uint,
        staked-at: uint,
        unlock-height: uint
    }
)

;; public functions

;; SIP-010 Standard Functions
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-authorized)
        (asserts! (> amount u0) err-invalid-amount)
        (try! (ft-transfer? mindlink-token amount sender recipient))
        (match memo to-print (print to-print) 0x)
        (ok true)
    )
)

(define-read-only (get-name)
    (ok token-name)
)

(define-read-only (get-symbol)
    (ok token-symbol)
)

(define-read-only (get-decimals)
    (ok token-decimals)
)

(define-read-only (get-balance (account principal))
    (ok (ft-get-balance mindlink-token account))
)

(define-read-only (get-total-supply)
    (ok (ft-get-supply mindlink-token))
)

(define-read-only (get-token-uri)
    (ok (some token-uri))
)

;; Mint tokens (only contract owner)
(define-public (mint (amount uint) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> amount u0) err-invalid-amount)
        (ft-mint? mindlink-token amount recipient)
    )
)

;; Record a new BCI development milestone
(define-public (record-milestone
    (title (string-ascii 100))
    (description (string-ascii 500))
    (category (string-ascii 50))
    (reward-amount uint))
    (let
        (
            (milestone-id (+ (var-get total-milestones) u1))
            (contributor-data (default-to
                {total-contributions: u0, milestones-achieved: u0, reputation-score: u0, last-contribution: u0}
                (map-get? contributor-stats tx-sender)))
        )
        (asserts! (not (var-get protocol-paused)) err-not-authorized)
        (asserts! (> (len title) u0) err-invalid-parameters)

        ;; Store milestone
        (map-set milestones milestone-id {
            title: title,
            description: description,
            category: category,
            achievement-date: stacks-block-height,
            contributor: tx-sender,
            verified: false,
            reward-amount: reward-amount
        })

        ;; Update contributor stats
        (map-set contributor-stats tx-sender {
            total-contributions: (+ (get total-contributions contributor-data) u1),
            milestones-achieved: (get milestones-achieved contributor-data),
            reputation-score: (+ (get reputation-score contributor-data) u10),
            last-contribution: stacks-block-height
        })

        ;; Update category stats
        (update-category-stats category)

        ;; Increment counters
        (var-set total-milestones milestone-id)
        (var-set total-contributions (+ (var-get total-contributions) u1))

        (print {event: "milestone-recorded", milestone-id: milestone-id, contributor: tx-sender})
        (ok milestone-id)
    )
)

;; Verify a milestone (only authorized verifiers)
(define-public (verify-milestone (milestone-id uint))
    (let
        (
            (milestone (unwrap! (map-get? milestones milestone-id) err-milestone-not-found))
            (contributor (get contributor milestone))
            (reward (get reward-amount milestone))
            (contributor-data (unwrap! (map-get? contributor-stats contributor) err-not-authorized))
        )
        (asserts! (is-authorized-verifier tx-sender) err-not-authorized)
        (asserts! (not (get verified milestone)) err-milestone-exists)

        ;; Mark as verified
        (map-set milestones milestone-id (merge milestone {verified: true}))

        ;; Update contributor stats
        (map-set contributor-stats contributor {
            total-contributions: (get total-contributions contributor-data),
            milestones-achieved: (+ (get milestones-achieved contributor-data) u1),
            reputation-score: (+ (get reputation-score contributor-data) u50),
            last-contribution: (get last-contribution contributor-data)
        })

        ;; Reward contributor with tokens
        (if (> reward u0)
            (try! (ft-mint? mindlink-token reward contributor))
            true
        )

        ;; Update neural symbiosis index
        (var-set neural-symbiosis-index (+ (var-get neural-symbiosis-index) u1))

        (print {event: "milestone-verified", milestone-id: milestone-id, contributor: contributor})
        (ok true)
    )
)

;; Stake tokens for governance participation
(define-public (stake-tokens (amount uint) (lock-period uint))
    (let
        (
            (current-balance (ft-get-balance mindlink-token tx-sender))
        )
        (asserts! (>= current-balance amount) err-insufficient-balance)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (>= lock-period u144) err-invalid-parameters) ;; Min 1 day lock

        ;; Transfer tokens to contract
        (try! (ft-transfer? mindlink-token amount tx-sender (as-contract tx-sender)))

        ;; Record stake
        (map-set staked-tokens tx-sender {
            amount: amount,
            staked-at: stacks-block-height,
            unlock-height: (+ stacks-block-height lock-period)
        })

        (print {event: "tokens-staked", amount: amount, unlock-height: (+ stacks-block-height lock-period)})
        (ok true)
    )
)

;; Unstake tokens after lock period
(define-public (unstake-tokens)
    (let
        (
            (stake-info (unwrap! (map-get? staked-tokens tx-sender) err-not-authorized))
            (staked-amount (get amount stake-info))
            (unlock-height (get unlock-height stake-info))
        )
        (asserts! (>= stacks-block-height unlock-height) err-not-authorized)

        ;; Return tokens to user
        (try! (as-contract (ft-transfer? mindlink-token staked-amount tx-sender tx-sender)))

        ;; Remove stake record
        (map-delete staked-tokens tx-sender)

        (print {event: "tokens-unstaked", amount: staked-amount})
        (ok true)
    )
)

;; Add authorized verifier (only contract owner)
(define-public (add-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-verifiers verifier true)
        (ok true)
    )
)

;; Remove authorized verifier (only contract owner)
(define-public (remove-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-delete authorized-verifiers verifier)
        (ok true)
    )
)

;; Pause/unpause protocol (only contract owner)
(define-public (set-protocol-paused (paused bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set protocol-paused paused)
        (ok true)
    )
)

;; Initialize a technology category
(define-public (init-tech-category (category (string-ascii 50)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set tech-categories category {
            total-milestones: u0,
            advancement-level: u0,
            active: true
        })
        (ok true)
    )
)

;; read only functions

;; Get milestone details
(define-read-only (get-milestone (milestone-id uint))
    (map-get? milestones milestone-id)
)

;; Get contributor statistics
(define-read-only (get-contributor-stats (contributor principal))
    (map-get? contributor-stats contributor)
)

;; Get technology category info
(define-read-only (get-tech-category (category (string-ascii 50)))
    (map-get? tech-categories category)
)

;; Check if address is authorized verifier
(define-read-only (is-authorized-verifier (address principal))
    (default-to false (map-get? authorized-verifiers address))
)

;; Get staking info
(define-read-only (get-stake-info (staker principal))
    (map-get? staked-tokens staker)
)

;; Get protocol statistics
(define-read-only (get-protocol-stats)
    (ok {
        total-milestones: (var-get total-milestones),
        total-contributions: (var-get total-contributions),
        neural-symbiosis-index: (var-get neural-symbiosis-index),
        protocol-paused: (var-get protocol-paused)
    })
)

;; Get neural symbiosis index
(define-read-only (get-neural-symbiosis-index)
    (ok (var-get neural-symbiosis-index))
)

;; Check if protocol is paused
(define-read-only (is-protocol-paused)
    (ok (var-get protocol-paused))
)

;; private functions

;; Update category statistics
(define-private (update-category-stats (category (string-ascii 50)))
    (let
        (
            (category-data (default-to
                {total-milestones: u0, advancement-level: u0, active: true}
                (map-get? tech-categories category)))
        )
        (map-set tech-categories category {
            total-milestones: (+ (get total-milestones category-data) u1),
            advancement-level: (+ (get advancement-level category-data) u1),
            active: (get active category-data)
        })
    )
)

;; Initialize default categories on deployment
(begin
    (map-set tech-categories "BCI-Hardware" {total-milestones: u0, advancement-level: u0, active: true})
    (map-set tech-categories "Neural-Interface" {total-milestones: u0, advancement-level: u0, active: true})
    (map-set tech-categories "Cognition-Tech" {total-milestones: u0, advancement-level: u0, active: true})
    (map-set tech-categories "Neural-Symbiosis" {total-milestones: u0, advancement-level: u0, active: true})
    (map-set tech-categories "Direct-Mind-Control" {total-milestones: u0, advancement-level: u0, active: true})
    (map-set authorized-verifiers contract-owner true)
)
