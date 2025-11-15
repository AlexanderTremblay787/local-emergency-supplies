;; Emergency Supply Coordinator
;; Manages community emergency supply inventory, distribution protocols, and disaster preparedness

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-params (err u104))
(define-constant err-insufficient-supply (err u105))
(define-constant err-expired (err u106))
(define-constant err-distribution-closed (err u107))
(define-constant err-already-claimed (err u108))

;; Data Variables
(define-data-var next-supply-id uint u1)
(define-data-var next-storage-id uint u1)
(define-data-var next-distribution-id uint u1)
(define-data-var next-training-id uint u1)
(define-data-var next-alert-id uint u1)

;; Data Maps

;; Supply inventory
(define-map emergency-supplies
    uint
    {
        supply-id: uint,
        name: (string-ascii 100),
        category: (string-ascii 50),
        quantity: uint,
        unit: (string-ascii 20),
        expiration: (optional uint),
        storage-location: uint,
        donor: principal,
        active: bool,
        added-at: uint
    }
)

;; Storage locations
(define-map storage-locations
    uint
    {
        storage-id: uint,
        name: (string-ascii 100),
        address: (string-ascii 200),
        capacity: uint,
        current-usage: uint,
        manager: principal,
        access-code: (string-ascii 50),
        active: bool
    }
)

;; Distribution events
(define-map distribution-events
    uint
    {
        distribution-id: uint,
        event-name: (string-ascii 100),
        description: (string-ascii 500),
        coordinator: principal,
        location: (string-ascii 200),
        start-date: uint,
        end-date: uint,
        status: (string-ascii 20),
        total-recipients: uint,
        supplies-distributed: uint
    }
)

;; Distribution allocations
(define-map distribution-allocations
    {distribution-id: uint, supply-id: uint}
    {
        quantity-allocated: uint,
        quantity-distributed: uint,
        priority-level: uint
    }
)

;; Recipient records
(define-map distribution-recipients
    {distribution-id: uint, recipient: principal}
    {
        received-at: uint,
        supplies-received: (list 10 uint),
        verified: bool,
        notes: (string-ascii 300)
    }
)

;; Training programs
(define-map training-programs
    uint
    {
        training-id: uint,
        title: (string-ascii 100),
        description: (string-ascii 500),
        instructor: principal,
        date: uint,
        duration: uint,
        capacity: uint,
        enrolled: uint,
        certification-issued: bool,
        active: bool
    }
)

;; Training enrollments
(define-map training-enrollments
    {training-id: uint, participant: principal}
    {
        enrolled-at: uint,
        completed: bool,
        certified: bool,
        score: (optional uint)
    }
)

;; Emergency alerts
(define-map emergency-alerts
    uint
    {
        alert-id: uint,
        severity: (string-ascii 20),
        title: (string-ascii 100),
        message: (string-ascii 500),
        issuer: principal,
        issued-at: uint,
        expires-at: uint,
        active: bool
    }
)

;; Resource requests
(define-map resource-requests
    {requester: principal, request-id: uint}
    {
        supply-needed: (string-ascii 100),
        quantity: uint,
        urgency: (string-ascii 20),
        reason: (string-ascii 300),
        requested-at: uint,
        status: (string-ascii 20),
        fulfilled-by: (optional principal)
    }
)

;; Supply donations tracking
(define-map donor-contributions
    principal
    {
        total-donations: uint,
        supplies-donated: uint,
        last-donation: uint,
        verified-donor: bool
    }
)

;; Read-only functions

(define-read-only (get-supply (supply-id uint))
    (map-get? emergency-supplies supply-id)
)

(define-read-only (get-storage (storage-id uint))
    (map-get? storage-locations storage-id)
)

(define-read-only (get-distribution (distribution-id uint))
    (map-get? distribution-events distribution-id)
)

(define-read-only (get-allocation (distribution-id uint) (supply-id uint))
    (map-get? distribution-allocations {distribution-id: distribution-id, supply-id: supply-id})
)

(define-read-only (get-recipient-record (distribution-id uint) (recipient principal))
    (map-get? distribution-recipients {distribution-id: distribution-id, recipient: recipient})
)

(define-read-only (get-training (training-id uint))
    (map-get? training-programs training-id)
)

(define-read-only (get-enrollment (training-id uint) (participant principal))
    (map-get? training-enrollments {training-id: training-id, participant: participant})
)

(define-read-only (get-alert (alert-id uint))
    (map-get? emergency-alerts alert-id)
)

(define-read-only (get-donor-stats (donor principal))
    (map-get? donor-contributions donor)
)

;; Public functions

;; Register emergency supply
(define-public (register-supply (name (string-ascii 100)) (category (string-ascii 50)) (quantity uint) (unit (string-ascii 20)) (expiration (optional uint)) (storage-location uint))
    (let
        (
            (supply-id (var-get next-supply-id))
            (caller tx-sender)
            (storage-data (unwrap! (map-get? storage-locations storage-location) err-not-found))
        )
        (asserts! (> (len name) u0) err-invalid-params)
        (asserts! (> quantity u0) err-invalid-params)
        (asserts! (get active storage-data) err-invalid-params)
        
        (map-set emergency-supplies supply-id {
            supply-id: supply-id,
            name: name,
            category: category,
            quantity: quantity,
            unit: unit,
            expiration: expiration,
            storage-location: storage-location,
            donor: caller,
            active: true,
            added-at: stacks-block-height
        })
        
        ;; Update donor stats
        (match (map-get? donor-contributions caller)
            existing-stats
            (map-set donor-contributions caller
                (merge existing-stats {
                    total-donations: (+ (get total-donations existing-stats) u1),
                    supplies-donated: (+ (get supplies-donated existing-stats) quantity),
                    last-donation: stacks-block-height
                })
            )
            (map-set donor-contributions caller {
                total-donations: u1,
                supplies-donated: quantity,
                last-donation: stacks-block-height,
                verified-donor: false
            })
        )
        
        (var-set next-supply-id (+ supply-id u1))
        (ok supply-id)
    )
)

;; Register storage location
(define-public (register-storage (name (string-ascii 100)) (address (string-ascii 200)) (capacity uint) (access-code (string-ascii 50)))
    (let
        (
            (storage-id (var-get next-storage-id))
            (caller tx-sender)
        )
        (asserts! (> (len name) u0) err-invalid-params)
        (asserts! (> capacity u0) err-invalid-params)
        
        (map-set storage-locations storage-id {
            storage-id: storage-id,
            name: name,
            address: address,
            capacity: capacity,
            current-usage: u0,
            manager: caller,
            access-code: access-code,
            active: true
        })
        
        (var-set next-storage-id (+ storage-id u1))
        (ok storage-id)
    )
)

;; Create distribution event
(define-public (create-distribution (event-name (string-ascii 100)) (description (string-ascii 500)) (location (string-ascii 200)) (start-date uint) (end-date uint))
    (let
        (
            (distribution-id (var-get next-distribution-id))
            (caller tx-sender)
        )
        (asserts! (> (len event-name) u0) err-invalid-params)
        (asserts! (> end-date start-date) err-invalid-params)
        
        (map-set distribution-events distribution-id {
            distribution-id: distribution-id,
            event-name: event-name,
            description: description,
            coordinator: caller,
            location: location,
            start-date: start-date,
            end-date: end-date,
            status: "planned",
            total-recipients: u0,
            supplies-distributed: u0
        })
        
        (var-set next-distribution-id (+ distribution-id u1))
        (ok distribution-id)
    )
)

;; Allocate supply to distribution
(define-public (allocate-supply (distribution-id uint) (supply-id uint) (quantity-allocated uint) (priority-level uint))
    (let
        (
            (distribution-data (unwrap! (map-get? distribution-events distribution-id) err-not-found))
            (supply-data (unwrap! (map-get? emergency-supplies supply-id) err-not-found))
            (caller tx-sender)
        )
        (asserts! (is-eq caller (get coordinator distribution-data)) err-unauthorized)
        (asserts! (>= (get quantity supply-data) quantity-allocated) err-insufficient-supply)
        (asserts! (get active supply-data) err-invalid-params)
        
        (map-set distribution-allocations
            {distribution-id: distribution-id, supply-id: supply-id}
            {
                quantity-allocated: quantity-allocated,
                quantity-distributed: u0,
                priority-level: priority-level
            }
        )
        (ok true)
    )
)

;; Record distribution to recipient
(define-public (record-distribution (distribution-id uint) (recipient principal) (supplies-received (list 10 uint)) (notes (string-ascii 300)))
    (let
        (
            (distribution-data (unwrap! (map-get? distribution-events distribution-id) err-not-found))
            (caller tx-sender)
        )
        (asserts! (is-eq caller (get coordinator distribution-data)) err-unauthorized)
        (asserts! (is-eq (get status distribution-data) "active") err-distribution-closed)
        (asserts! (is-none (map-get? distribution-recipients {distribution-id: distribution-id, recipient: recipient})) err-already-claimed)
        
        (map-set distribution-recipients
            {distribution-id: distribution-id, recipient: recipient}
            {
                received-at: stacks-block-height,
                supplies-received: supplies-received,
                verified: true,
                notes: notes
            }
        )
        
        (map-set distribution-events distribution-id
            (merge distribution-data {
                total-recipients: (+ (get total-recipients distribution-data) u1)
            })
        )
        (ok true)
    )
)

;; Create training program
(define-public (create-training (title (string-ascii 100)) (description (string-ascii 500)) (date uint) (duration uint) (capacity uint))
    (let
        (
            (training-id (var-get next-training-id))
            (caller tx-sender)
        )
        (asserts! (> (len title) u0) err-invalid-params)
        (asserts! (> capacity u0) err-invalid-params)
        
        (map-set training-programs training-id {
            training-id: training-id,
            title: title,
            description: description,
            instructor: caller,
            date: date,
            duration: duration,
            capacity: capacity,
            enrolled: u0,
            certification-issued: false,
            active: true
        })
        
        (var-set next-training-id (+ training-id u1))
        (ok training-id)
    )
)

;; Enroll in training
(define-public (enroll-training (training-id uint))
    (let
        (
            (training-data (unwrap! (map-get? training-programs training-id) err-not-found))
            (caller tx-sender)
        )
        (asserts! (get active training-data) err-invalid-params)
        (asserts! (< (get enrolled training-data) (get capacity training-data)) err-invalid-params)
        (asserts! (is-none (map-get? training-enrollments {training-id: training-id, participant: caller})) err-already-exists)
        
        (map-set training-enrollments
            {training-id: training-id, participant: caller}
            {
                enrolled-at: stacks-block-height,
                completed: false,
                certified: false,
                score: none
            }
        )
        
        (map-set training-programs training-id
            (merge training-data {enrolled: (+ (get enrolled training-data) u1)})
        )
        (ok true)
    )
)

;; Issue certification
(define-public (issue-certification (training-id uint) (participant principal) (score uint))
    (let
        (
            (training-data (unwrap! (map-get? training-programs training-id) err-not-found))
            (enrollment (unwrap! (map-get? training-enrollments {training-id: training-id, participant: participant}) err-not-found))
            (caller tx-sender)
        )
        (asserts! (is-eq caller (get instructor training-data)) err-unauthorized)
        (asserts! (<= score u100) err-invalid-params)
        
        (map-set training-enrollments
            {training-id: training-id, participant: participant}
            (merge enrollment {
                completed: true,
                certified: (>= score u70),
                score: (some score)
            })
        )
        (ok true)
    )
)

;; Send emergency alert
(define-public (send-alert (severity (string-ascii 20)) (title (string-ascii 100)) (message (string-ascii 500)) (expires-at uint))
    (let
        (
            (alert-id (var-get next-alert-id))
            (caller tx-sender)
        )
        (asserts! (> (len title) u0) err-invalid-params)
        (asserts! (> expires-at stacks-block-height) err-invalid-params)
        
        (map-set emergency-alerts alert-id {
            alert-id: alert-id,
            severity: severity,
            title: title,
            message: message,
            issuer: caller,
            issued-at: stacks-block-height,
            expires-at: expires-at,
            active: true
        })
        
        (var-set next-alert-id (+ alert-id u1))
        (ok alert-id)
    )
)

;; Update supply quantity
(define-public (update-supply-quantity (supply-id uint) (new-quantity uint))
    (let
        (
            (supply-data (unwrap! (map-get? emergency-supplies supply-id) err-not-found))
            (storage-data (unwrap! (map-get? storage-locations (get storage-location supply-data)) err-not-found))
            (caller tx-sender)
        )
        (asserts! (or (is-eq caller (get donor supply-data)) (is-eq caller (get manager storage-data))) err-unauthorized)
        
        (map-set emergency-supplies supply-id
            (merge supply-data {quantity: new-quantity})
        )
        (ok true)
    )
)

;; Update distribution status
(define-public (update-distribution-status (distribution-id uint) (new-status (string-ascii 20)))
    (let
        (
            (distribution-data (unwrap! (map-get? distribution-events distribution-id) err-not-found))
            (caller tx-sender)
        )
        (asserts! (is-eq caller (get coordinator distribution-data)) err-unauthorized)
        
        (map-set distribution-events distribution-id
            (merge distribution-data {status: new-status})
        )
        (ok true)
    )
)

