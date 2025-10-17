;; title: plastic-credits-registry
;; version:
;; summary:
;; description:
;; PlastFi - Plastic Credits Registry
;; Manages plastic collection credits issuance, trading, and redemption

;; Constants for error handling
(define-constant ERR-COLLECTOR-NOT-REGISTERED (err u500))
(define-constant ERR-INSUFFICIENT-CREDITS (err u501))
(define-constant ERR-INVALID-PLASTIC-TYPE (err u502))
(define-constant ERR-UNAUTHORIZED-STATION (err u503))
(define-constant ERR-COLLECTION-NOT-FOUND (err u504))
(define-constant ERR-INVALID-WEIGHT (err u505))
(define-constant ERR-STATION-NOT-AUTHORIZED (err u506))
(define-constant ERR-CREDIT-ALREADY-REDEEMED (err u507))
(define-constant ERR-INVALID-TRADE-PARAMS (err u508))
(define-constant ERR-MARKET-ORDER-NOT-FOUND (err u509))
(define-constant ERR-TRANSFER-LIMIT-EXCEEDED (err u510))
(define-constant ERR-INVALID-QUALITY-GRADE (err u511))
(define-constant ERR-COLLECTOR-ALREADY-REGISTERED (err u512))

;; Plastic type constants with credit multipliers (per gram)
(define-constant PLASTIC-PET u2)      ;; PET Bottles: 2 credits/gram
(define-constant PLASTIC-HDPE u150)   ;; HDPE Containers: 1.5 credits/gram (150/100)
(define-constant PLASTIC-PVC u3)      ;; PVC Materials: 3 credits/gram
(define-constant PLASTIC-LDPE u1)     ;; LDPE Films: 1 credit/gram
(define-constant PLASTIC-PP u150)     ;; PP Containers: 1.5 credits/gram (150/100)
(define-constant PLASTIC-PS u250)     ;; PS Foam: 2.5 credits/gram (250/100)
(define-constant PLASTIC-MIX u1)      ;; Mixed Plastics: 1 credit/gram

;; Credit status constants
(define-constant STATUS-ACTIVE "active")
(define-constant STATUS-REDEEMED "redeemed")
(define-constant STATUS-BURNED "burned")
(define-constant STATUS-TRADED "traded")

;; System constants
(define-constant MAX-WEIGHT-GRAMS u100000)  ;; Max 100kg per collection
(define-constant MIN-QUALITY-GRADE u1)      ;; Minimum 1% quality
(define-constant MAX-QUALITY-GRADE u100)    ;; Maximum 100% quality
(define-constant TRADE-FEE-PERCENT u2)      ;; 2% trading fee

;; Contract management
(define-data-var contract-admin principal tx-sender)
(define-data-var credit-counter uint u0)
(define-data-var total-collectors uint u0)
(define-data-var total-credits-issued uint u0)
(define-data-var system-paused bool false)

;; Data structures

;; Collector profiles
(define-map collectors
  { collector: principal }
  {
    name: (string-ascii 100),
    email: (string-ascii 100),
    collector-type: (string-ascii 50),
    total-credits: uint,
    total-collected-grams: uint,
    collections-count: uint,
    registered-at: uint,
    reputation-level: uint,
    environmental-impact: uint,
    active-status: bool
  }
)

;; Plastic credits registry
(define-map plastic-credits
  { credit-id: uint }
  {
    collector: principal,
    plastic-type: (string-ascii 20),
    weight-grams: uint,
    collection-station: principal,
    issued-at: uint,
    status: (string-ascii 10),
    carbon-offset: uint,
    quality-grade: uint,
    credits-value: uint
  }
)

;; Collection events for tracking
(define-map collection-events
  { event-id: uint }
  {
    collector: principal,
    station: principal,
    plastic-type: (string-ascii 20),
    weight-grams: uint,
    quality-grade: uint,
    timestamp: uint,
    verified: bool,
    credits-issued: uint
  }
)

;; Trading marketplace orders
(define-map trade-orders
  { order-id: uint }
  {
    seller: principal,
    buyer: (optional principal),
    credits-amount: uint,
    price-per-credit: uint,
    created-at: uint,
    status: (string-ascii 10),
    filled-at: (optional uint)
  }
)

;; Credit transfers for audit trail
(define-map credit-transfers
  { transfer-id: uint }
  {
    from: principal,
    to: principal,
    credits-amount: uint,
    transfer-type: (string-ascii 50),
    timestamp: uint,
    notes: (string-ascii 200)
  }
)

;; Plastic type validation mapping
(define-map plastic-types
  { plastic-code: (string-ascii 20) }
  {
    name: (string-ascii 50),
    credits-per-gram: uint,
    environmental-impact: (string-ascii 20),
    active: bool
  }
)

;; Helper Functions

;; Check if caller is contract admin
(define-private (is-contract-admin)
  (is-eq tx-sender (var-get contract-admin))
)

;; Check if system is not paused
(define-private (is-system-active)
  (not (var-get system-paused))
)

;; Validate plastic type and get credit multiplier
(define-private (get-plastic-credits-per-gram (plastic-type (string-ascii 20)))
  (if (is-eq plastic-type "PET")
    PLASTIC-PET
    (if (is-eq plastic-type "HDPE")
      PLASTIC-HDPE
      (if (is-eq plastic-type "PVC")
        PLASTIC-PVC
        (if (is-eq plastic-type "LDPE")
          PLASTIC-LDPE
          (if (is-eq plastic-type "PP")
            PLASTIC-PP
            (if (is-eq plastic-type "PS")
              PLASTIC-PS
              (if (is-eq plastic-type "MIX")
                PLASTIC-MIX
                u0  ;; Invalid type
              )
            )
          )
        )
      )
    )
  )
)

;; Calculate credits based on weight, type, and quality
(define-private (calculate-credits
    (weight-grams uint)
    (plastic-type (string-ascii 20))
    (quality-grade uint)
  )
  (let
    (
      (base-rate (get-plastic-credits-per-gram plastic-type))
      (quality-multiplier (/ quality-grade u100))
    )
    (if (is-eq base-rate u0)
      u0
      (/ (* (* weight-grams base-rate) quality-multiplier) u100)
    )
  )
)

;; Get next credit ID
(define-private (get-next-credit-id)
  (begin
    (var-set credit-counter (+ (var-get credit-counter) u1))
    (var-get credit-counter)
  )
)

;; Calculate environmental impact score
(define-private (calculate-environmental-impact
    (weight-grams uint)
    (plastic-type (string-ascii 20))
    (quality-grade uint)
  )
  (let
    (
      (base-impact (* weight-grams u10))  ;; Base 10 points per gram
      (type-multiplier (if (is-eq plastic-type "PVC")
                        u3
                        (if (is-eq plastic-type "PS")
                          u25  ;; 2.5x multiplier (250/100)
                          (if (is-eq plastic-type "PET")
                            u2
                            u1
                          )
                        )
                      ))
    )
    (/ (* (* base-impact type-multiplier) quality-grade) u10000)
  )
)

;; Public Functions

;; Register as a plastic collector
(define-public (register-collector
    (name (string-ascii 100))
    (email (string-ascii 100))
    (collector-type (string-ascii 50))
  )
  (let
    (
      (collector tx-sender)
    )
    ;; Check if system is active
    (asserts! (is-system-active) ERR-UNAUTHORIZED-STATION)
    
    ;; Check if collector is not already registered
    (asserts! (is-none (map-get? collectors { collector: collector }))
              ERR-COLLECTOR-ALREADY-REGISTERED)
    
    ;; Validate inputs
    (asserts! (> (len name) u0) ERR-INVALID-PLASTIC-TYPE)
    (asserts! (> (len email) u0) ERR-INVALID-PLASTIC-TYPE)
    
    ;; Register collector
    (map-set collectors
      { collector: collector }
      {
        name: name,
        email: email,
        collector-type: collector-type,
        total-credits: u0,
        total-collected-grams: u0,
        collections-count: u0,
        registered-at: burn-block-height,
        reputation-level: u1,  ;; Green Starter level
        environmental-impact: u0,
        active-status: true
      }
    )
    
    ;; Update total collectors
    (var-set total-collectors (+ (var-get total-collectors) u1))
    
    (ok collector)
  )
)

;; Issue credits for verified plastic collection
(define-public (issue-credits
    (collector principal)
    (plastic-type (string-ascii 20))
    (weight-grams uint)
    (collection-station principal)
    (quality-grade uint)
  )
  (let
    (
      (issuer tx-sender)
      (credit-id (get-next-credit-id))
      (credits-value (calculate-credits weight-grams plastic-type quality-grade))
      (environmental-impact (calculate-environmental-impact weight-grams plastic-type quality-grade))
    )
    ;; Check if system is active
    (asserts! (is-system-active) ERR-UNAUTHORIZED-STATION)
    
    ;; Validate inputs
    (asserts! (> weight-grams u0) ERR-INVALID-WEIGHT)
    (asserts! (<= weight-grams MAX-WEIGHT-GRAMS) ERR-INVALID-WEIGHT)
    (asserts! (and (>= quality-grade MIN-QUALITY-GRADE) (<= quality-grade MAX-QUALITY-GRADE))
              ERR-INVALID-QUALITY-GRADE)
    
    ;; Validate plastic type
    (asserts! (> (get-plastic-credits-per-gram plastic-type) u0)
              ERR-INVALID-PLASTIC-TYPE)
    
    ;; Check if collector is registered
    (asserts! (is-some (map-get? collectors { collector: collector }))
              ERR-COLLECTOR-NOT-REGISTERED)
    
    ;; Note: In a full implementation, we would check if collection-station is authorized
    ;; For now, we assume the caller (issuer) has the authority
    
    ;; Create credit record
    (map-set plastic-credits
      { credit-id: credit-id }
      {
        collector: collector,
        plastic-type: plastic-type,
        weight-grams: weight-grams,
        collection-station: collection-station,
        issued-at: burn-block-height,
        status: STATUS-ACTIVE,
        carbon-offset: (/ environmental-impact u10),  ;; Convert to carbon offset units
        quality-grade: quality-grade,
        credits-value: credits-value
      }
    )
    
    ;; Update collector's totals
    (match (map-get? collectors { collector: collector })
      collector-info
        (let
          (
            (new-total-credits (+ (get total-credits collector-info) credits-value))
            (new-total-grams (+ (get total-collected-grams collector-info) weight-grams))
            (new-collections (+ (get collections-count collector-info) u1))
            (new-impact (+ (get environmental-impact collector-info) environmental-impact))
            (new-reputation (if (>= new-total-credits u5000)
                             u4  ;; Sustainability Champion
                             (if (>= new-total-credits u1000)
                               u3  ;; Planet Saver
                               (if (>= new-total-credits u100)
                                 u2  ;; Eco Warrior
                                 u1  ;; Green Starter
                               )
                             )
                           ))
          )
          (map-set collectors
            { collector: collector }
            (merge collector-info {
              total-credits: new-total-credits,
              total-collected-grams: new-total-grams,
              collections-count: new-collections,
              environmental-impact: new-impact,
              reputation-level: new-reputation
            })
          )
        )
      false
    )
    
    ;; Update system totals
    (var-set total-credits-issued (+ (var-get total-credits-issued) credits-value))
    
    ;; Create collection event record
    (map-set collection-events
      { event-id: credit-id }  ;; Using same ID for simplicity
      {
        collector: collector,
        station: collection-station,
        plastic-type: plastic-type,
        weight-grams: weight-grams,
        quality-grade: quality-grade,
        timestamp: burn-block-height,
        verified: true,
        credits-issued: credits-value
      }
    )
    
    (ok credit-id)
  )
)

;; Transfer credits between collectors
(define-public (transfer-credits
    (recipient principal)
    (credits-amount uint)
    (notes (string-ascii 200))
  )
  (let
    (
      (sender tx-sender)
    )
    ;; Check if system is active
    (asserts! (is-system-active) ERR-UNAUTHORIZED-STATION)
    
    ;; Check if both parties are registered
    (asserts! (is-some (map-get? collectors { collector: sender }))
              ERR-COLLECTOR-NOT-REGISTERED)
    (asserts! (is-some (map-get? collectors { collector: recipient }))
              ERR-COLLECTOR-NOT-REGISTERED)
    
    ;; Check sender has sufficient credits
    (match (map-get? collectors { collector: sender })
      sender-info
        (begin
          (asserts! (>= (get total-credits sender-info) credits-amount)
                   ERR-INSUFFICIENT-CREDITS)
          
          ;; Update sender balance
          (map-set collectors
            { collector: sender }
            (merge sender-info {
              total-credits: (- (get total-credits sender-info) credits-amount)
            })
          )
          
          ;; Update recipient balance
          (match (map-get? collectors { collector: recipient })
            recipient-info
              (map-set collectors
                { collector: recipient }
                (merge recipient-info {
                  total-credits: (+ (get total-credits recipient-info) credits-amount)
                })
              )
            false
          )
          
          ;; Record transfer (using credit-counter as transfer-id)
          (let
            (
              (transfer-id (get-next-credit-id))
            )
            (map-set credit-transfers
              { transfer-id: transfer-id }
              {
                from: sender,
                to: recipient,
                credits-amount: credits-amount,
                transfer-type: "direct-transfer",
                timestamp: burn-block-height,
                notes: notes
              }
            )
            (ok transfer-id)
          )
        )
      ERR-COLLECTOR-NOT-REGISTERED
    )
  )
)

;; Redeem credits for rewards or environmental offsets
(define-public (redeem-credits
    (credits-amount uint)
    (redemption-type (string-ascii 50))
    (details (string-ascii 200))
  )
  (let
    (
      (redeemer tx-sender)
    )
    ;; Check if system is active
    (asserts! (is-system-active) ERR-UNAUTHORIZED-STATION)
    
    ;; Check if redeemer is registered and has sufficient credits
    (match (map-get? collectors { collector: redeemer })
      redeemer-info
        (begin
          (asserts! (>= (get total-credits redeemer-info) credits-amount)
                   ERR-INSUFFICIENT-CREDITS)
          
          ;; Update redeemer balance
          (map-set collectors
            { collector: redeemer }
            (merge redeemer-info {
              total-credits: (- (get total-credits redeemer-info) credits-amount)
            })
          )
          
          ;; Record redemption (using credit-counter as redemption-id)
          (let
            (
              (redemption-id (get-next-credit-id))
            )
            (map-set credit-transfers
              { transfer-id: redemption-id }
              {
                from: redeemer,
                to: (var-get contract-admin),  ;; Credits go to system
                credits-amount: credits-amount,
                transfer-type: redemption-type,
                timestamp: burn-block-height,
                notes: details
              }
            )
            (ok redemption-id)
          )
        )
      ERR-COLLECTOR-NOT-REGISTERED
    )
  )
)

;; Burn credits permanently (for carbon offsets)
(define-public (burn-credits
    (credits-amount uint)
    (offset-details (string-ascii 200))
  )
  (let
    (
      (burner tx-sender)
    )
    ;; Check if system is active
    (asserts! (is-system-active) ERR-UNAUTHORIZED-STATION)
    
    ;; Check if burner is registered and has sufficient credits
    (match (map-get? collectors { collector: burner })
      burner-info
        (begin
          (asserts! (>= (get total-credits burner-info) credits-amount)
                   ERR-INSUFFICIENT-CREDITS)
          
          ;; Update burner balance
          (map-set collectors
            { collector: burner }
            (merge burner-info {
              total-credits: (- (get total-credits burner-info) credits-amount)
            })
          )
          
          ;; Record burn (using credit-counter as burn-id)
          (let
            (
              (burn-id (get-next-credit-id))
            )
            (map-set credit-transfers
              { transfer-id: burn-id }
              {
                from: burner,
                to: burner,  ;; Self-reference for burn
                credits-amount: credits-amount,
                transfer-type: "burn-offset",
                timestamp: burn-block-height,
                notes: offset-details
              }
            )
            (ok burn-id)
          )
        )
      ERR-COLLECTOR-NOT-REGISTERED
    )
  )
)

;; Read-only Functions

;; Get collector profile and balance
(define-read-only (get-collector-profile (collector principal))
  (map-get? collectors { collector: collector })
)

;; Get credit details
(define-read-only (get-credit-details (credit-id uint))
  (map-get? plastic-credits { credit-id: credit-id })
)

;; Get user's credit balance
(define-read-only (get-user-balance (user principal))
  (match (map-get? collectors { collector: user })
    collector-info (get total-credits collector-info)
    u0
  )
)

;; Get collection event details
(define-read-only (get-collection-event (event-id uint))
  (map-get? collection-events { event-id: event-id })
)

;; Get transfer details
(define-read-only (get-transfer-details (transfer-id uint))
  (map-get? credit-transfers { transfer-id: transfer-id })
)

;; Calculate environmental impact for a collector
(define-read-only (get-environmental-impact (collector principal))
  (match (map-get? collectors { collector: collector })
    collector-info (get environmental-impact collector-info)
    u0
  )
)

;; Get system statistics
(define-read-only (get-system-statistics)
  {
    total-collectors: (var-get total-collectors),
    total-credits-issued: (var-get total-credits-issued),
    total-credits-counter: (var-get credit-counter),
    system-paused: (var-get system-paused)
  }
)

;; Get plastic type credit rate
(define-read-only (get-plastic-type-rate (plastic-type (string-ascii 20)))
  (get-plastic-credits-per-gram plastic-type)
)

;; Calculate potential credits for a collection
(define-read-only (calculate-potential-credits
    (weight-grams uint)
    (plastic-type (string-ascii 20))
    (quality-grade uint)
  )
  (calculate-credits weight-grams plastic-type quality-grade)
)

;; Administrative Functions

;; Pause system (admin only)
(define-public (pause-system)
  (begin
    (asserts! (is-contract-admin) ERR-UNAUTHORIZED-STATION)
    (var-set system-paused true)
    (ok true)
  )
)

;; Unpause system (admin only)
(define-public (unpause-system)
  (begin
    (asserts! (is-contract-admin) ERR-UNAUTHORIZED-STATION)
    (var-set system-paused false)
    (ok true)
  )
)

;; Transfer admin privileges (admin only)
(define-public (transfer-admin (new-admin principal))
  (begin
    (asserts! (is-contract-admin) ERR-UNAUTHORIZED-STATION)
    (var-set contract-admin new-admin)
    (ok new-admin)
  )
)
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

