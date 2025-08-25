;; Equipment Rental Coordination Contract
;; Manages rental of construction and landscaping equipment

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-INPUT (err u101))
(define-constant ERR-NOT-FOUND (err u102))
(define-constant ERR-ALREADY-EXISTS (err u103))
(define-constant ERR-INSUFFICIENT-FUNDS (err u104))
(define-constant ERR-UNAVAILABLE (err u106))

;; Data Variables
(define-data-var next-equipment-id uint u1)
(define-data-var next-booking-id uint u1)

;; Data Maps
(define-map equipment
  uint
  {
    name: (string-ascii 50),
    category: (string-ascii 20),
    daily-rate: uint,
    available: bool,
    owner: principal
  }
)

(define-map bookings
  uint
  {
    equipment-id: uint,
    renter: principal,
    start-block: uint,
    duration-blocks: uint,
    total-cost: uint,
    active: bool
  }
)

(define-map equipment-bookings uint (list 20 uint))

;; Read-only functions
(define-read-only (get-equipment (equipment-id uint))
  (map-get? equipment equipment-id)
)

(define-read-only (get-booking (booking-id uint))
  (map-get? bookings booking-id)
)

(define-read-only (get-equipment-bookings (equipment-id uint))
  (default-to (list) (map-get? equipment-bookings equipment-id))
)

(define-read-only (is-equipment-available (equipment-id uint) (start-block uint) (duration uint))
  (match (map-get? equipment equipment-id)
    equip (and
      (get available equip)
      (is-time-slot-free equipment-id start-block duration)
    )
    false
  )
)

(define-read-only (is-time-slot-free (equipment-id uint) (start-block uint) (duration uint))
  (let (
    (end-block (+ start-block duration))
    (current-bookings (get-equipment-bookings equipment-id))
  )
    (get free (fold check-booking-conflict current-bookings { start: start-block, end: end-block, free: true }))
  )
)

(define-private (check-booking-conflict (booking-id uint) (time-slot { start: uint, end: uint, free: bool }))
  (if (get free time-slot)
    (match (map-get? bookings booking-id)
      booking (if (and
                    (get active booking)
                    (< (get start time-slot) (+ (get start-block booking) (get duration-blocks booking)))
                    (> (get end time-slot) (get start-block booking))
                  )
                (merge time-slot { free: false })
                time-slot
              )
      time-slot
    )
    time-slot
  )
)

;; Public functions
(define-public (register-equipment (name (string-ascii 50)) (category (string-ascii 20)) (daily-rate uint))
  (let (
    (equipment-id (var-get next-equipment-id))
  )
    (asserts! (> (len name) u0) ERR-INVALID-INPUT)
    (asserts! (> (len category) u0) ERR-INVALID-INPUT)
    (asserts! (> daily-rate u0) ERR-INVALID-INPUT)

    (map-set equipment equipment-id {
      name: name,
      category: category,
      daily-rate: daily-rate,
      available: true,
      owner: tx-sender
    })

    (var-set next-equipment-id (+ equipment-id u1))

    (ok equipment-id)
  )
)

(define-public (book-equipment (equipment-id uint) (duration-blocks uint) (payment uint))
  (let (
    (booking-id (var-get next-booking-id))
    (equip (unwrap! (map-get? equipment equipment-id) ERR-NOT-FOUND))
    (total-cost (* (get daily-rate equip) (/ duration-blocks u144))) ;; Assuming 144 blocks per day
  )
    (asserts! (>= payment total-cost) ERR-INSUFFICIENT-FUNDS)
    (asserts! (> duration-blocks u0) ERR-INVALID-INPUT)
    (asserts! (is-equipment-available equipment-id block-height duration-blocks) ERR-UNAVAILABLE)

    ;; Create booking
    (map-set bookings booking-id {
      equipment-id: equipment-id,
      renter: tx-sender,
      start-block: block-height,
      duration-blocks: duration-blocks,
      total-cost: total-cost,
      active: true
    })

    ;; Add to equipment bookings
    (let ((current-bookings (get-equipment-bookings equipment-id)))
      (map-set equipment-bookings equipment-id
        (unwrap! (as-max-len? (append current-bookings booking-id) u20) ERR-INVALID-INPUT))
    )

    (var-set next-booking-id (+ booking-id u1))

    (ok booking-id)
  )
)

(define-public (return-equipment (booking-id uint))
  (let (
    (booking (unwrap! (map-get? bookings booking-id) ERR-NOT-FOUND))
  )
    (asserts! (is-eq (get renter booking) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (get active booking) ERR-INVALID-INPUT)

    (map-set bookings booking-id (merge booking { active: false }))

    (ok true)
  )
)

(define-public (set-equipment-availability (equipment-id uint) (available bool))
  (let (
    (equip (unwrap! (map-get? equipment equipment-id) ERR-NOT-FOUND))
  )
    (asserts! (is-eq (get owner equip) tx-sender) ERR-NOT-AUTHORIZED)

    (map-set equipment equipment-id (merge equip { available: available }))

    (ok true)
  )
)
