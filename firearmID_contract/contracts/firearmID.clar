;; title: firearmID
;; version: 1.0.0
;; summary: Cryptographically secure on-chain registry for firearm ownership tokens
;; description: Provides transparent compliance and regulatory verification for firearm ownership

;; traits
;;

;; token definitions
;; Non-fungible token for unique firearm identification
(define-non-fungible-token firearm-token uint)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-exists (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-not-authorized (err u104))
(define-constant err-transfer-restricted (err u105))
(define-constant err-invalid-data (err u106))

;; data vars
;;
(define-data-var last-token-id uint u0)
(define-data-var registry-paused bool false)

;; data maps
;;
;; Store comprehensive firearm metadata
(define-map firearm-metadata
  uint
  {
    serial-number: (string-ascii 64),
    manufacturer: (string-ascii 64),
    model: (string-ascii 64),
    caliber: (string-ascii 32),
    registration-date: uint,
    registered-by: principal,
    verified: bool
  }
)

;; Track authorized verifiers (e.g., law enforcement, regulatory bodies)
(define-map authorized-verifiers principal bool)

;; Track transfer history for compliance
(define-map transfer-history
  {token-id: uint, transfer-index: uint}
  {
    from: principal,
    to: principal,
    timestamp: uint,
    verified-by: (optional principal)
  }
)

;; Track number of transfers per token
(define-map transfer-count uint uint)

;; public functions
;;

;; Initialize contract with owner as first authorized verifier
(define-public (initialize)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-verifiers contract-owner true))
  )
)

;; Register a new firearm in the system
(define-public (register-firearm
  (serial-number (string-ascii 64))
  (manufacturer (string-ascii 64))
  (model (string-ascii 64))
  (caliber (string-ascii 32))
  (owner principal))
  (let
    (
      (token-id (+ (var-get last-token-id) u1))
    )
    ;; Ensure registry is not paused
    (asserts! (not (var-get registry-paused)) err-not-authorized)
    ;; Only authorized verifiers or contract owner can register
    (asserts! (or (is-eq tx-sender contract-owner)
                  (default-to false (map-get? authorized-verifiers tx-sender)))
              err-not-authorized)
    ;; Validate inputs
    (asserts! (and (> (len serial-number) u0)
                   (> (len manufacturer) u0)
                   (> (len model) u0))
              err-invalid-data)

    ;; Mint the NFT to the owner
    (try! (nft-mint? firearm-token token-id owner))

    ;; Store metadata
    (map-set firearm-metadata token-id {
      serial-number: serial-number,
      manufacturer: manufacturer,
      model: model,
      caliber: caliber,
      registration-date: stacks-block-height,
      registered-by: tx-sender,
      verified: true
    })

    ;; Initialize transfer count
    (map-set transfer-count token-id u0)

    ;; Update last token ID
    (var-set last-token-id token-id)

    (ok token-id)
  )
)

;; Transfer firearm ownership with verification
(define-public (transfer-firearm (token-id uint) (recipient principal))
  (let
    (
      (current-owner (unwrap! (nft-get-owner? firearm-token token-id) err-token-not-found))
      (count (default-to u0 (map-get? transfer-count token-id)))
    )
    ;; Ensure registry is not paused
    (asserts! (not (var-get registry-paused)) err-not-authorized)
    ;; Only current owner can transfer
    (asserts! (is-eq tx-sender current-owner) err-not-token-owner)
    ;; Validate recipient
    (asserts! (not (is-eq current-owner recipient)) err-invalid-data)

    ;; Transfer the NFT
    (try! (nft-transfer? firearm-token token-id current-owner recipient))

    ;; Record transfer history
    (map-set transfer-history
      {token-id: token-id, transfer-index: count}
      {
        from: current-owner,
        to: recipient,
        timestamp: stacks-block-height,
        verified-by: none
      }
    )

    ;; Increment transfer count
    (map-set transfer-count token-id (+ count u1))

    (ok true)
  )
)

;; Verify a transfer (for regulatory compliance)
(define-public (verify-transfer (token-id uint) (transfer-index uint))
  (let
    (
      (transfer-record (unwrap! (map-get? transfer-history {token-id: token-id, transfer-index: transfer-index})
                                err-token-not-found))
    )
    ;; Only authorized verifiers can verify transfers
    (asserts! (or (is-eq tx-sender contract-owner)
                  (default-to false (map-get? authorized-verifiers tx-sender)))
              err-not-authorized)

    ;; Update transfer record with verifier
    (map-set transfer-history
      {token-id: token-id, transfer-index: transfer-index}
      (merge transfer-record {verified-by: (some tx-sender)})
    )

    (ok true)
  )
)

;; Add an authorized verifier (law enforcement, regulatory body)
(define-public (add-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-verifiers verifier true))
  )
)

;; Remove an authorized verifier
(define-public (remove-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-delete authorized-verifiers verifier))
  )
)

;; Pause/unpause the registry (emergency use)
(define-public (set-registry-paused (paused bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set registry-paused paused))
  )
)

;; Update firearm metadata (only by authorized verifiers)
(define-public (update-metadata
  (token-id uint)
  (serial-number (string-ascii 64))
  (manufacturer (string-ascii 64))
  (model (string-ascii 64))
  (caliber (string-ascii 32)))
  (let
    (
      (metadata (unwrap! (map-get? firearm-metadata token-id) err-token-not-found))
    )
    ;; Only authorized verifiers can update metadata
    (asserts! (or (is-eq tx-sender contract-owner)
                  (default-to false (map-get? authorized-verifiers tx-sender)))
              err-not-authorized)
    ;; Validate inputs
    (asserts! (and (> (len serial-number) u0)
                   (> (len manufacturer) u0)
                   (> (len model) u0))
              err-invalid-data)

    ;; Update metadata while preserving registration info
    (ok (map-set firearm-metadata token-id
      (merge metadata {
        serial-number: serial-number,
        manufacturer: manufacturer,
        model: model,
        caliber: caliber
      })
    ))
  )
)

;; read only functions
;;

;; Get firearm metadata
(define-read-only (get-firearm-metadata (token-id uint))
  (map-get? firearm-metadata token-id)
)

;; Get firearm owner
(define-read-only (get-firearm-owner (token-id uint))
  (ok (nft-get-owner? firearm-token token-id))
)

;; Get transfer history for a specific transfer
(define-read-only (get-transfer-record (token-id uint) (transfer-index uint))
  (map-get? transfer-history {token-id: token-id, transfer-index: transfer-index})
)

;; Get total number of transfers for a token
(define-read-only (get-transfer-count (token-id uint))
  (default-to u0 (map-get? transfer-count token-id))
)

;; Check if an address is an authorized verifier
(define-read-only (is-authorized-verifier (verifier principal))
  (default-to false (map-get? authorized-verifiers verifier))
)

;; Get the last token ID (total number of firearms registered)
(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

;; Check if registry is paused
(define-read-only (is-registry-paused)
  (ok (var-get registry-paused))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; private functions
;;
