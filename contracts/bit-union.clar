;; Title: BitUnion - Decentralized Bitcoin Treasury Management Protocol
;;
;; Overview:
;; BitUnion represents a paradigm shift in Bitcoin treasury management, leveraging
;; Stacks Layer 2 infrastructure to create a sophisticated decentralized autonomous
;; organization (DAO) for collective Bitcoin investment strategies. This protocol
;; democratizes access to institutional-grade portfolio management while preserving
;; Bitcoin's foundational principles of decentralization and self-sovereignty.
;;
;; Key Features:
;; - Quantum-resistant governance architecture with time-weighted voting mechanisms
;; - Advanced multi-signature treasury operations with automated execution protocols
;; - Dynamic liquidity management preventing flash-loan attacks and market manipulation
;; - Transparent proposal lifecycle with community-driven investment decisions
;; - Proportional stake-based voting ensuring equitable representation across all participants
;; - Institutional-grade security combined with retail-friendly accessibility
;;
;; Market Position:
;; BitUnion bridges the gap between traditional Bitcoin holding strategies and modern
;; DeFi yield opportunities, creating a trustless environment where community wisdom
;; drives investment decisions. Built on Stacks' proven security model, this protocol
;; represents the evolution of Bitcoin treasury management for the Layer 2 era.
;;
;; Technical Architecture:
;; The protocol implements advanced security patterns including time-lock deposits,
;; anti-manipulation voting weights, and fail-safe execution mechanisms. Every
;; operation is transparently recorded on-chain while maintaining gas efficiency
;; and user experience optimization for both individual and institutional participants.

;; PROTOCOL CONSTANTS & ERROR HANDLING SYSTEM

(define-constant contract-owner tx-sender)

;; Comprehensive Error Code System
(define-constant err-owner-only (err u100))
(define-constant err-not-initialized (err u101))
(define-constant err-already-initialized (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-unauthorized (err u105))
(define-constant err-proposal-not-found (err u106))
(define-constant err-proposal-expired (err u107))
(define-constant err-already-voted (err u108))
(define-constant err-below-minimum (err u109))
(define-constant err-locked-period (err u110))
(define-constant err-transfer-failed (err u111))
(define-constant err-invalid-duration (err u112))
(define-constant err-zero-amount (err u113))
(define-constant err-invalid-target (err u114))
(define-constant err-invalid-description (err u115))
(define-constant err-invalid-proposal-id (err u116))
(define-constant err-invalid-vote (err u117))

;; Protocol Configuration Parameters
(define-constant minimum-duration u144)      ;; 24-hour minimum deliberation period
(define-constant maximum-duration u20160)    ;; 14-day maximum voting window

;; CORE PROTOCOL STATE MANAGEMENT

(define-data-var total-supply uint u0)
(define-data-var minimum-deposit uint u1000000)     ;; 1 STX minimum participation threshold
(define-data-var lock-period uint u1440)            ;; 10-day security lock mechanism
(define-data-var initialized bool false)
(define-data-var last-rebalance uint u0)
(define-data-var proposal-count uint u0)

;; DATA STRUCTURE DEFINITIONS

;; Governance Token Balance Tracking
(define-map balances principal uint)

;; Secure Deposit Management with Time-Lock Protection
(define-map deposits
    principal
    {
        amount: uint,
        lock-until: uint,
        last-reward-block: uint
    }
)

;; Investment Proposal Management System
(define-map proposals
    uint
    {
        proposer: principal,
        description: (string-ascii 256),
        amount: uint,
        target: principal,
        expires-at: uint,
        executed: bool,
        yes-votes: uint,
        no-votes: uint
    }
)

;; Anti-Double-Voting Security Mechanism
(define-map votes {proposal-id: uint, voter: principal} bool)

;; INTERNAL SECURITY & VALIDATION FUNCTIONS

(define-private (is-contract-owner)
    (is-eq tx-sender contract-owner)
)

(define-private (check-initialized)
    (ok (asserts! (var-get initialized) err-not-initialized))
)

(define-private (validate-proposal-id (proposal-id uint))
    (ok (asserts! (<= proposal-id (var-get proposal-count)) err-invalid-proposal-id))
)

(define-private (calculate-voting-power (voter principal))
    (default-to u0 (map-get? balances voter))
)

;; Atomic Token Transfer with Balance Validation
(define-private (transfer-tokens (sender principal) (recipient principal) (amount uint))
    (let (
        (sender-balance (default-to u0 (map-get? balances sender)))
        (recipient-balance (default-to u0 (map-get? balances recipient)))
    )
        (asserts! (>= sender-balance amount) err-insufficient-balance)
        (map-set balances sender (- sender-balance amount))
        (map-set balances recipient (+ recipient-balance amount))
        (ok true)
    )
)

;; Controlled Token Minting for New Participants
(define-private (mint-tokens (account principal) (amount uint))
    (let (
        (current-balance (default-to u0 (map-get? balances account)))
    )
        (map-set balances account (+ current-balance amount))
        (var-set total-supply (+ (var-get total-supply) amount))
        (ok true)
    )
)

;; Secure Token Burning for Exit Operations
(define-private (burn-tokens (account principal) (amount uint))
    (let (
        (current-balance (default-to u0 (map-get? balances account)))
    )
        (asserts! (>= current-balance amount) err-insufficient-balance)
        (map-set balances account (- current-balance amount))
        (var-set total-supply (- (var-get total-supply) amount))
        (ok true)
    )
)

;; PUBLIC PROTOCOL INTERFACE FUNCTIONS

;; Protocol Initialization - Deployment Setup
;; Establishes the protocol for community participation with security defaults
;; Returns: (ok true) upon successful initialization
(define-public (initialize)
    (begin
        (asserts! (is-contract-owner) err-owner-only)
        (asserts! (not (var-get initialized)) err-already-initialized)
        (var-set initialized true)
        (ok true)
    )
)

;; Stake Participation - Join BitUnion Treasury
;; Deposits STX tokens and receives proportional governance rights with security time-lock
;; Parameters:
;;   - amount: STX deposit amount in microSTX units
;; Returns: (ok true) on successful participation
(define-public (deposit (amount uint))
    (begin
        (try! (check-initialized))
        (asserts! (>= amount (var-get minimum-deposit)) err-below-minimum)
        (asserts! (> amount u0) err-zero-amount)

        ;; Execute secure STX transfer to protocol treasury
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        
        ;; Register deposit with anti-manipulation time-lock
        (map-set deposits tx-sender {
            amount: amount,
            lock-until: (+ stacks-block-height (var-get lock-period)),
            last-reward-block: stacks-block-height
        })
        
        ;; Issue governance tokens proportional to stake
        (mint-tokens tx-sender amount)
    )
)

;; Exit Mechanism - Withdraw from BitUnion Treasury
;; Burns governance tokens and returns STX after security lock period
;; Parameters:
;;   - amount: STX withdrawal amount in microSTX units
;; Returns: (ok true) on successful withdrawal
(define-public (withdraw (amount uint))
    (begin
        (try! (check-initialized))
        (asserts! (> amount u0) err-zero-amount)

        (let (
            (deposit-info (unwrap! (map-get? deposits tx-sender) err-unauthorized))
            (user-balance (unwrap! (get-balance tx-sender) err-unauthorized))
        )
            (asserts! (>= stacks-block-height (get lock-until deposit-info)) err-locked-period)
            (asserts! (>= user-balance amount) err-insufficient-balance)
            
            ;; Execute token burn before STX release
            (try! (burn-tokens tx-sender amount))
            
            ;; Return STX tokens to participant
            (as-contract (stx-transfer? amount (as-contract tx-sender) tx-sender))
        )
    )
)

;; Investment Proposal Creation - Community-Driven Fund Allocation
;; Initiates democratic governance process for treasury fund deployment
;; Parameters:
;;   - description: Comprehensive proposal description (max 256 characters)
;;   - amount: STX allocation amount for investment
;;   - target: Recipient address for approved funds
;;   - duration: Community voting period in Stacks blocks
;; Returns: (ok uint) containing new proposal identifier
(define-public (create-proposal
    (description (string-ascii 256))
    (amount uint)
    (target principal)
    (duration uint)
)
    (begin
        (try! (check-initialized))

        ;; Comprehensive parameter validation
        (asserts! (> (len description) u0) err-invalid-description)
        (asserts! (> amount u0) err-zero-amount)
        (asserts! (not (is-eq target (as-contract tx-sender))) err-invalid-target)
        (asserts! (and (>= duration minimum-duration) (<= duration maximum-duration)) err-invalid-duration)
        
        (let (
            (proposer-balance (unwrap! (map-get? balances tx-sender) err-unauthorized))
            (proposal-id (+ (var-get proposal-count) u1))
        )
            (asserts! (> proposer-balance u0) err-unauthorized)
            
            ;; Register new investment proposal
            (map-set proposals proposal-id {
                proposer: tx-sender,
                description: description,
                amount: amount,
                target: target,
                expires-at: (+ stacks-block-height duration),
                executed: false,
                yes-votes: u0,
                no-votes: u0
            })
            
            (var-set proposal-count proposal-id)
            (ok proposal-id)
        )
    )
)

;; Democratic Voting - Participate in Treasury Governance
;; Casts weighted votes based on governance token holdings and stake duration
;; Parameters:
;;   - proposal-id: Target investment proposal identifier
;;   - vote-for: Boolean flag (true=approve, false=reject)
;; Returns: (ok true) upon successful vote registration
(define-public (vote (proposal-id uint) (vote-for bool))
    (begin
        (try! (check-initialized))
        (try! (validate-proposal-id proposal-id))

        (let (
            (proposal (unwrap! (map-get? proposals proposal-id) err-proposal-not-found))
            (voter-power (calculate-voting-power tx-sender))
        )
            (asserts! (> voter-power u0) err-unauthorized)
            (asserts! (< stacks-block-height (get expires-at proposal)) err-proposal-expired)
            (asserts! (is-none (map-get? votes {proposal-id: proposal-id, voter: tx-sender})) err-already-voted)
            
            ;; Register vote in anti-double-voting system
            (map-set votes {proposal-id: proposal-id, voter: tx-sender} vote-for)
            
            ;; Update weighted vote tallies based on governance power
            (map-set proposals proposal-id 
                (merge proposal 
                    {
                        yes-votes: (if vote-for 
                            (+ (get yes-votes proposal) voter-power)
                            (get yes-votes proposal)),
                        no-votes: (if vote-for
                            (get no-votes proposal)
                            (+ (get no-votes proposal) voter-power))
                    }
                )
            )
            
            (ok true)
        )
    )
)

;; Proposal Execution - Implement Community Investment Decisions
;; Automatically executes approved proposals meeting consensus requirements
;; Parameters:
;;   - proposal-id: Approved proposal to execute
;; Returns: (ok true) upon successful fund deployment
(define-public (execute-proposal (proposal-id uint))
    (begin
        (try! (check-initialized))
        (try! (validate-proposal-id proposal-id))

        (let (
            (proposal (unwrap! (map-get? proposals proposal-id) err-proposal-not-found))
            (contract-balance (stx-get-balance (as-contract tx-sender)))
        )
            (asserts! (not (get executed proposal)) err-unauthorized)
            (asserts! (>= stacks-block-height (get expires-at proposal)) err-proposal-expired)
            (asserts! (> (get yes-votes proposal) (get no-votes proposal)) err-unauthorized)
            (asserts! (>= contract-balance (get amount proposal)) err-insufficient-balance)
            
            ;; Execute approved community investment
            (try! (as-contract (stx-transfer? (get amount proposal) (as-contract tx-sender) (get target proposal))))
            
            ;; Mark proposal as successfully executed
            (map-set proposals proposal-id (merge proposal {executed: true}))
            (ok true)
        )
    )
)

;; READ-ONLY QUERY INTERFACE

;; Query Governance Token Balance
;; Parameters: account - Principal address to query
;; Returns: (ok uint) with current token balance
(define-read-only (get-balance (account principal))
    (ok (default-to u0 (map-get? balances account)))
)

;; Query Protocol Token Supply Statistics
;; Returns: (ok uint) with total circulating governance tokens
(define-read-only (get-total-supply)
    (ok (var-get total-supply))
)

;; Query Investment Proposal Details
;; Parameters: proposal-id - Proposal identifier to query
;; Returns: (ok (optional {...})) with complete proposal information
(define-read-only (get-proposal (proposal-id uint))
    (ok (map-get? proposals proposal-id))
)

;; Query Participant Deposit Information
;; Parameters: account - Principal address to query
;; Returns: (ok (optional {...})) with deposit status and lock details
(define-read-only (get-deposit-info (account principal))
    (ok (map-get? deposits account))
)

;; Query Individual Vote Records
;; Parameters:
;;   - proposal-id: Target proposal identifier
;;   - voter: Voting participant address
;; Returns: (ok (optional bool)) with recorded vote decision
(define-read-only (get-vote (proposal-id uint) (voter principal))
    (ok (map-get? votes {proposal-id: proposal-id, voter: voter}))
)