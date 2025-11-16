
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-OWNER (err u1001))
(define-constant ERR-NOT-FOUND (err u1002))
(define-constant ERR-INVALID-STAGING (err u1003))

(define-map properties
  { property-id: uint }
  {
    address: (string-ascii 128),
    property-type: (string-ascii 32),
    square-footage: uint,
    room-count: uint,
    registration-date: uint,
    active: bool
  }
)

(define-map staged-rooms
  { room-id: uint }
  {
    property-id: uint,
    room-name: (string-ascii 64),
    staging-style: (string-ascii 32),
    furniture-items: uint,
    render-quality: (string-ascii 16),
    staging-date: uint
  }
)

(define-map digital-renders
  { render-id: uint }
  {
    room-id: uint,
    image-format: (string-ascii 16),
    resolution: (string-ascii 16),
    render-quality: uint,
    file-size: uint,
    created-at: uint
  }
)

(define-map marketing-campaigns
  { campaign-id: uint }
  {
    property-id: uint,
    campaign-name: (string-ascii 64),
    renders-included: uint,
    distribution-channels: (string-ascii 128),
    campaign-start: uint,
    active: bool
  }
)

(define-data-var next-property-id uint u0)
(define-data-var next-room-id uint u0)
(define-data-var next-render-id uint u0)
(define-data-var next-campaign-id uint u0)
(define-data-var total-renders-created uint u0)

(define-public (register-property (address (string-ascii 128)) (prop-type (string-ascii 32)) (sqft uint) (rooms uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-OWNER)
    
    (let ((property-id (var-get next-property-id)))
      (map-set properties
        { property-id: property-id }
        {
          address: address,
          property-type: prop-type,
          square-footage: sqft,
          room-count: rooms,
          registration-date: burn-block-height,
          active: true
        }
      )
      (var-set next-property-id (+ property-id u1))
      (ok property-id)
    )
  )
)

(define-public (stage-room (property-id uint) (room-name (string-ascii 64)) (style (string-ascii 32)) (items uint) (quality (string-ascii 16)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-OWNER)
    (asserts! (is-some (map-get? properties { property-id: property-id })) ERR-NOT-FOUND)
    
    (let ((room-id (var-get next-room-id)))
      (map-set staged-rooms
        { room-id: room-id }
        {
          property-id: property-id,
          room-name: room-name,
          staging-style: style,
          furniture-items: items,
          render-quality: quality,
          staging-date: burn-block-height
        }
      )
      (var-set next-room-id (+ room-id u1))
      (ok room-id)
    )
  )
)

(define-public (create-digital-render (room-id uint) (format (string-ascii 16)) (resolution (string-ascii 16)) (qual-score uint) (size uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-OWNER)
    (asserts! (is-some (map-get? staged-rooms { room-id: room-id })) ERR-NOT-FOUND)
    (asserts! (<= qual-score u100) ERR-INVALID-STAGING)
    
    (let ((render-id (var-get next-render-id)))
      (map-set digital-renders
        { render-id: render-id }
        {
          room-id: room-id,
          image-format: format,
          resolution: resolution,
          render-quality: qual-score,
          file-size: size,
          created-at: burn-block-height
        }
      )
      (var-set next-render-id (+ render-id u1))
      (var-set total-renders-created (+ (var-get total-renders-created) u1))
      (ok render-id)
    )
  )
)

(define-public (launch-marketing-campaign (property-id uint) (campaign-name (string-ascii 64)) (renders uint) (channels (string-ascii 128)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-OWNER)
    (asserts! (is-some (map-get? properties { property-id: property-id })) ERR-NOT-FOUND)
    
    (let ((campaign-id (var-get next-campaign-id)))
      (map-set marketing-campaigns
        { campaign-id: campaign-id }
        {
          property-id: property-id,
          campaign-name: campaign-name,
          renders-included: renders,
          distribution-channels: channels,
          campaign-start: burn-block-height,
          active: true
        }
      )
      (var-set next-campaign-id (+ campaign-id u1))
      (ok campaign-id)
    )
  )
)

(define-read-only (get-property (property-id uint))
  (map-get? properties { property-id: property-id })
)

(define-read-only (get-staged-room (room-id uint))
  (map-get? staged-rooms { room-id: room-id })
)

(define-read-only (get-digital-render (render-id uint))
  (map-get? digital-renders { render-id: render-id })
)

(define-read-only (get-campaign (campaign-id uint))
  (map-get? marketing-campaigns { campaign-id: campaign-id })
)

(define-read-only (get-total-renders)
  (var-get total-renders-created)
)

