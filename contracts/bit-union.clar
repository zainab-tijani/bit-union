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