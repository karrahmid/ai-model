
;; title: ai-model
;; version: 1.0.0
;; summary: AI Model IP Registry for architecture and training method patents
;; description: A smart contract for registering and managing intellectual property
;;              rights for AI model architectures and training methods on the Stacks blockchain

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))

;; data vars
;;
(define-data-var registry-counter uint u0)

;; data maps
;;
;; Main registry for AI model IP
(define-map ai-model-registry
  { model-id: uint }
  {
    owner: principal,
    model-name: (string-ascii 100),
    model-type: (string-ascii 50), ;; "architecture" or "training-method"
    description: (string-utf8 500),
    hash: (string-ascii 64), ;; SHA-256 hash of the model/method documentation
    registration-block: uint,
    is-active: bool
  }
)

;; Index by owner for quick lookup
(define-map owner-models
  { owner: principal, model-id: uint }
  { exists: bool }
)

;; Index by model hash to prevent duplicates
(define-map hash-registry
  { hash: (string-ascii 64) }
  { model-id: uint }
)

;; Transfer history
(define-map transfer-history
  { model-id: uint, transfer-id: uint }
  {
    from: principal,
    to: principal,
    transfer-block: uint
  }
)

;; Track transfer count per model
(define-map model-transfer-count
  { model-id: uint }
  { count: uint }
)

;; public functions
;;

;; Register a new AI model IP
(define-public (register-model
  (model-name (string-ascii 100))
  (model-type (string-ascii 50))
  (description (string-utf8 500))
  (hash (string-ascii 64)))
  (let
    (
      (new-model-id (+ (var-get registry-counter) u1))
    )
    ;; Validate inputs
    (asserts! (> (len model-name) u0) err-invalid-input)
    (asserts! (> (len hash) u0) err-invalid-input)
    (asserts! (or (is-eq model-type "architecture") (is-eq model-type "training-method")) err-invalid-input)

    ;; Check if hash already exists
    (asserts! (is-none (map-get? hash-registry { hash: hash })) err-already-exists)

    ;; Register the model
    (map-set ai-model-registry
      { model-id: new-model-id }
      {
        owner: tx-sender,
        model-name: model-name,
        model-type: model-type,
        description: description,
        hash: hash,
        registration-block: block-height,
        is-active: true
      }
    )

    ;; Add to owner index
    (map-set owner-models
      { owner: tx-sender, model-id: new-model-id }
      { exists: true }
    )

    ;; Add to hash index
    (map-set hash-registry
      { hash: hash }
      { model-id: new-model-id }
    )

    ;; Initialize transfer count
    (map-set model-transfer-count
      { model-id: new-model-id }
      { count: u0 }
    )

    ;; Increment counter
    (var-set registry-counter new-model-id)

    (ok new-model-id)
  )
)

;; Transfer ownership of a registered AI model IP
(define-public (transfer-model (model-id uint) (new-owner principal))
  (let
    (
      (model (unwrap! (map-get? ai-model-registry { model-id: model-id }) err-not-found))
      (current-owner (get owner model))
      (transfer-count-data (default-to { count: u0 } (map-get? model-transfer-count { model-id: model-id })))
      (new-transfer-id (+ (get count transfer-count-data) u1))
    )
    ;; Only current owner can transfer
    (asserts! (is-eq tx-sender current-owner) err-unauthorized)

    ;; Update model ownership
    (map-set ai-model-registry
      { model-id: model-id }
      (merge model { owner: new-owner })
    )

    ;; Remove from old owner index
    (map-delete owner-models { owner: current-owner, model-id: model-id })

    ;; Add to new owner index
    (map-set owner-models
      { owner: new-owner, model-id: model-id }
      { exists: true }
    )

    ;; Record transfer history
    (map-set transfer-history
      { model-id: model-id, transfer-id: new-transfer-id }
      {
        from: current-owner,
        to: new-owner,
        transfer-block: block-height
      }
    )

    ;; Update transfer count
    (map-set model-transfer-count
      { model-id: model-id }
      { count: new-transfer-id }
    )

    (ok true)
  )
)

;; Update model description (only by owner)
(define-public (update-description (model-id uint) (new-description (string-utf8 500)))
  (let
    (
      (model (unwrap! (map-get? ai-model-registry { model-id: model-id }) err-not-found))
    )
    ;; Only owner can update
    (asserts! (is-eq tx-sender (get owner model)) err-unauthorized)

    ;; Update description
    (map-set ai-model-registry
      { model-id: model-id }
      (merge model { description: new-description })
    )

    (ok true)
  )
)

;; Deactivate a model registration (only by owner)
(define-public (deactivate-model (model-id uint))
  (let
    (
      (model (unwrap! (map-get? ai-model-registry { model-id: model-id }) err-not-found))
    )
    ;; Only owner can deactivate
    (asserts! (is-eq tx-sender (get owner model)) err-unauthorized)

    ;; Deactivate
    (map-set ai-model-registry
      { model-id: model-id }
      (merge model { is-active: false })
    )

    (ok true)
  )
)

;; Reactivate a model registration (only by owner)
(define-public (reactivate-model (model-id uint))
  (let
    (
      (model (unwrap! (map-get? ai-model-registry { model-id: model-id }) err-not-found))
    )
    ;; Only owner can reactivate
    (asserts! (is-eq tx-sender (get owner model)) err-unauthorized)

    ;; Reactivate
    (map-set ai-model-registry
      { model-id: model-id }
      (merge model { is-active: true })
    )

    (ok true)
  )
)

;; read only functions
;;

;; Get model details by ID
(define-read-only (get-model (model-id uint))
  (ok (map-get? ai-model-registry { model-id: model-id }))
)

;; Get model ID by hash
(define-read-only (get-model-by-hash (hash (string-ascii 64)))
  (ok (map-get? hash-registry { hash: hash }))
)

;; Check if an address owns a specific model
(define-read-only (is-model-owner (owner principal) (model-id uint))
  (match (map-get? ai-model-registry { model-id: model-id })
    model (ok (is-eq owner (get owner model)))
    (ok false)
  )
)

;; Get total number of registered models
(define-read-only (get-total-models)
  (ok (var-get registry-counter))
)

;; Check if owner has a specific model
(define-read-only (owner-has-model (owner principal) (model-id uint))
  (ok (is-some (map-get? owner-models { owner: owner, model-id: model-id })))
)

;; Get transfer history for a model
(define-read-only (get-transfer (model-id uint) (transfer-id uint))
  (ok (map-get? transfer-history { model-id: model-id, transfer-id: transfer-id }))
)

;; Get total transfer count for a model
(define-read-only (get-transfer-count (model-id uint))
  (ok (map-get? model-transfer-count { model-id: model-id }))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)
