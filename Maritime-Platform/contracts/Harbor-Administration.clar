;; Maritime Port Operations Management System Smart Contract
;; A blockchain-based platform for comprehensive maritime port management including
;; berth allocation, vessel registration, cargo manifest tracking, booking reservations,
;; and role-based access control with complete audit trails for regulatory compliance

;; Error codes for operation validation and failure handling
(define-constant ERR-UNAUTHORIZED-ACCESS (err u100))
(define-constant ERR-BERTH-NOT-FOUND (err u101))
(define-constant ERR-BERTH-OCCUPIED (err u102))
(define-constant ERR-BERTH-VACANT (err u103))
(define-constant ERR-INVALID-VESSEL (err u104))
(define-constant ERR-VESSEL-EXISTS (err u105))
(define-constant ERR-VESSEL-NOT-FOUND (err u106))
(define-constant ERR-CARGO-NOT-FOUND (err u107))
(define-constant ERR-CARGO-EXISTS (err u108))
(define-constant ERR-INVALID-STATUS (err u109))
(define-constant ERR-BERTH-EXISTS (err u110))
(define-constant ERR-CAPACITY-EXCEEDED (err u111))
(define-constant ERR-INVALID-TIMEFRAME (err u112))
(define-constant ERR-BOOKING-NOT-FOUND (err u113))
(define-constant ERR-BOOKING-EXISTS (err u114))
(define-constant ERR-BOOKING-STATUS-INVALID (err u115))
(define-constant ERR-INVALID-PARAMETER (err u116))
(define-constant ERR-DIMENSION-INVALID (err u117))
(define-constant ERR-FEE-INVALID (err u118))
(define-constant ERR-WEIGHT-INVALID (err u119))
(define-constant ERR-VOLUME-INVALID (err u120))
(define-constant ERR-AUTHORITY-EXISTS (err u121))
(define-constant ERR-AUTHORITY-NOT-FOUND (err u122))

;; System-wide configuration and operational limits
(define-constant contract-owner tx-sender)
(define-constant maximum-berth-capacity u10000)
(define-constant minimum-booking-hours u1)
(define-constant maximum-booking-hours u168)
(define-constant maximum-docking-fee u1000000)
(define-constant maximum-dimension-meters u50000)
(define-constant maximum-cargo-weight u1000000000)
(define-constant maximum-cargo-volume u10000000)
(define-constant maximum-insurance-coverage u1000000000000)

;; Berth operational state identifiers
(define-constant status-berth-available u1)
(define-constant status-berth-occupied u2)
(define-constant status-berth-maintenance u3)

;; Vessel operational state identifiers
(define-constant status-vessel-docked u1)
(define-constant status-vessel-anchored u2)
(define-constant status-vessel-departed u3)

;; Cargo handling state identifiers
(define-constant status-cargo-pending u1)
(define-constant status-cargo-loading u2)
(define-constant status-cargo-loaded u3)
(define-constant status-cargo-unloading u4)
(define-constant status-cargo-unloaded u5)
(define-constant status-cargo-cleared u6)

;; Booking lifecycle state identifiers
(define-constant status-booking-pending u1)
(define-constant status-booking-confirmed u2)
(define-constant status-booking-active u3)
(define-constant status-booking-completed u4)
(define-constant status-booking-cancelled u5)

;; Storage map for berth infrastructure and specifications
(define-map berth-records
  { berth-identifier: uint }
  {
    berth-name: (string-ascii 50),
    capacity-limit: uint,
    operational-status: uint,
    vessel-assignment: (optional uint),
    fee-per-hour: uint,
    berth-classification: (string-ascii 20),
    water-depth-meters: uint,
    length-meters: uint,
    width-meters: uint,
    timestamp-created: uint,
    timestamp-modified: uint
  }
)

;; Storage map for vessel registration and specifications
(define-map vessel-records
  { vessel-identifier: uint }
  {
    vessel-name: (string-ascii 100),
    international-maritime-number: (string-ascii 20),
    vessel-owner: principal,
    vessel-classification: (string-ascii 30),
    overall-length: uint,
    beam-width: uint,
    draft-depth: uint,
    tonnage-gross: uint,
    operational-status: uint,
    assigned-berth: (optional uint),
    timestamp-arrival: (optional uint),
    timestamp-departure: (optional uint),
    timestamp-created: uint,
    timestamp-modified: uint
  }
)

;; Storage map for cargo manifest and tracking information
(define-map cargo-records
  { cargo-identifier: uint }
  {
    cargo-description: (string-ascii 200),
    weight-kilograms: uint,
    volume-cubic-meters: uint,
    cargo-classification: (string-ascii 50),
    shipper-address: principal,
    consignee-address: principal,
    associated-vessel: uint,
    handling-status: uint,
    storage-location: (optional uint),
    customs-clearance-status: bool,
    declared-insurance-value: uint,
    handling-instructions: (string-ascii 300),
    timestamp-created: uint,
    timestamp-modified: uint
  }
)

;; Storage map for berth booking and reservation details
(define-map booking-records
  { booking-identifier: uint }
  {
    reserved-berth: uint,
    reserved-vessel: uint,
    booking-principal: principal,
    reservation-start: uint,
    reservation-end: uint,
    calculated-fee: uint,
    booking-status: uint,
    special-requirements: (string-ascii 200),
    timestamp-created: uint,
    timestamp-modified: uint
  }
)

;; Storage map for port authority roles and permissions
(define-map authority-records
  { authority-principal: principal }
  {
    authority-role: (string-ascii 50),
    permission-tier: uint,
    activation-status: bool,
    timestamp-assigned: uint
  }
)

;; Storage map for comprehensive operation audit trail
(define-map audit-records
  { audit-identifier: uint }
  {
    operation-type: (string-ascii 50),
    affected-entity-id: uint,
    entity-type: (string-ascii 20),
    executing-principal: principal,
    operation-description: (string-ascii 500),
    timestamp-executed: uint
  }
)

;; Sequential counter for generating unique berth identifiers
(define-data-var next-berth-id uint u1)

;; Sequential counter for generating unique vessel identifiers
(define-data-var next-vessel-id uint u1)

;; Sequential counter for generating unique cargo identifiers
(define-data-var next-cargo-id uint u1)

;; Sequential counter for generating unique booking identifiers
(define-data-var next-booking-id uint u1)

;; Sequential counter for generating unique audit log identifiers
(define-data-var next-audit-id uint u1)

;; Aggregate counter tracking total registered berths
(define-data-var count-total-berths uint u0)

;; Aggregate counter tracking total registered vessels
(define-data-var count-total-vessels uint u0)

;; Aggregate counter tracking total cargo entries
(define-data-var count-total-cargo uint u0)

;; Global flag controlling port operational availability
(define-data-var port-operational-flag bool true)

;; Validates that the transaction sender is the contract owner
(define-private (validate-owner-access)
  (is-eq tx-sender contract-owner)
)

;; Validates that the transaction sender has active port authority credentials
(define-private (validate-authority-access)
  (match (map-get? authority-records { authority-principal: tx-sender })
    authority-data (get activation-status authority-data)
    false
  )
)

;; Validates that the transaction sender has administrative privileges
(define-private (validate-admin-access)
  (or (validate-owner-access) (validate-authority-access))
)

;; Validates that the provided berth status code is within acceptable range
(define-private (validate-berth-status-code (status-code uint))
  (or (is-eq status-code status-berth-available)
      (is-eq status-code status-berth-occupied)
      (is-eq status-code status-berth-maintenance))
)

;; Validates that the provided vessel status code is within acceptable range
(define-private (validate-vessel-status-code (status-code uint))
  (or (is-eq status-code status-vessel-docked)
      (is-eq status-code status-vessel-anchored)
      (is-eq status-code status-vessel-departed))
)

;; Validates that the provided cargo status code is within acceptable range
(define-private (validate-cargo-status-code (status-code uint))
  (or (is-eq status-code status-cargo-pending)
      (is-eq status-code status-cargo-loading)
      (is-eq status-code status-cargo-loaded)
      (is-eq status-code status-cargo-unloading)
      (is-eq status-code status-cargo-unloaded)
      (is-eq status-code status-cargo-cleared))
)

;; Validates that the provided booking status code is within acceptable range
(define-private (validate-booking-status-code (status-code uint))
  (or (is-eq status-code status-booking-pending)
      (is-eq status-code status-booking-confirmed)
      (is-eq status-code status-booking-active)
      (is-eq status-code status-booking-completed)
      (is-eq status-code status-booking-cancelled))
)

;; Validates that booking duration falls within acceptable operational limits
(define-private (validate-booking-duration (start-time uint) (end-time uint))
  (let ((duration-hours (- end-time start-time)))
    (and (>= duration-hours minimum-booking-hours)
         (<= duration-hours maximum-booking-hours)
         (> end-time start-time)))
)

;; Validates that a string parameter contains actual content
(define-private (validate-string-content (text-string (string-ascii 500)))
  (> (len text-string) u0)
)

;; Validates that a dimension measurement is within acceptable limits
(define-private (validate-dimension-value (measurement-value uint))
  (and (> measurement-value u0) (<= measurement-value maximum-dimension-meters))
)

;; Validates that a capacity value is within acceptable operational limits
(define-private (validate-capacity-value (capacity-value uint))
  (and (> capacity-value u0) (<= capacity-value maximum-berth-capacity))
)

;; Validates that a fee amount is within acceptable charging limits
(define-private (validate-fee-amount (fee-value uint))
  (<= fee-value maximum-docking-fee)
)

;; Validates that a weight measurement is within acceptable limits
(define-private (validate-weight-value (weight-value uint))
  (and (> weight-value u0) (<= weight-value maximum-cargo-weight))
)

;; Validates that a volume measurement is within acceptable limits
(define-private (validate-volume-value (volume-value uint))
  (and (> volume-value u0) (<= volume-value maximum-cargo-volume))
)

;; Validates that an insurance value is within acceptable coverage limits
(define-private (validate-insurance-amount (insurance-value uint))
  (<= insurance-value maximum-insurance-coverage)
)

;; Validates that an identifier is a positive non-zero value
(define-private (validate-identifier-value (identifier-value uint))
  (> identifier-value u0)
)

;; Validates that a permission level is a positive value
(define-private (validate-permission-value (permission-value uint))
  (> permission-value u0)
)

;; Validates that a principal address is not the contract itself
(define-private (validate-principal-address (address-principal principal))
  (not (is-eq address-principal (as-contract tx-sender)))
)

;; Validates that an authority principal meets all security requirements
(define-private (validate-authority-principal (address-principal principal))
  (and (not (is-eq address-principal contract-owner))
       (not (is-eq address-principal (as-contract tx-sender)))
       (validate-principal-address address-principal))
)

;; Retrieves the current blockchain height as a timestamp proxy
(define-private (get-blockchain-timestamp)
  block-height
)

;; Creates a permanent audit trail entry for all system operations
(define-private (create-audit-entry (operation-type (string-ascii 50)) (entity-id uint) (entity-category (string-ascii 20)) (operation-details (string-ascii 500)))
  (let ((audit-id (var-get next-audit-id)))
    (map-set audit-records
      { audit-identifier: audit-id }
      {
        operation-type: operation-type,
        affected-entity-id: entity-id,
        entity-type: entity-category,
        executing-principal: tx-sender,
        operation-description: operation-details,
        timestamp-executed: (get-blockchain-timestamp)
      }
    )
    (var-set next-audit-id (+ audit-id u1))
    (ok audit-id))
)

;; Creates a new berth with complete infrastructure specifications
(define-public (register-new-berth (berth-name (string-ascii 50)) (capacity-limit uint) (hourly-fee uint) 
                           (classification (string-ascii 20)) (water-depth uint) (berth-length uint) (berth-width uint))
  (let ((berth-id (var-get next-berth-id)))
    (asserts! (validate-admin-access) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-string-content berth-name) ERR-INVALID-PARAMETER)
    (asserts! (validate-capacity-value capacity-limit) ERR-CAPACITY-EXCEEDED)
    (asserts! (validate-fee-amount hourly-fee) ERR-FEE-INVALID)
    (asserts! (validate-string-content classification) ERR-INVALID-PARAMETER)
    (asserts! (validate-dimension-value water-depth) ERR-DIMENSION-INVALID)
    (asserts! (validate-dimension-value berth-length) ERR-DIMENSION-INVALID)
    (asserts! (validate-dimension-value berth-width) ERR-DIMENSION-INVALID)
    (asserts! (is-none (map-get? berth-records { berth-identifier: berth-id })) ERR-BERTH-EXISTS)
    
    (map-set berth-records
      { berth-identifier: berth-id }
      {
        berth-name: berth-name,
        capacity-limit: capacity-limit,
        operational-status: status-berth-available,
        vessel-assignment: none,
        fee-per-hour: hourly-fee,
        berth-classification: classification,
        water-depth-meters: water-depth,
        length-meters: berth-length,
        width-meters: berth-width,
        timestamp-created: (get-blockchain-timestamp),
        timestamp-modified: (get-blockchain-timestamp)
      }
    )
    
    (var-set next-berth-id (+ berth-id u1))
    (var-set count-total-berths (+ (var-get count-total-berths) u1))
    
    (unwrap-panic (create-audit-entry "BERTH-REGISTRATION" berth-id "BERTH" "New berth infrastructure registered"))
    (ok berth-id))
)

;; Updates the operational status of an existing berth
(define-public (modify-berth-status (berth-id uint) (new-status uint))
  (let ((berth-data (unwrap! (map-get? berth-records { berth-identifier: berth-id }) ERR-BERTH-NOT-FOUND)))
    (asserts! (validate-admin-access) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-identifier-value berth-id) ERR-INVALID-PARAMETER)
    (asserts! (validate-berth-status-code new-status) ERR-INVALID-STATUS)
    
    (map-set berth-records
      { berth-identifier: berth-id }
      (merge berth-data { operational-status: new-status, timestamp-modified: (get-blockchain-timestamp) })
    )
    
    (unwrap-panic (create-audit-entry "BERTH-STATUS-UPDATE" berth-id "BERTH" "Berth operational status modified"))
    (ok true))
)

;; Assigns a vessel to a specific berth and updates both records
(define-public (allocate-berth-to-vessel (berth-id uint) (vessel-id uint))
  (let ((berth-data (unwrap! (map-get? berth-records { berth-identifier: berth-id }) ERR-BERTH-NOT-FOUND))
        (vessel-data (unwrap! (map-get? vessel-records { vessel-identifier: vessel-id }) ERR-VESSEL-NOT-FOUND)))
    
    (asserts! (validate-admin-access) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-identifier-value berth-id) ERR-INVALID-PARAMETER)
    (asserts! (validate-identifier-value vessel-id) ERR-INVALID-PARAMETER)
    (asserts! (is-eq (get operational-status berth-data) status-berth-available) ERR-BERTH-OCCUPIED)
    (asserts! (is-none (get assigned-berth vessel-data)) ERR-BERTH-OCCUPIED)
    
    (map-set berth-records
      { berth-identifier: berth-id }
      (merge berth-data {
        operational-status: status-berth-occupied,
        vessel-assignment: (some vessel-id),
        timestamp-modified: (get-blockchain-timestamp)
      })
    )
    
    (map-set vessel-records
      { vessel-identifier: vessel-id }
      (merge vessel-data {
        operational-status: status-vessel-docked,
        assigned-berth: (some berth-id),
        timestamp-arrival: (some (get-blockchain-timestamp)),
        timestamp-modified: (get-blockchain-timestamp)
      })
    )
    
    (unwrap-panic (create-audit-entry "BERTH-ALLOCATION" berth-id "BERTH" "Berth allocated to vessel"))
    (ok true))
)

;; Releases a berth from vessel assignment and marks vessel as departed
(define-public (deallocate-berth-from-vessel (berth-id uint))
  (let ((berth-data (unwrap! (map-get? berth-records { berth-identifier: berth-id }) ERR-BERTH-NOT-FOUND))
        (vessel-id (unwrap! (get vessel-assignment berth-data) ERR-BERTH-VACANT)))
    
    (asserts! (validate-admin-access) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-identifier-value berth-id) ERR-INVALID-PARAMETER)
    (asserts! (is-eq (get operational-status berth-data) status-berth-occupied) ERR-BERTH-VACANT)
    
    (let ((vessel-data (unwrap! (map-get? vessel-records { vessel-identifier: vessel-id }) ERR-VESSEL-NOT-FOUND)))
      (map-set berth-records
        { berth-identifier: berth-id }
        (merge berth-data {
          operational-status: status-berth-available,
          vessel-assignment: none,
          timestamp-modified: (get-blockchain-timestamp)
        })
      )
      
      (map-set vessel-records
        { vessel-identifier: vessel-id }
        (merge vessel-data {
          operational-status: status-vessel-departed,
          assigned-berth: none,
          timestamp-departure: (some (get-blockchain-timestamp)),
          timestamp-modified: (get-blockchain-timestamp)
        })
      )
      
      (unwrap-panic (create-audit-entry "BERTH-DEALLOCATION" berth-id "BERTH" "Berth released from vessel assignment"))
      (ok true)))
)

;; Registers a new vessel with complete specifications in the port system
(define-public (register-new-vessel (vessel-name (string-ascii 100)) (imo-number (string-ascii 20)) (classification (string-ascii 30))
                               (overall-length uint) (beam-width uint) (draft-depth uint) (gross-tonnage uint))
  (let ((vessel-id (var-get next-vessel-id)))
    (asserts! (validate-string-content vessel-name) ERR-INVALID-PARAMETER)
    (asserts! (validate-string-content imo-number) ERR-INVALID-PARAMETER)
    (asserts! (validate-string-content classification) ERR-INVALID-PARAMETER)
    (asserts! (validate-dimension-value overall-length) ERR-DIMENSION-INVALID)
    (asserts! (validate-dimension-value beam-width) ERR-DIMENSION-INVALID)
    (asserts! (validate-dimension-value draft-depth) ERR-DIMENSION-INVALID)
    (asserts! (> gross-tonnage u0) ERR-INVALID-PARAMETER)
    (asserts! (is-none (map-get? vessel-records { vessel-identifier: vessel-id })) ERR-VESSEL-EXISTS)
    
    (map-set vessel-records
      { vessel-identifier: vessel-id }
      {
        vessel-name: vessel-name,
        international-maritime-number: imo-number,
        vessel-owner: tx-sender,
        vessel-classification: classification,
        overall-length: overall-length,
        beam-width: beam-width,
        draft-depth: draft-depth,
        tonnage-gross: gross-tonnage,
        operational-status: status-vessel-anchored,
        assigned-berth: none,
        timestamp-arrival: none,
        timestamp-departure: none,
        timestamp-created: (get-blockchain-timestamp),
        timestamp-modified: (get-blockchain-timestamp)
      }
    )
    
    (var-set next-vessel-id (+ vessel-id u1))
    (var-set count-total-vessels (+ (var-get count-total-vessels) u1))
    
    (unwrap-panic (create-audit-entry "VESSEL-REGISTRATION" vessel-id "VESSEL" "New vessel registered in port system"))
    (ok vessel-id))
)

;; Updates the operational status of an existing vessel
(define-public (modify-vessel-status (vessel-id uint) (new-status uint))
  (let ((vessel-data (unwrap! (map-get? vessel-records { vessel-identifier: vessel-id }) ERR-VESSEL-NOT-FOUND)))
    (asserts! (or (is-eq tx-sender (get vessel-owner vessel-data)) (validate-admin-access)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-identifier-value vessel-id) ERR-INVALID-PARAMETER)
    (asserts! (validate-vessel-status-code new-status) ERR-INVALID-STATUS)
    
    (map-set vessel-records
      { vessel-identifier: vessel-id }
      (merge vessel-data { operational-status: new-status, timestamp-modified: (get-blockchain-timestamp) })
    )
    
    (unwrap-panic (create-audit-entry "VESSEL-STATUS-UPDATE" vessel-id "VESSEL" "Vessel operational status modified"))
    (ok true))
)

;; Creates a new cargo manifest entry with complete shipping details
(define-public (register-new-cargo (cargo-description (string-ascii 200)) (weight-kg uint) (volume-m3 uint) (classification (string-ascii 50))
                           (consignee principal) (vessel-id uint) (insurance-value uint) 
                           (handling-instructions (string-ascii 300)))
  (let ((cargo-id (var-get next-cargo-id)))
    (asserts! (validate-string-content cargo-description) ERR-INVALID-PARAMETER)
    (asserts! (validate-weight-value weight-kg) ERR-WEIGHT-INVALID)
    (asserts! (validate-volume-value volume-m3) ERR-VOLUME-INVALID)
    (asserts! (validate-string-content classification) ERR-INVALID-PARAMETER)
    (asserts! (validate-principal-address consignee) ERR-INVALID-PARAMETER)
    (asserts! (validate-identifier-value vessel-id) ERR-INVALID-PARAMETER)
    (asserts! (validate-insurance-amount insurance-value) ERR-INVALID-PARAMETER)
    (asserts! (validate-string-content handling-instructions) ERR-INVALID-PARAMETER)
    (asserts! (is-some (map-get? vessel-records { vessel-identifier: vessel-id })) ERR-VESSEL-NOT-FOUND)
    (asserts! (is-none (map-get? cargo-records { cargo-identifier: cargo-id })) ERR-CARGO-EXISTS)
    
    (map-set cargo-records
      { cargo-identifier: cargo-id }
      {
        cargo-description: cargo-description,
        weight-kilograms: weight-kg,
        volume-cubic-meters: volume-m3,
        cargo-classification: classification,
        shipper-address: tx-sender,
        consignee-address: consignee,
        associated-vessel: vessel-id,
        handling-status: status-cargo-pending,
        storage-location: none,
        customs-clearance-status: false,
        declared-insurance-value: insurance-value,
        handling-instructions: handling-instructions,
        timestamp-created: (get-blockchain-timestamp),
        timestamp-modified: (get-blockchain-timestamp)
      }
    )
    
    (var-set next-cargo-id (+ cargo-id u1))
    (var-set count-total-cargo (+ (var-get count-total-cargo) u1))
    
    (unwrap-panic (create-audit-entry "CARGO-REGISTRATION" cargo-id "CARGO" "New cargo manifest entry created"))
    (ok cargo-id))
)

;; Updates the handling status of an existing cargo entry
(define-public (modify-cargo-status (cargo-id uint) (new-status uint))
  (let ((cargo-data (unwrap! (map-get? cargo-records { cargo-identifier: cargo-id }) ERR-CARGO-NOT-FOUND)))
    (asserts! (or (is-eq tx-sender (get shipper-address cargo-data)) 
                  (is-eq tx-sender (get consignee-address cargo-data)) 
                  (validate-admin-access)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-identifier-value cargo-id) ERR-INVALID-PARAMETER)
    (asserts! (validate-cargo-status-code new-status) ERR-INVALID-STATUS)
    
    (map-set cargo-records
      { cargo-identifier: cargo-id }
      (merge cargo-data { handling-status: new-status, timestamp-modified: (get-blockchain-timestamp) })
    )
    
    (unwrap-panic (create-audit-entry "CARGO-STATUS-UPDATE" cargo-id "CARGO" "Cargo handling status modified"))
    (ok true))
)

;; Marks cargo as cleared through customs and regulatory processes
(define-public (approve-customs-clearance (cargo-id uint))
  (let ((cargo-data (unwrap! (map-get? cargo-records { cargo-identifier: cargo-id }) ERR-CARGO-NOT-FOUND)))
    (asserts! (validate-admin-access) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-identifier-value cargo-id) ERR-INVALID-PARAMETER)
    
    (map-set cargo-records
      { cargo-identifier: cargo-id }
      (merge cargo-data { customs-clearance-status: true, timestamp-modified: (get-blockchain-timestamp) })
    )
    
    (unwrap-panic (create-audit-entry "CUSTOMS-CLEARANCE" cargo-id "CARGO" "Cargo approved through customs"))
    (ok true))
)

;; Creates a new berth reservation with time slot and fee calculation
(define-public (create-new-booking (berth-id uint) (vessel-id uint) (start-time uint) 
                                    (end-time uint) (special-requirements (string-ascii 200)))
  (let ((booking-id (var-get next-booking-id))
        (berth-data (unwrap! (map-get? berth-records { berth-identifier: berth-id }) ERR-BERTH-NOT-FOUND))
        (vessel-data (unwrap! (map-get? vessel-records { vessel-identifier: vessel-id }) ERR-VESSEL-NOT-FOUND)))
    
    (asserts! (validate-identifier-value berth-id) ERR-INVALID-PARAMETER)
    (asserts! (validate-identifier-value vessel-id) ERR-INVALID-PARAMETER)
    (asserts! (validate-booking-duration start-time end-time) ERR-INVALID-TIMEFRAME)
    (asserts! (> start-time (get-blockchain-timestamp)) ERR-INVALID-TIMEFRAME)
    (asserts! (validate-string-content special-requirements) ERR-INVALID-PARAMETER)
    (asserts! (is-none (map-get? booking-records { booking-identifier: booking-id })) ERR-BOOKING-EXISTS)
    
    (let ((duration-hours (- end-time start-time))
          (calculated-fee (* duration-hours (get fee-per-hour berth-data))))
      
      (map-set booking-records
        { booking-identifier: booking-id }
        {
          reserved-berth: berth-id,
          reserved-vessel: vessel-id,
          booking-principal: tx-sender,
          reservation-start: start-time,
          reservation-end: end-time,
          calculated-fee: calculated-fee,
          booking-status: status-booking-pending,
          special-requirements: special-requirements,
          timestamp-created: (get-blockchain-timestamp),
          timestamp-modified: (get-blockchain-timestamp)
        }
      )
      
      (var-set next-booking-id (+ booking-id u1))
      
      (unwrap-panic (create-audit-entry "BOOKING-CREATION" booking-id "BOOKING" "New berth reservation created"))
      (ok booking-id)))
)

;; Updates the lifecycle status of an existing booking
(define-public (modify-booking-status (booking-id uint) (new-status uint))
  (let ((booking-data (unwrap! (map-get? booking-records { booking-identifier: booking-id }) ERR-BOOKING-NOT-FOUND)))
    (asserts! (or (is-eq tx-sender (get booking-principal booking-data)) (validate-admin-access)) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-identifier-value booking-id) ERR-INVALID-PARAMETER)
    (asserts! (validate-booking-status-code new-status) ERR-BOOKING-STATUS-INVALID)
    
    (map-set booking-records
      { booking-identifier: booking-id }
      (merge booking-data { booking-status: new-status, timestamp-modified: (get-blockchain-timestamp) })
    )
    
    (unwrap-panic (create-audit-entry "BOOKING-STATUS-UPDATE" booking-id "BOOKING" "Booking lifecycle status modified"))
    (ok true))
)

;; Grants port authority credentials with specified role and permissions
(define-public (grant-port-authority (authority-principal principal) (authority-role (string-ascii 50)) (permission-tier uint))
  (begin
    (asserts! (validate-owner-access) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-authority-principal authority-principal) ERR-INVALID-PARAMETER)
    (asserts! (validate-string-content authority-role) ERR-INVALID-PARAMETER)
    (asserts! (validate-permission-value permission-tier) ERR-INVALID-PARAMETER)
    (asserts! (is-none (map-get? authority-records { authority-principal: authority-principal })) ERR-AUTHORITY-EXISTS)
    
    (map-set authority-records
      { authority-principal: authority-principal }
      {
        authority-role: authority-role,
        permission-tier: permission-tier,
        activation-status: true,
        timestamp-assigned: (get-blockchain-timestamp)
      }
    )
    
    (unwrap-panic (create-audit-entry "AUTHORITY-GRANTED" u0 "AUTHORITY" "Port authority credentials granted"))
    (ok true))
)

;; Revokes port authority credentials and removes access
(define-public (revoke-port-authority (authority-principal principal))
  (begin
    (asserts! (validate-owner-access) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-authority-principal authority-principal) ERR-INVALID-PARAMETER)
    (asserts! (is-some (map-get? authority-records { authority-principal: authority-principal })) ERR-AUTHORITY-NOT-FOUND)
    
    (map-delete authority-records { authority-principal: authority-principal })
    
    (unwrap-panic (create-audit-entry "AUTHORITY-REVOKED" u0 "AUTHORITY" "Port authority credentials revoked"))
    (ok true))
)

;; Toggles the activation status of existing port authority credentials
(define-public (toggle-authority-activation (authority-principal principal) (activation-status bool))
  (let ((authority-data (unwrap! (map-get? authority-records { authority-principal: authority-principal }) ERR-AUTHORITY-NOT-FOUND)))
    (asserts! (validate-owner-access) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-authority-principal authority-principal) ERR-INVALID-PARAMETER)
    
    (map-set authority-records
      { authority-principal: authority-principal }
      (merge authority-data { activation-status: activation-status })
    )
    
    (unwrap-panic (create-audit-entry "AUTHORITY-STATUS-TOGGLE" u0 "AUTHORITY" "Port authority activation status toggled"))
    (ok true))
)

;; Sets the global operational status of the entire port facility
(define-public (configure-port-operations (operational-status bool))
  (begin
    (asserts! (validate-owner-access) ERR-UNAUTHORIZED-ACCESS)
    (var-set port-operational-flag operational-status)
    (unwrap-panic (create-audit-entry "PORT-CONFIGURATION" u0 "PORT" "Port operational status configured"))
    (ok true))
)

;; Initiates emergency shutdown of all port operations
(define-public (initiate-emergency-shutdown)
  (begin
    (asserts! (validate-owner-access) ERR-UNAUTHORIZED-ACCESS)
    (var-set port-operational-flag false)
    (unwrap-panic (create-audit-entry "EMERGENCY-SHUTDOWN" u0 "PORT" "Emergency shutdown initiated"))
    (ok true))
)

;; Restores normal port operations after emergency or maintenance
(define-public (restore-normal-operations)
  (begin
    (asserts! (validate-owner-access) ERR-UNAUTHORIZED-ACCESS)
    (var-set port-operational-flag true)
    (unwrap-panic (create-audit-entry "OPERATIONS-RESTORED" u0 "PORT" "Normal operations restored"))
    (ok true))
)

;; Forces immediate release of berth in emergency situations
(define-public (force-emergency-berth-release (berth-id uint))
  (let ((berth-data (unwrap! (map-get? berth-records { berth-identifier: berth-id }) ERR-BERTH-NOT-FOUND)))
    (asserts! (validate-owner-access) ERR-UNAUTHORIZED-ACCESS)
    (asserts! (validate-identifier-value berth-id) ERR-INVALID-PARAMETER)
    
    (map-set berth-records
      { berth-identifier: berth-id }
      (merge berth-data {
        operational-status: status-berth-available,
        vessel-assignment: none,
        timestamp-modified: (get-blockchain-timestamp)
      })
    )
    
    (unwrap-panic (create-audit-entry "EMERGENCY-BERTH-RELEASE" berth-id "BERTH" "Emergency berth release executed"))
    (ok true))
)

;; Retrieves complete berth infrastructure details
(define-read-only (get-berth-information (berth-id uint))
  (map-get? berth-records { berth-identifier: berth-id })
)

;; Retrieves complete vessel registration details
(define-read-only (get-vessel-information (vessel-id uint))
  (map-get? vessel-records { vessel-identifier: vessel-id })
)

;; Retrieves complete cargo manifest details
(define-read-only (get-cargo-information (cargo-id uint))
  (map-get? cargo-records { cargo-identifier: cargo-id })
)

;; Retrieves complete booking reservation details
(define-read-only (get-booking-information (booking-id uint))
  (map-get? booking-records { booking-identifier: booking-id })
)

;; Retrieves port authority credentials and permissions
(define-read-only (get-authority-information (authority-principal principal))
  (map-get? authority-records { authority-principal: authority-principal })
)

;; Retrieves specific audit trail entry details
(define-read-only (get-audit-trail-entry (audit-id uint))
  (map-get? audit-records { audit-identifier: audit-id })
)

;; Retrieves comprehensive port operational statistics and metrics
(define-read-only (get-port-statistics)
  {
    total-berths-registered: (var-get count-total-berths),
    total-vessels-registered: (var-get count-total-vessels),
    total-cargo-entries: (var-get count-total-cargo),
    port-operational-status: (var-get port-operational-flag),
    next-berth-identifier: (var-get next-berth-id),
    next-vessel-identifier: (var-get next-vessel-id),
    next-cargo-identifier: (var-get next-cargo-id),
    next-booking-identifier: (var-get next-booking-id),
    total-audit-entries: (var-get next-audit-id)
  }
)

;; Checks if a specific berth is currently available for assignment
(define-read-only (check-berth-availability (berth-id uint))
  (match (map-get? berth-records { berth-identifier: berth-id })
    berth-data (is-eq (get operational-status berth-data) status-berth-available)
    false
  )
)

;; Verifies if a principal has administrative authorization
(define-read-only (verify-principal-authorization (principal-address principal))
  (or (is-eq principal-address contract-owner)
      (match (map-get? authority-records { authority-principal: principal-address })
        authority-data (get activation-status authority-data)
        false))
)

;; Retrieves berth occupancy status and vessel assignment information
(define-read-only (get-berth-occupancy-details (berth-id uint))
  (match (map-get? berth-records { berth-identifier: berth-id })
    berth-data {
      berth-identifier: berth-id,
      operational-status: (get operational-status berth-data),
      vessel-assignment: (get vessel-assignment berth-data),
      is-currently-occupied: (is-eq (get operational-status berth-data) status-berth-occupied)
    }
    { berth-identifier: berth-id, operational-status: u0, vessel-assignment: none, is-currently-occupied: false }
  )
)

;; Retrieves vessel location and current berth assignment information
(define-read-only (get-vessel-location-details (vessel-id uint))
  (match (map-get? vessel-records { vessel-identifier: vessel-id })
    vessel-data {
      vessel-identifier: vessel-id,
      operational-status: (get operational-status vessel-data),
      assigned-berth: (get assigned-berth vessel-data),
      is-currently-docked: (is-eq (get operational-status vessel-data) status-vessel-docked)
    }
    { vessel-identifier: vessel-id, operational-status: u0, assigned-berth: none, is-currently-docked: false }
  )
)

;; Retrieves cargo handling status summary with key metrics
(define-read-only (get-cargo-summary (cargo-id uint))
  (match (map-get? cargo-records { cargo-identifier: cargo-id })
    cargo-data {
      cargo-identifier: cargo-id,
      associated-vessel: (get associated-vessel cargo-data),
      handling-status: (get handling-status cargo-data),
      customs-clearance-status: (get customs-clearance-status cargo-data),
      weight-kilograms: (get weight-kilograms cargo-data),
      volume-cubic-meters: (get volume-cubic-meters cargo-data)
    }
    { cargo-identifier: cargo-id, associated-vessel: u0, handling-status: u0, customs-clearance-status: false, weight-kilograms: u0, volume-cubic-meters: u0 }
  )
)