(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))

(define-map vehicles
  { vehicle-id: uint }
  {
    operator: principal,
    vin: (string-ascii 17),
    location-lat: int,
    location-lon: int,
    status: (string-ascii 20),
    last-update: uint
  }
)

(define-map driver-behavior
  { record-id: uint }
  {
    vehicle-id: uint,
    driver: principal,
    speed-score: uint,
    braking-score: uint,
    safety-score: uint,
    recorded-at: uint
  }
)

(define-map maintenance-alerts
  { alert-id: uint }
  {
    vehicle-id: uint,
    alert-type: (string-ascii 50),
    severity: uint,
    description: (string-ascii 200),
    created-at: uint,
    resolved: bool
  }
)

(define-data-var vehicle-nonce uint u0)
(define-data-var behavior-nonce uint u0)
(define-data-var alert-nonce uint u0)

(define-read-only (get-vehicle (vehicle-id uint))
  (map-get? vehicles { vehicle-id: vehicle-id })
)

(define-read-only (get-behavior-record (record-id uint))
  (map-get? driver-behavior { record-id: record-id })
)

(define-read-only (get-alert (alert-id uint))
  (map-get? maintenance-alerts { alert-id: alert-id })
)

(define-public (register-vehicle (operator principal) (vin (string-ascii 17)))
  (let
    (
      (vehicle-id (var-get vehicle-nonce))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set vehicles
      { vehicle-id: vehicle-id }
      {
        operator: operator,
        vin: vin,
        location-lat: 0,
        location-lon: 0,
        status: "active",
        last-update: stacks-block-height
      }
    )
    (var-set vehicle-nonce (+ vehicle-id u1))
    (ok vehicle-id)
  )
)

(define-public (update-location (vehicle-id uint) (lat int) (lon int))
  (let
    (
      (vehicle (unwrap! (get-vehicle vehicle-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle { location-lat: lat, location-lon: lon, last-update: stacks-block-height })
    )
    (ok true)
  )
)

(define-public (record-driver-behavior (vehicle-id uint) (driver principal) (speed uint) (braking uint) (safety uint))
  (let
    (
      (record-id (var-get behavior-nonce))
      (vehicle (unwrap! (get-vehicle vehicle-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set driver-behavior
      { record-id: record-id }
      {
        vehicle-id: vehicle-id,
        driver: driver,
        speed-score: speed,
        braking-score: braking,
        safety-score: safety,
        recorded-at: stacks-block-height
      }
    )
    (var-set behavior-nonce (+ record-id u1))
    (ok record-id)
  )
)

(define-public (create-maintenance-alert (vehicle-id uint) (alert-type (string-ascii 50)) (severity uint) (description (string-ascii 200)))
  (let
    (
      (alert-id (var-get alert-nonce))
      (vehicle (unwrap! (get-vehicle vehicle-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set maintenance-alerts
      { alert-id: alert-id }
      {
        vehicle-id: vehicle-id,
        alert-type: alert-type,
        severity: severity,
        description: description,
        created-at: stacks-block-height,
        resolved: false
      }
    )
    (var-set alert-nonce (+ alert-id u1))
    (ok alert-id)
  )
)

(define-public (resolve-alert (alert-id uint))
  (let
    (
      (alert (unwrap! (get-alert alert-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set maintenance-alerts
      { alert-id: alert-id }
      (merge alert { resolved: true })
    )
    (ok true)
  )
)


;; title: vehicle-tracker
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

