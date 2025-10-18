
;; title: emoji-design
;; version: 1.0.0
;; summary: IP registry smart contract for emoji and digital icon design intellectual property
;; description: This contract allows creators to register, manage, and transfer ownership of emoji and digital icon designs with on-chain IP protection

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-transfer-failed (err u105))

;; data vars
;;
(define-data-var design-counter uint u0)

;; data maps
;;
;; Map design ID to design metadata
(define-map designs
    uint
    {
        name: (string-ascii 50),
        description: (string-utf8 500),
        creator: principal,
        owner: principal,
        ipfs-hash: (string-ascii 100),
        created-at: uint,
        license-type: (string-ascii 20),
        is-active: bool
    }
)

;; Map to track designs by creator
(define-map creator-designs
    principal
    (list 100 uint)
)

;; Map to track designs by owner (for transferred designs)
(define-map owner-designs
    principal
    (list 100 uint)
)

;; Map to prevent duplicate IPFS hash registration
(define-map ipfs-registry
    (string-ascii 100)
    uint
)

;; public functions
;;

;; Register a new emoji/icon design
(define-public (register-design
    (name (string-ascii 50))
    (description (string-utf8 500))
    (ipfs-hash (string-ascii 100))
    (license-type (string-ascii 20)))
    (let
        (
            (design-id (+ (var-get design-counter) u1))
            (creator tx-sender)
        )
        ;; Validate inputs
        (asserts! (> (len name) u0) err-invalid-input)
        (asserts! (> (len ipfs-hash) u0) err-invalid-input)

        ;; Check if IPFS hash is already registered
        (asserts! (is-none (map-get? ipfs-registry ipfs-hash)) err-already-registered)

        ;; Register the design
        (map-set designs design-id {
            name: name,
            description: description,
            creator: creator,
            owner: creator,
            ipfs-hash: ipfs-hash,
            created-at: block-height,
            license-type: license-type,
            is-active: true
        })

        ;; Register IPFS hash
        (map-set ipfs-registry ipfs-hash design-id)

        ;; Update creator's design list
        (map-set creator-designs creator
            (unwrap! (as-max-len? (append (get-creator-design-list creator) design-id) u100) err-invalid-input))

        ;; Update owner's design list (initially same as creator)
        (map-set owner-designs creator
            (unwrap! (as-max-len? (append (get-owner-design-list creator) design-id) u100) err-invalid-input))

        ;; Increment counter
        (var-set design-counter design-id)

        (ok design-id)
    )
)

;; Transfer ownership of a design
(define-public (transfer-design (design-id uint) (new-owner principal))
    (let
        (
            (design (unwrap! (map-get? designs design-id) err-not-found))
            (current-owner (get owner design))
        )
        ;; Only current owner can transfer
        (asserts! (is-eq tx-sender current-owner) err-unauthorized)

        ;; Validate new owner
        (asserts! (not (is-eq current-owner new-owner)) err-invalid-input)

        ;; Update design ownership
        (map-set designs design-id (merge design { owner: new-owner }))

        ;; Update new owner's design list
        (map-set owner-designs new-owner
            (unwrap! (as-max-len? (append (get-owner-design-list new-owner) design-id) u100) err-invalid-input))

        (ok true)
    )
)

;; Update design metadata (only by creator)
(define-public (update-design
    (design-id uint)
    (name (string-ascii 50))
    (description (string-utf8 500))
    (license-type (string-ascii 20)))
    (let
        (
            (design (unwrap! (map-get? designs design-id) err-not-found))
            (creator (get creator design))
        )
        ;; Only creator can update metadata
        (asserts! (is-eq tx-sender creator) err-unauthorized)

        ;; Validate inputs
        (asserts! (> (len name) u0) err-invalid-input)

        ;; Update design
        (map-set designs design-id (merge design {
            name: name,
            description: description,
            license-type: license-type
        }))

        (ok true)
    )
)

;; Deactivate a design (only by creator)
(define-public (deactivate-design (design-id uint))
    (let
        (
            (design (unwrap! (map-get? designs design-id) err-not-found))
            (creator (get creator design))
        )
        ;; Only creator can deactivate
        (asserts! (is-eq tx-sender creator) err-unauthorized)

        ;; Update design status
        (map-set designs design-id (merge design { is-active: false }))

        (ok true)
    )
)

;; Reactivate a design (only by creator)
(define-public (reactivate-design (design-id uint))
    (let
        (
            (design (unwrap! (map-get? designs design-id) err-not-found))
            (creator (get creator design))
        )
        ;; Only creator can reactivate
        (asserts! (is-eq tx-sender creator) err-unauthorized)

        ;; Update design status
        (map-set designs design-id (merge design { is-active: true }))

        (ok true)
    )
)

;; read only functions
;;

;; Get design details by ID
(define-read-only (get-design (design-id uint))
    (ok (map-get? designs design-id))
)

;; Get design by IPFS hash
(define-read-only (get-design-by-ipfs (ipfs-hash (string-ascii 100)))
    (match (map-get? ipfs-registry ipfs-hash)
        design-id (ok (map-get? designs design-id))
        (ok none)
    )
)

;; Get total number of designs
(define-read-only (get-design-count)
    (ok (var-get design-counter))
)

;; Get designs created by a specific creator
(define-read-only (get-creator-designs (creator principal))
    (ok (map-get? creator-designs creator))
)

;; Get designs owned by a specific owner
(define-read-only (get-owner-designs (owner principal))
    (ok (map-get? owner-designs owner))
)

;; Check if a design exists
(define-read-only (design-exists (design-id uint))
    (ok (is-some (map-get? designs design-id)))
)

;; Check if IPFS hash is already registered
(define-read-only (is-ipfs-registered (ipfs-hash (string-ascii 100)))
    (ok (is-some (map-get? ipfs-registry ipfs-hash)))
)

;; Get design creator
(define-read-only (get-design-creator (design-id uint))
    (match (map-get? designs design-id)
        design (ok (some (get creator design)))
        (ok none)
    )
)

;; Get design owner
(define-read-only (get-design-owner (design-id uint))
    (match (map-get? designs design-id)
        design (ok (some (get owner design)))
        (ok none)
    )
)

;; Check if design is active
(define-read-only (is-design-active (design-id uint))
    (match (map-get? designs design-id)
        design (ok (get is-active design))
        err-not-found
    )
)

;; private functions
;;

;; Helper function to get creator's design list
(define-private (get-creator-design-list (creator principal))
    (default-to (list) (map-get? creator-designs creator))
)

;; Helper function to get owner's design list
(define-private (get-owner-design-list (owner principal))
    (default-to (list) (map-get? owner-designs owner))
)
