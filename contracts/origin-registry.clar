;; CoffChain Origin Registry Contract
;; This contract handles coffee farm registration, bean varieties, and harvest tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-farm-not-found (err u102))
(define-constant err-farm-exists (err u103))
(define-constant err-variety-not-found (err u104))
(define-constant err-variety-exists (err u105))
(define-constant err-harvest-not-found (err u106))
(define-constant err-invalid-coordinates (err u107))
(define-constant err-invalid-altitude (err u108))
(define-constant err-invalid-quality-score (err u109))
(define-constant err-insufficient-payment (err u110))

;; Coffee variety constants
(define-constant variety-arabica "arabica")
(define-constant variety-robusta "robusta")
(define-constant variety-liberica "liberica")
(define-constant variety-excelsa "excelsa")

;; Processing method constants
(define-constant process-washed "washed")
(define-constant process-natural "natural")
(define-constant process-honey "honey")
(define-constant process-pulped-natural "pulped-natural")

;; Certification constants
(define-constant cert-organic "organic")
(define-constant cert-fair-trade "fair-trade")
(define-constant cert-rainforest-alliance "rainforest-alliance")
(define-constant cert-bird-friendly "bird-friendly")

;; Registration fee constants (in microSTX)
(define-constant farm-registration-fee u2000000) ;; 2 STX
(define-constant variety-registration-fee u500000) ;; 0.5 STX
(define-constant harvest-recording-fee u1000000) ;; 1 STX

;; Data Variables
(define-data-var next-farm-id uint u1)
(define-data-var next-variety-id uint u1)
(define-data-var next-harvest-id uint u1)
(define-data-var total-farms uint u0)
(define-data-var total-varieties uint u0)
(define-data-var total-harvests uint u0)
(define-data-var registry-revenue uint u0)

;; Farm Data Structure
(define-map farms
  { farm-id: uint }
  {
    owner: principal,
    farm-name: (string-ascii 100),
    country: (string-ascii 50),
    region: (string-ascii 100),
    latitude: int,
    longitude: int,
    altitude: uint,
    farm-size: uint, ;; in hectares
    soil-type: (string-ascii 50),
    climate-zone: (string-ascii 30),
    rainfall: uint, ;; annual mm
    temperature-avg: uint, ;; celsius * 10 for precision
    registration-date: uint,
    is-certified-organic: bool,
    is-fair-trade: bool,
    certification-body: (string-ascii 100),
    contact-info: (string-ascii 200),
    is-active: bool
  }
)

;; Farm name to ID mapping
(define-map farm-name-to-id
  { farm-name: (string-ascii 100), owner: principal }
  { farm-id: uint }
)

;; Coffee Variety Data Structure
(define-map coffee-varieties
  { variety-id: uint }
  {
    farm-id: uint,
    variety-name: (string-ascii 50),
    variety-type: (string-ascii 20), ;; arabica, robusta, etc.
    cultivar: (string-ascii 50),
    planting-date: uint,
    tree-age: uint, ;; in months
    trees-planted: uint,
    expected-yield: uint, ;; kg per hectare
    disease-resistance: (string-ascii 100),
    flavor-profile: (string-ascii 200),
    processing-notes: (string-ascii 300),
    is-heirloom: bool,
    genetic-origin: (string-ascii 100)
  }
)

;; Farm varieties tracking
(define-map farm-varieties
  { farm-id: uint, variety-index: uint }
  { variety-id: uint }
)

(define-map farm-variety-count
  { farm-id: uint }
  { count: uint }
)

;; Harvest Data Structure
(define-map harvests
  { harvest-id: uint }
  {
    farm-id: uint,
    variety-id: uint,
    harvest-season: (string-ascii 20),
    harvest-year: uint,
    harvest-date: uint,
    quantity: uint, ;; in kilograms
    processing-method: (string-ascii 30),
    drying-method: (string-ascii 30),
    moisture-content: uint, ;; percentage * 10
    defect-rate: uint, ;; percentage * 10
    cupping-score: uint, ;; SCA score * 10
    picker-wages: uint, ;; payment per kg
    total-labor-cost: uint,
    notes: (string-ascii 400),
    quality-grade: (string-ascii 20),
    buyer-premium: uint, ;; additional payment for quality
    is-certified: bool
  }
)

;; Farm harvest tracking
(define-map farm-harvests
  { farm-id: uint, harvest-index: uint }
  { harvest-id: uint }
)

(define-map farm-harvest-count
  { farm-id: uint }
  { count: uint }
)

;; Quality certifications tracking
(define-map quality-certifications
  { cert-id: uint }
  {
    farm-id: uint,
    certification-type: (string-ascii 50),
    certifying-body: (string-ascii 100),
    issue-date: uint,
    expiry-date: uint,
    certificate-number: (string-ascii 50),
    inspection-notes: (string-ascii 300),
    is-active: bool
  }
)

(define-data-var next-cert-id uint u1)

;; Farm production statistics
(define-map farm-stats
  { farm-id: uint }
  {
    total-production: uint,
    average-quality: uint,
    harvest-count: uint,
    revenue-generated: uint,
    certifications-held: uint
  }
)

;; Read-only functions

;; Get farm information by ID
(define-read-only (get-farm (farm-id uint))
  (map-get? farms { farm-id: farm-id })
)

;; Get farm by name and owner
(define-read-only (get-farm-by-name (farm-name (string-ascii 100)) (owner principal))
  (match (map-get? farm-name-to-id { farm-name: farm-name, owner: owner })
    farm-data (get-farm (get farm-id farm-data))
    none
  )
)

;; Get coffee variety information
(define-read-only (get-variety (variety-id uint))
  (map-get? coffee-varieties { variety-id: variety-id })
)

;; Get harvest information
(define-read-only (get-harvest (harvest-id uint))
  (map-get? harvests { harvest-id: harvest-id })
)

;; Check if farm exists
(define-read-only (farm-exists (farm-name (string-ascii 100)) (owner principal))
  (is-some (get-farm-by-name farm-name owner))
)

;; Get farm statistics
(define-read-only (get-farm-stats (farm-id uint))
  (map-get? farm-stats { farm-id: farm-id })
)

;; Get farm variety count
(define-read-only (get-farm-variety-count (farm-id uint))
  (default-to { count: u0 } (map-get? farm-variety-count { farm-id: farm-id }))
)

;; Get farm harvest count
(define-read-only (get-farm-harvest-count (farm-id uint))
  (default-to { count: u0 } (map-get? farm-harvest-count { farm-id: farm-id }))
)

;; Get registry statistics
(define-read-only (get-registry-stats)
  {
    total-farms: (var-get total-farms),
    total-varieties: (var-get total-varieties),
    total-harvests: (var-get total-harvests),
    registry-revenue: (var-get registry-revenue),
    next-farm-id: (var-get next-farm-id)
  }
)

;; Validate coordinates (simplified validation)
(define-read-only (valid-coordinates (latitude int) (longitude int))
  (and
    (>= latitude -9000) ;; -90.00 degrees
    (<= latitude 9000)  ;; 90.00 degrees
    (>= longitude -18000) ;; -180.00 degrees
    (<= longitude 18000)  ;; 180.00 degrees
  )
)

;; Validate altitude (reasonable range for coffee growing)
(define-read-only (valid-altitude (altitude uint))
  (and (>= altitude u200) (<= altitude u2500)) ;; 200m to 2500m
)

;; Validate cupping score (SCA standard 0-100)
(define-read-only (valid-cupping-score (score uint))
  (<= score u1000) ;; max 100.0 (stored as 1000)
)

;; Check if farm is owned by principal
(define-read-only (is-farm-owner (farm-id uint) (owner principal))
  (match (get-farm farm-id)
    farm
    (is-eq (get owner farm) owner)
    false
  )
)

;; Public functions

;; Register a new coffee farm
(define-public (register-farm
  (farm-name (string-ascii 100))
  (country (string-ascii 50))
  (region (string-ascii 100))
  (latitude int)
  (longitude int)
  (altitude uint)
  (farm-size uint)
  (soil-type (string-ascii 50))
  (climate-zone (string-ascii 30))
  (rainfall uint)
  (temperature-avg uint)
  (contact-info (string-ascii 200))
)
  (let (
    (farm-id (var-get next-farm-id))
  )
    ;; Validate inputs
    (asserts! (not (farm-exists farm-name tx-sender)) err-farm-exists)
    (asserts! (valid-coordinates latitude longitude) err-invalid-coordinates)
    (asserts! (valid-altitude altitude) err-invalid-altitude)
    
    ;; Process registration fee
    (try! (stx-transfer? farm-registration-fee tx-sender contract-owner))
    
    ;; Create farm record
    (map-set farms
      { farm-id: farm-id }
      {
        owner: tx-sender,
        farm-name: farm-name,
        country: country,
        region: region,
        latitude: latitude,
        longitude: longitude,
        altitude: altitude,
        farm-size: farm-size,
        soil-type: soil-type,
        climate-zone: climate-zone,
        rainfall: rainfall,
        temperature-avg: temperature-avg,
        registration-date: stacks-block-height,
        is-certified-organic: false,
        is-fair-trade: false,
        certification-body: "",
        contact-info: contact-info,
        is-active: true
      }
    )
    
    ;; Map farm name to ID
    (map-set farm-name-to-id
      { farm-name: farm-name, owner: tx-sender }
      { farm-id: farm-id }
    )
    
    ;; Initialize farm statistics
    (map-set farm-stats
      { farm-id: farm-id }
      {
        total-production: u0,
        average-quality: u0,
        harvest-count: u0,
        revenue-generated: u0,
        certifications-held: u0
      }
    )
    
    ;; Update counters
    (var-set next-farm-id (+ farm-id u1))
    (var-set total-farms (+ (var-get total-farms) u1))
    (var-set registry-revenue (+ (var-get registry-revenue) farm-registration-fee))
    
    (ok farm-id)
  )
)

;; Register a coffee variety for a farm
(define-public (register-bean-variety
  (farm-id uint)
  (variety-name (string-ascii 50))
  (variety-type (string-ascii 20))
  (cultivar (string-ascii 50))
  (planting-date uint)
  (tree-age uint)
  (trees-planted uint)
  (expected-yield uint)
  (disease-resistance (string-ascii 100))
  (flavor-profile (string-ascii 200))
  (is-heirloom bool)
  (genetic-origin (string-ascii 100))
)
  (let (
    (variety-id (var-get next-variety-id))
  )
    ;; Validate farm exists and caller is owner
    (asserts! (is-farm-owner farm-id tx-sender) err-not-authorized)
    
    ;; Process variety registration fee
    (try! (stx-transfer? variety-registration-fee tx-sender contract-owner))
    
    ;; Create variety record
    (map-set coffee-varieties
      { variety-id: variety-id }
      {
        farm-id: farm-id,
        variety-name: variety-name,
        variety-type: variety-type,
        cultivar: cultivar,
        planting-date: planting-date,
        tree-age: tree-age,
        trees-planted: trees-planted,
        expected-yield: expected-yield,
        disease-resistance: disease-resistance,
        flavor-profile: flavor-profile,
        processing-notes: "",
        is-heirloom: is-heirloom,
        genetic-origin: genetic-origin
      }
    )
    
    ;; Update farm variety tracking
    (let (
      (current-count (get count (get-farm-variety-count farm-id)))
      (new-count (+ current-count u1))
    )
      (map-set farm-variety-count
        { farm-id: farm-id }
        { count: new-count }
      )
      
      (map-set farm-varieties
        { farm-id: farm-id, variety-index: new-count }
        { variety-id: variety-id }
      )
    )
    
    ;; Update counters
    (var-set next-variety-id (+ variety-id u1))
    (var-set total-varieties (+ (var-get total-varieties) u1))
    (var-set registry-revenue (+ (var-get registry-revenue) variety-registration-fee))
    
    (ok variety-id)
  )
)

;; Record a harvest for a specific variety
(define-public (record-harvest
  (farm-id uint)
  (variety-id uint)
  (harvest-season (string-ascii 20))
  (harvest-year uint)
  (quantity uint)
  (processing-method (string-ascii 30))
  (drying-method (string-ascii 30))
  (moisture-content uint)
  (defect-rate uint)
  (cupping-score uint)
  (picker-wages uint)
  (quality-grade (string-ascii 20))
  (notes (string-ascii 400))
)
  (let (
    (harvest-id (var-get next-harvest-id))
    (total-labor-cost (* quantity picker-wages))
  )
    ;; Validate farm ownership and variety exists
    (asserts! (is-farm-owner farm-id tx-sender) err-not-authorized)
    (asserts! (is-some (get-variety variety-id)) err-variety-not-found)
    (asserts! (valid-cupping-score cupping-score) err-invalid-quality-score)
    
    ;; Validate variety belongs to farm
    (match (get-variety variety-id)
      variety
      (asserts! (is-eq (get farm-id variety) farm-id) err-not-authorized)
      (asserts! false err-variety-not-found)
    )
    
    ;; Process harvest recording fee
    (try! (stx-transfer? harvest-recording-fee tx-sender contract-owner))
    
    ;; Create harvest record
    (map-set harvests
      { harvest-id: harvest-id }
      {
        farm-id: farm-id,
        variety-id: variety-id,
        harvest-season: harvest-season,
        harvest-year: harvest-year,
        harvest-date: stacks-block-height,
        quantity: quantity,
        processing-method: processing-method,
        drying-method: drying-method,
        moisture-content: moisture-content,
        defect-rate: defect-rate,
        cupping-score: cupping-score,
        picker-wages: picker-wages,
        total-labor-cost: total-labor-cost,
        notes: notes,
        quality-grade: quality-grade,
        buyer-premium: u0,
        is-certified: false
      }
    )
    
    ;; Update farm harvest tracking
    (let (
      (current-count (get count (get-farm-harvest-count farm-id)))
      (new-count (+ current-count u1))
    )
      (map-set farm-harvest-count
        { farm-id: farm-id }
        { count: new-count }
      )
      
      (map-set farm-harvests
        { farm-id: farm-id, harvest-index: new-count }
        { harvest-id: harvest-id }
      )
    )
    
    ;; Update farm statistics
    (match (get-farm-stats farm-id)
      stats
      (let (
        (new-total-production (+ (get total-production stats) quantity))
        (new-harvest-count (+ (get harvest-count stats) u1))
        (new-avg-quality (/ (+ (* (get average-quality stats) (get harvest-count stats)) cupping-score) new-harvest-count))
      )
        (map-set farm-stats
          { farm-id: farm-id }
          (merge stats {
            total-production: new-total-production,
            average-quality: new-avg-quality,
            harvest-count: new-harvest-count
          })
        )
      )
      ;; Create initial stats if none exist
      (map-set farm-stats
        { farm-id: farm-id }
        {
          total-production: quantity,
          average-quality: cupping-score,
          harvest-count: u1,
          revenue-generated: u0,
          certifications-held: u0
        }
      )
    )
    
    ;; Update counters
    (var-set next-harvest-id (+ harvest-id u1))
    (var-set total-harvests (+ (var-get total-harvests) u1))
    (var-set registry-revenue (+ (var-get registry-revenue) harvest-recording-fee))
    
    (ok harvest-id)
  )
)

;; Add quality certification to a farm
(define-public (certify-quality
  (farm-id uint)
  (certification-type (string-ascii 50))
  (certifying-body (string-ascii 100))
  (certificate-number (string-ascii 50))
  (expiry-date uint)
  (inspection-notes (string-ascii 300))
)
  (let (
    (cert-id (var-get next-cert-id))
  )
    ;; Validate farm ownership
    (asserts! (is-farm-owner farm-id tx-sender) err-not-authorized)
    
    ;; Create certification record
    (map-set quality-certifications
      { cert-id: cert-id }
      {
        farm-id: farm-id,
        certification-type: certification-type,
        certifying-body: certifying-body,
        issue-date: stacks-block-height,
        expiry-date: expiry-date,
        certificate-number: certificate-number,
        inspection-notes: inspection-notes,
        is-active: true
      }
    )
    
    ;; Update farm certification status
    (match (get-farm farm-id)
      farm
      (let (
        (updated-farm (if (is-eq certification-type cert-organic)
                        (merge farm { is-certified-organic: true })
                        (if (is-eq certification-type cert-fair-trade)
                          (merge farm { is-fair-trade: true })
                          farm)))
      )
        (map-set farms
          { farm-id: farm-id }
          (merge updated-farm { certification-body: certifying-body })
        )
      )
      false
    )
    
    ;; Update farm statistics
    (match (get-farm-stats farm-id)
      stats
      (map-set farm-stats
        { farm-id: farm-id }
        (merge stats {
          certifications-held: (+ (get certifications-held stats) u1)
        })
      )
      false
    )
    
    ;; Update counter
    (var-set next-cert-id (+ cert-id u1))
    
    (ok cert-id)
  )
)

;; Update farm status (owner only)
(define-public (update-farm-status (farm-id uint) (is-active bool))
  (match (get-farm farm-id)
    farm
    (begin
      (asserts! (is-farm-owner farm-id tx-sender) err-not-authorized)
      
      (map-set farms
        { farm-id: farm-id }
        (merge farm { is-active: is-active })
      )
      
      (ok true)
    )
    err-farm-not-found
  )
)

;; Emergency pause function (admin only)
(define-public (emergency-pause)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    ;; In a real implementation, this would set a pause flag
    (ok true)
  )
)

;; title: origin-registry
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

