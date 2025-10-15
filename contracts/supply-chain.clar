;; CoffChain Supply Chain Contract
;; This contract handles coffee batch tracking, custody transfers, and supply chain management

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-authorized (err u201))
(define-constant err-batch-not-found (err u202))
(define-constant err-batch-exists (err u203))
(define-constant err-invalid-stage (err u204))
(define-constant err-invalid-transfer (err u205))
(define-constant err-batch-locked (err u206))
(define-constant err-actor-not-found (err u207))
(define-constant err-invalid-quality (err u208))
(define-constant err-insufficient-payment (err u209))
(define-constant err-location-invalid (err u210))

;; Supply chain stage constants
(define-constant stage-farm "farm")
(define-constant stage-processing "processing")
(define-constant stage-export "export")
(define-constant stage-import "import")
(define-constant stage-roasting "roasting")
(define-constant stage-distribution "distribution")
(define-constant stage-retail "retail")
(define-constant stage-consumer "consumer")

;; Actor type constants
(define-constant actor-farmer "farmer")
(define-constant actor-processor "processor")
(define-constant actor-exporter "exporter")
(define-constant actor-importer "importer")
(define-constant actor-roaster "roaster")
(define-constant actor-distributor "distributor")
(define-constant actor-retailer "retailer")

;; Batch status constants
(define-constant status-active "active")
(define-constant status-in-transit "in-transit")
(define-constant status-processing "processing")
(define-constant status-completed "completed")
(define-constant status-rejected "rejected")

;; Transaction fee constants (in microSTX)
(define-constant batch-creation-fee u1000000) ;; 1 STX
(define-constant transfer-fee u500000) ;; 0.5 STX
(define-constant processing-fee u300000) ;; 0.3 STX

;; Data Variables
(define-data-var next-batch-id uint u1)
(define-data-var next-actor-id uint u1)
(define-data-var next-event-id uint u1)
(define-data-var total-batches uint u0)
(define-data-var total-actors uint u0)
(define-data-var total-transfers uint u0)
(define-data-var supply-chain-revenue uint u0)

;; Coffee Batch Data Structure
(define-map coffee-batches
  { batch-id: uint }
  {
    origin-harvest-id: uint,
    current-owner: principal,
    current-stage: (string-ascii 20),
    batch-code: (string-ascii 50),
    quantity: uint, ;; in kilograms
    quality-grade: (string-ascii 20),
    processing-date: uint,
    roast-date: (optional uint),
    expiry-date: uint,
    current-location: (string-ascii 100),
    destination: (string-ascii 100),
    price-per-kg: uint,
    total-value: uint,
    certifications: (string-ascii 200),
    packaging-type: (string-ascii 50),
    storage-conditions: (string-ascii 100),
    status: (string-ascii 20),
    is-locked: bool,
    creation-date: uint
  }
)

;; Batch code to ID mapping
(define-map batch-code-to-id
  { batch-code: (string-ascii 50) }
  { batch-id: uint }
)

;; Supply Chain Actor Data Structure
(define-map supply-chain-actors
  { actor-id: uint }
  {
    owner: principal,
    company-name: (string-ascii 100),
    actor-type: (string-ascii 20),
    license-number: (string-ascii 50),
    location: (string-ascii 100),
    contact-info: (string-ascii 200),
    certification-status: (string-ascii 50),
    reputation-score: uint,
    total-batches-handled: uint,
    registration-date: uint,
    is-active: bool,
    specialization: (string-ascii 100)
  }
)

;; Actor name to ID mapping
(define-map actor-name-to-id
  { company-name: (string-ascii 100) }
  { actor-id: uint }
)

;; Supply Chain Events (tracking all batch movements)
(define-map supply-chain-events
  { event-id: uint }
  {
    batch-id: uint,
    from-actor: principal,
    to-actor: principal,
    event-type: (string-ascii 30),
    stage: (string-ascii 20),
    location: (string-ascii 100),
    timestamp: uint,
    quantity: uint,
    price: uint,
    quality-assessment: (string-ascii 200),
    processing-notes: (string-ascii 300),
    transport-method: (string-ascii 50),
    estimated-arrival: uint
  }
)

;; Batch event history tracking
(define-map batch-events
  { batch-id: uint, event-index: uint }
  { event-id: uint }
)

(define-map batch-event-count
  { batch-id: uint }
  { count: uint }
)

;; Processing records for different stages
(define-map processing-records
  { record-id: uint }
  {
    batch-id: uint,
    processor: principal,
    processing-type: (string-ascii 30),
    start-date: uint,
    end-date: uint,
    input-quantity: uint,
    output-quantity: uint,
    loss-percentage: uint,
    processing-parameters: (string-ascii 400),
    quality-before: uint,
    quality-after: uint,
    notes: (string-ascii 300)
  }
)

(define-data-var next-record-id uint u1)

;; Roasting profiles for coffee roasters
(define-map roasting-profiles
  { profile-id: uint }
  {
    batch-id: uint,
    roaster: principal,
    roast-date: uint,
    roast-level: (string-ascii 20),
    temperature-curve: (string-ascii 200),
    duration: uint, ;; in minutes
    first-crack-time: uint,
    second-crack-time: (optional uint),
    end-temperature: uint,
    development-ratio: uint, ;; percentage * 10
    flavor-notes: (string-ascii 300),
    cupping-score: uint
  }
)

(define-data-var next-profile-id uint u1)

;; Quality assessments at different stages
(define-map quality-assessments
  { assessment-id: uint }
  {
    batch-id: uint,
    assessor: principal,
    assessment-stage: (string-ascii 20),
    assessment-date: uint,
    moisture-content: uint,
    defect-count: uint,
    color-score: uint,
    aroma-score: uint,
    flavor-score: uint,
    overall-score: uint,
    notes: (string-ascii 400),
    pass-fail: bool
  }
)

(define-data-var next-assessment-id uint u1)

;; Read-only functions

;; Get batch information by ID
(define-read-only (get-batch (batch-id uint))
  (map-get? coffee-batches { batch-id: batch-id })
)

;; Get batch by batch code
(define-read-only (get-batch-by-code (batch-code (string-ascii 50)))
  (match (map-get? batch-code-to-id { batch-code: batch-code })
    batch-data (get-batch (get batch-id batch-data))
    none
  )
)

;; Get supply chain actor information
(define-read-only (get-actor (actor-id uint))
  (map-get? supply-chain-actors { actor-id: actor-id })
)

;; Get actor by company name
(define-read-only (get-actor-by-name (company-name (string-ascii 100)))
  (match (map-get? actor-name-to-id { company-name: company-name })
    actor-data (get-actor (get actor-id actor-data))
    none
  )
)

;; Get supply chain event
(define-read-only (get-event (event-id uint))
  (map-get? supply-chain-events { event-id: event-id })
)

;; Check if batch exists
(define-read-only (batch-exists (batch-code (string-ascii 50)))
  (is-some (get-batch-by-code batch-code))
)

;; Get batch event count
(define-read-only (get-batch-event-count (batch-id uint))
  (default-to { count: u0 } (map-get? batch-event-count { batch-id: batch-id }))
)

;; Get complete batch history
(define-read-only (get-batch-history (batch-id uint))
  (let (
    (event-count-data (get-batch-event-count batch-id))
  )
    {
      batch-id: batch-id,
      total-events: (get count event-count-data)
    }
  )
)

;; Get supply chain statistics
(define-read-only (get-supply-chain-stats)
  {
    total-batches: (var-get total-batches),
    total-actors: (var-get total-actors),
    total-transfers: (var-get total-transfers),
    supply-chain-revenue: (var-get supply-chain-revenue),
    next-batch-id: (var-get next-batch-id)
  }
)

;; Validate supply chain stage progression
(define-read-only (valid-stage-transition (from-stage (string-ascii 20)) (to-stage (string-ascii 20)))
  (or
    (and (is-eq from-stage stage-farm) (is-eq to-stage stage-processing))
    (or
      (and (is-eq from-stage stage-processing) (is-eq to-stage stage-export))
      (or
        (and (is-eq from-stage stage-export) (is-eq to-stage stage-import))
        (or
          (and (is-eq from-stage stage-import) (is-eq to-stage stage-roasting))
          (or
            (and (is-eq from-stage stage-roasting) (is-eq to-stage stage-distribution))
            (or
              (and (is-eq from-stage stage-distribution) (is-eq to-stage stage-retail))
              (and (is-eq from-stage stage-retail) (is-eq to-stage stage-consumer))
            )
          )
        )
      )
    )
  )
)

;; Check if principal owns batch
(define-read-only (is-batch-owner (batch-id uint) (owner principal))
  (match (get-batch batch-id)
    batch
    (is-eq (get current-owner batch) owner)
    false
  )
)

;; Public functions

;; Register as a supply chain actor
(define-public (register-actor
  (company-name (string-ascii 100))
  (actor-type (string-ascii 20))
  (license-number (string-ascii 50))
  (location (string-ascii 100))
  (contact-info (string-ascii 200))
  (specialization (string-ascii 100))
)
  (let (
    (actor-id (var-get next-actor-id))
  )
    ;; Check if actor already exists
    (asserts! (is-none (get-actor-by-name company-name)) err-actor-not-found)
    
    ;; Create actor record
    (map-set supply-chain-actors
      { actor-id: actor-id }
      {
        owner: tx-sender,
        company-name: company-name,
        actor-type: actor-type,
        license-number: license-number,
        location: location,
        contact-info: contact-info,
        certification-status: "pending",
        reputation-score: u100,
        total-batches-handled: u0,
        registration-date: stacks-block-height,
        is-active: true,
        specialization: specialization
      }
    )
    
    ;; Map company name to actor ID
    (map-set actor-name-to-id
      { company-name: company-name }
      { actor-id: actor-id }
    )
    
    ;; Update counters
    (var-set next-actor-id (+ actor-id u1))
    (var-set total-actors (+ (var-get total-actors) u1))
    
    (ok actor-id)
  )
)

;; Create a new coffee batch for tracking
(define-public (create-batch
  (origin-harvest-id uint)
  (batch-code (string-ascii 50))
  (quantity uint)
  (quality-grade (string-ascii 20))
  (expiry-date uint)
  (current-location (string-ascii 100))
  (price-per-kg uint)
  (certifications (string-ascii 200))
  (packaging-type (string-ascii 50))
)
  (let (
    (batch-id (var-get next-batch-id))
    (total-value (* quantity price-per-kg))
  )
    ;; Check if batch code already exists
    (asserts! (not (batch-exists batch-code)) err-batch-exists)
    
    ;; Process batch creation fee
    (try! (stx-transfer? batch-creation-fee tx-sender contract-owner))
    
    ;; Create batch record
    (map-set coffee-batches
      { batch-id: batch-id }
      {
        origin-harvest-id: origin-harvest-id,
        current-owner: tx-sender,
        current-stage: stage-farm,
        batch-code: batch-code,
        quantity: quantity,
        quality-grade: quality-grade,
        processing-date: stacks-block-height,
        roast-date: none,
        expiry-date: expiry-date,
        current-location: current-location,
        destination: "",
        price-per-kg: price-per-kg,
        total-value: total-value,
        certifications: certifications,
        packaging-type: packaging-type,
        storage-conditions: "dry, cool storage",
        status: status-active,
        is-locked: false,
        creation-date: stacks-block-height
      }
    )
    
    ;; Map batch code to ID
    (map-set batch-code-to-id
      { batch-code: batch-code }
      { batch-id: batch-id }
    )
    
    ;; Create initial supply chain event
    (let (
      (event-id (var-get next-event-id))
    )
      (map-set supply-chain-events
        { event-id: event-id }
        {
          batch-id: batch-id,
          from-actor: tx-sender,
          to-actor: tx-sender,
          event-type: "batch-creation",
          stage: stage-farm,
          location: current-location,
          timestamp: stacks-block-height,
          quantity: quantity,
          price: price-per-kg,
          quality-assessment: quality-grade,
          processing-notes: "Initial batch creation",
          transport-method: "n/a",
          estimated-arrival: u0
        }
      )
      
      ;; Initialize batch event tracking
      (map-set batch-event-count
        { batch-id: batch-id }
        { count: u1 }
      )
      
      (map-set batch-events
        { batch-id: batch-id, event-index: u1 }
        { event-id: event-id }
      )
      
      (var-set next-event-id (+ event-id u1))
    )
    
    ;; Update counters
    (var-set next-batch-id (+ batch-id u1))
    (var-set total-batches (+ (var-get total-batches) u1))
    (var-set supply-chain-revenue (+ (var-get supply-chain-revenue) batch-creation-fee))
    
    (ok batch-id)
  )
)

;; Transfer custody of a batch to another actor
(define-public (transfer-custody
  (batch-id uint)
  (new-owner principal)
  (new-stage (string-ascii 20))
  (transport-method (string-ascii 50))
  (estimated-arrival uint)
  (price uint)
  (notes (string-ascii 300))
)
  (let (
    (event-id (var-get next-event-id))
  )
    (match (get-batch batch-id)
      batch
      (let (
        (current-stage (get current-stage batch))
        (quantity (get quantity batch))
      )
        ;; Validate transfer authorization
        (asserts! (is-batch-owner batch-id tx-sender) err-not-authorized)
        (asserts! (not (get is-locked batch)) err-batch-locked)
        (asserts! (valid-stage-transition current-stage new-stage) err-invalid-stage)
        
        ;; Process transfer fee
        (try! (stx-transfer? transfer-fee tx-sender contract-owner))
        
        ;; Update batch ownership and stage
        (map-set coffee-batches
          { batch-id: batch-id }
          (merge batch {
            current-owner: new-owner,
            current-stage: new-stage,
            status: status-in-transit,
            total-value: price
          })
        )
        
        ;; Record supply chain event
        (map-set supply-chain-events
          { event-id: event-id }
          {
            batch-id: batch-id,
            from-actor: tx-sender,
            to-actor: new-owner,
            event-type: "custody-transfer",
            stage: new-stage,
            location: (get current-location batch),
            timestamp: stacks-block-height,
            quantity: quantity,
            price: price,
            quality-assessment: (get quality-grade batch),
            processing-notes: notes,
            transport-method: transport-method,
            estimated-arrival: estimated-arrival
          }
        )
        
        ;; Update batch event tracking
        (let (
          (current-event-count (get count (get-batch-event-count batch-id)))
          (new-event-count (+ current-event-count u1))
        )
          (map-set batch-event-count
            { batch-id: batch-id }
            { count: new-event-count }
          )
          
          (map-set batch-events
            { batch-id: batch-id, event-index: new-event-count }
            { event-id: event-id }
          )
        )
        
        ;; Update counters
        (var-set next-event-id (+ event-id u1))
        (var-set total-transfers (+ (var-get total-transfers) u1))
        (var-set supply-chain-revenue (+ (var-get supply-chain-revenue) transfer-fee))
        
        (ok event-id)
      )
      err-batch-not-found
    )
  )
)

;; Record processing activities on a batch
(define-public (record-processing
  (batch-id uint)
  (processing-type (string-ascii 30))
  (input-quantity uint)
  (output-quantity uint)
  (processing-parameters (string-ascii 400))
  (quality-before uint)
  (quality-after uint)
  (notes (string-ascii 300))
)
  (let (
    (record-id (var-get next-record-id))
    (loss-percentage (if (> input-quantity u0) 
                       (/ (* (- input-quantity output-quantity) u100) input-quantity)
                       u0))
  )
    ;; Validate batch ownership and status
    (asserts! (is-batch-owner batch-id tx-sender) err-not-authorized)
    (asserts! (is-some (get-batch batch-id)) err-batch-not-found)
    
    ;; Process recording fee
    (try! (stx-transfer? processing-fee tx-sender contract-owner))
    
    ;; Create processing record
    (map-set processing-records
      { record-id: record-id }
      {
        batch-id: batch-id,
        processor: tx-sender,
        processing-type: processing-type,
        start-date: stacks-block-height,
        end-date: stacks-block-height,
        input-quantity: input-quantity,
        output-quantity: output-quantity,
        loss-percentage: loss-percentage,
        processing-parameters: processing-parameters,
        quality-before: quality-before,
        quality-after: quality-after,
        notes: notes
      }
    )
    
    ;; Update batch with new quantity and status
    (match (get-batch batch-id)
      batch
      (map-set coffee-batches
        { batch-id: batch-id }
        (merge batch {
          quantity: output-quantity,
          status: status-processing,
          processing-date: stacks-block-height
        })
      )
      false
    )
    
    ;; Update counters
    (var-set next-record-id (+ record-id u1))
    (var-set supply-chain-revenue (+ (var-get supply-chain-revenue) processing-fee))
    
    (ok record-id)
  )
)

;; Update batch location during transport
(define-public (update-location (batch-id uint) (new-location (string-ascii 100)))
  (match (get-batch batch-id)
    batch
    (begin
      ;; Only current owner can update location
      (asserts! (is-batch-owner batch-id tx-sender) err-not-authorized)
      
      (map-set coffee-batches
        { batch-id: batch-id }
        (merge batch {
          current-location: new-location
        })
      )
      
      (ok true)
    )
    err-batch-not-found
  )
)

;; Complete batch journey (mark as delivered)
(define-public (complete-batch (batch-id uint))
  (match (get-batch batch-id)
    batch
    (begin
      (asserts! (is-batch-owner batch-id tx-sender) err-not-authorized)
      
      (map-set coffee-batches
        { batch-id: batch-id }
        (merge batch {
          status: status-completed,
          is-locked: true
        })
      )
      
      (ok true)
    )
    err-batch-not-found
  )
)

;; Emergency batch lock (admin only)
(define-public (emergency-lock-batch (batch-id uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (match (get-batch batch-id)
      batch
      (begin
        (map-set coffee-batches
          { batch-id: batch-id }
          (merge batch {
            is-locked: true,
            status: "locked"
          })
        )
        
        (ok true)
      )
      err-batch-not-found
    )
  )
)

;; title: supply-chain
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

