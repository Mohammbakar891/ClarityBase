;; ClarityBase - Decentralized Database on Stacks
;; A smart contract for storing and managing structured data on the blockchain

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-schema (err u104))

;; Data Variables
(define-data-var schema-counter uint u0)

;; Data Maps
(define-map schemas
  { schema-id: uint }
  {
    name: (string-ascii 50),
    owner: principal,
    created-at: uint,
    is-active: bool
  }
)

(define-map schema-fields
  { schema-id: uint, field-name: (string-ascii 50) }
  {
    field-type: (string-ascii 20),
    required: bool,
    index: uint
  }
)

(define-map records
  { schema-id: uint, record-id: (string-ascii 100) }
  {
    owner: principal,
    data: (string-utf8 1000),
    created-at: uint,
    updated-at: uint
  }
)

(define-map user-permissions
  { schema-id: uint, user: principal }
  { can-read: bool, can-write: bool, can-admin: bool }
)

;; Read-only functions
(define-read-only (get-schema (schema-id uint))
  (map-get? schemas { schema-id: schema-id })
)

(define-read-only (get-schema-field (schema-id uint) (field-name (string-ascii 50)))
  (map-get? schema-fields { schema-id: schema-id, field-name: field-name })
)

(define-read-only (get-record (schema-id uint) (record-id (string-ascii 100)))
  (map-get? records { schema-id: schema-id, record-id: record-id })
)

(define-read-only (get-user-permissions (schema-id uint) (user principal))
  (map-get? user-permissions { schema-id: schema-id, user: user })
)

(define-read-only (get-schema-counter)
  (ok (var-get schema-counter))
)

(define-read-only (has-write-permission (schema-id uint) (user principal))
  (let ((schema (unwrap! (get-schema schema-id) false))
        (perms (get-user-permissions schema-id user)))
    (or 
      (is-eq (get owner schema) user)
      (match perms
        perm-data (get can-write perm-data)
        false
      )
    )
  )
)

;; Public functions
(define-public (create-schema (name (string-ascii 50)))
  (let ((new-schema-id (+ (var-get schema-counter) u1)))
    (asserts! (is-none (map-get? schemas { schema-id: new-schema-id })) err-already-exists)
    (map-set schemas
      { schema-id: new-schema-id }
      {
        name: name,
        owner: tx-sender,
        created-at: block-height,
        is-active: true
      }
    )
    (var-set schema-counter new-schema-id)
    (ok new-schema-id)
  )
)

(define-public (add-schema-field 
  (schema-id uint) 
  (field-name (string-ascii 50)) 
  (field-type (string-ascii 20))
  (required bool)
  (index uint))
  (let ((schema (unwrap! (get-schema schema-id) err-not-found)))
    (asserts! (is-eq (get owner schema) tx-sender) err-unauthorized)
    (asserts! (get is-active schema) err-invalid-schema)
    (ok (map-set schema-fields
      { schema-id: schema-id, field-name: field-name }
      {
        field-type: field-type,
        required: required,
        index: index
      }
    ))
  )
)

(define-public (create-record 
  (schema-id uint) 
  (record-id (string-ascii 100))
  (data (string-utf8 1000)))
  (let ((schema (unwrap! (get-schema schema-id) err-not-found)))
    (asserts! (get is-active schema) err-invalid-schema)
    (asserts! (has-write-permission schema-id tx-sender) err-unauthorized)
    (asserts! (is-none (get-record schema-id record-id)) err-already-exists)
    (ok (map-set records
      { schema-id: schema-id, record-id: record-id }
      {
        owner: tx-sender,
        data: data,
        created-at: block-height,
        updated-at: block-height
      }
    ))
  )
)

(define-public (update-record 
  (schema-id uint) 
  (record-id (string-ascii 100))
  (data (string-utf8 1000)))
  (let ((record (unwrap! (get-record schema-id record-id) err-not-found))
        (schema (unwrap! (get-schema schema-id) err-not-found)))
    (asserts! (get is-active schema) err-invalid-schema)
    (asserts! (or 
      (is-eq (get owner record) tx-sender)
      (has-write-permission schema-id tx-sender)
    ) err-unauthorized)
    (ok (map-set records
      { schema-id: schema-id, record-id: record-id }
      (merge record {
        data: data,
        updated-at: block-height
      })
    ))
  )
)

(define-public (grant-permissions
  (schema-id uint)
  (user principal)
  (can-read bool)
  (can-write bool)
  (can-admin bool))
  (let ((schema (unwrap! (get-schema schema-id) err-not-found)))
    (asserts! (is-eq (get owner schema) tx-sender) err-unauthorized)
    (ok (map-set user-permissions
      { schema-id: schema-id, user: user }
      {
        can-read: can-read,
        can-write: can-write,
        can-admin: can-admin
      }
    ))
  )
)

(define-public (toggle-schema-status (schema-id uint))
  (let ((schema (unwrap! (get-schema schema-id) err-not-found)))
    (asserts! (is-eq (get owner schema) tx-sender) err-unauthorized)
    (ok (map-set schemas
      { schema-id: schema-id }
      (merge schema { is-active: (not (get is-active schema)) })
    ))
  )
)