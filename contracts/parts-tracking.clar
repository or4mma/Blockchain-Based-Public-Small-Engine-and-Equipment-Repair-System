;; Parts Availability Tracking Contract
;; Monitors inventory of replacement parts for small engines and equipment

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-INPUT (err u101))
(define-constant ERR-NOT-FOUND (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))
(define-constant ERR-LOW-STOCK (err u107))

;; Data Variables
(define-data-var next-part-id uint u1)
(define-data-var next-supplier-id uint u1)
(define-data-var low-stock-threshold uint u10)

;; Data Maps
(define-map parts
  uint
  {
    name: (string-ascii 50),
    description: (string-ascii 100),
    stock-quantity: uint,
    unit-price: uint,
    supplier-id: uint,
    reorder-level: uint
  }
)

(define-map suppliers
  uint
  {
    name: (string-ascii 50),
    contact: (string-ascii 100),
    active: bool,
    owner: principal
  }
)

(define-map part-names (string-ascii 50) uint)
(define-map supplier-parts uint (list 50 uint))

;; Read-only functions
(define-read-only (get-part (part-id uint))
  (map-get? parts part-id)
)

(define-read-only (get-part-by-name (name (string-ascii 50)))
  (match (map-get? part-names name)
    part-id (map-get? parts part-id)
    none
  )
)

(define-read-only (get-supplier (supplier-id uint))
  (map-get? suppliers supplier-id)
)

(define-read-only (get-supplier-parts (supplier-id uint))
  (default-to (list) (map-get? supplier-parts supplier-id))
)

(define-read-only (is-low-stock (part-id uint))
  (match (map-get? parts part-id)
    part (<= (get stock-quantity part) (get reorder-level part))
    false
  )
)

(define-read-only (get-low-stock-parts)
  (filter is-part-low-stock (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10))
)

(define-private (is-part-low-stock (part-id uint))
  (is-low-stock part-id)
)

;; Public functions
(define-public (register-supplier (name (string-ascii 50)) (contact (string-ascii 100)))
  (let (
    (supplier-id (var-get next-supplier-id))
  )
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len contact) u0) ERR-INVALID-INPUT)

    (map-set suppliers supplier-id {
      name: name,
      contact: contact,
      active: true,
      owner: tx-sender
    })

    (var-set next-supplier-id (+ supplier-id u1))

    (ok supplier-id)
  )
)

(define-public (add-part (name (string-ascii 50)) (description (string-ascii 100)) (initial-stock uint) (unit-price uint) (supplier-id uint) (reorder-level uint))
  (let (
    (part-id (var-get next-part-id))
  )
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (is-some (map-get? suppliers supplier-id)) ERR-NOT-FOUND)
    (asserts! (is-none (map-get? part-names name)) ERR-ALREADY-EXISTS)
    (asserts! (> unit-price u0) ERR-INVALID-INPUT)

    ;; Create part
    (map-set parts part-id {
      name: name,
      description: description,
      stock-quantity: initial-stock,
      unit-price: unit-price,
      supplier-id: supplier-id,
      reorder-level: reorder-level
    })

    ;; Map name to ID
    (map-set part-names name part-id)

    ;; Add to supplier's parts list
    (let ((current-parts (get-supplier-parts supplier-id)))
      (map-set supplier-parts supplier-id
        (unwrap! (as-max-len? (append current-parts part-id) u50) ERR-INVALID-INPUT))
    )

    (var-set next-part-id (+ part-id u1))

    (ok part-id)
  )
)

(define-public (update-stock (part-id uint) (quantity-change int))
  (let (
    (part (unwrap! (map-get? parts part-id) ERR-NOT-FOUND))
    (new-quantity (if (>= quantity-change 0)
                    (+ (get stock-quantity part) (to-uint quantity-change))
                    (if (>= (get stock-quantity part) (to-uint (- quantity-change)))
                      (- (get stock-quantity part) (to-uint (- quantity-change)))
                      u0)))
  )
    (map-set parts part-id (merge part { stock-quantity: new-quantity }))

    (ok new-quantity)
  )
)

(define-public (reserve-parts (part-id uint) (quantity uint))
  (let (
    (part (unwrap! (map-get? parts part-id) ERR-NOT-FOUND))
  )
    (asserts! (>= (get stock-quantity part) quantity) ERR-LOW-STOCK)

    (map-set parts part-id (merge part {
      stock-quantity: (- (get stock-quantity part) quantity)
    }))

    (ok true)
  )
)

(define-public (set-reorder-level (part-id uint) (new-level uint))
  (let (
    (part (unwrap! (map-get? parts part-id) ERR-NOT-FOUND))
    (supplier (unwrap! (map-get? suppliers (get supplier-id part)) ERR-NOT-FOUND))
  )
    (asserts! (is-eq (get owner supplier) tx-sender) ERR-NOT-AUTHORIZED)

    (map-set parts part-id (merge part { reorder-level: new-level }))

    (ok true)
  )
)

(define-public (update-part-price (part-id uint) (new-price uint))
  (let (
    (part (unwrap! (map-get? parts part-id) ERR-NOT-FOUND))
    (supplier (unwrap! (map-get? suppliers (get supplier-id part)) ERR-NOT-FOUND))
  )
    (asserts! (is-eq (get owner supplier) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (> new-price u0) ERR-INVALID-INPUT)

    (map-set parts part-id (merge part { unit-price: new-price }))

    (ok true)
  )
)
