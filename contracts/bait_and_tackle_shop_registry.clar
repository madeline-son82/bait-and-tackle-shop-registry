;; title: bait_and_tackle_shop_registry
;; version: 1.0.0
;; summary: Smart contract for Bait and Tackle Shop Registry

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u401)
(define-constant ERR-SHOP-EXISTS u409)
(define-constant ERR-INVALID-INPUT u400)

(define-data-var next-shop-id uint u1)
(define-data-var total-shops uint u0)

(define-map shops
  { shop-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    location: (string-ascii 200),
    phone: (string-ascii 20),
    active: bool,
    created-at: uint,
    license-expiry: uint
  }
)

(define-map shop-inventory
  { shop-id: uint, item-id: uint }
  {
    item-name: (string-ascii 100),
    quantity: uint,
    price: uint,
    last-updated: uint
  }
)

(define-map owner-shops
  { owner: principal }
  { shop-ids: (list 50 uint) }
)

(define-public (register-shop (name (string-ascii 100)) (location (string-ascii 200)) (phone (string-ascii 20)) (license-expiry uint))
  (let
    (
      (shop-id (var-get next-shop-id))
    )
    (map-set shops
      { shop-id: shop-id }
      {
        owner: tx-sender,
        name: name,
        location: location,
        phone: phone,
        active: true,
        created-at: burn-block-height,
        license-expiry: license-expiry
      }
    )
    (var-set next-shop-id (+ shop-id u1))
    (var-set total-shops (+ (var-get total-shops) u1))
    (ok shop-id)
  )
)

(define-public (update-shop (shop-id uint) (name (string-ascii 100)) (location (string-ascii 200)) (phone (string-ascii 20)))
  (let
    (
      (shop (map-get? shops { shop-id: shop-id }))
    )
    (match shop
      shop-data
      (if (is-eq (get owner shop-data) tx-sender)
        (begin
          (map-set shops
            { shop-id: shop-id }
            (merge shop-data { name: name, location: location, phone: phone })
          )
          (ok true)
        )
        (err ERR-UNAUTHORIZED)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (add-inventory (shop-id uint) (item-id uint) (item-name (string-ascii 100)) (quantity uint) (price uint))
  (let
    (
      (shop (map-get? shops { shop-id: shop-id }))
    )
    (match shop
      shop-data
      (if (is-eq (get owner shop-data) tx-sender)
        (begin
          (map-set shop-inventory
            { shop-id: shop-id, item-id: item-id }
            {
              item-name: item-name,
              quantity: quantity,
              price: price,
              last-updated: burn-block-height
            }
          )
          (ok true)
        )
        (err ERR-UNAUTHORIZED)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-public (deactivate-shop (shop-id uint))
  (let
    (
      (shop (map-get? shops { shop-id: shop-id }))
    )
    (match shop
      shop-data
      (if (is-eq (get owner shop-data) tx-sender)
        (begin
          (map-set shops
            { shop-id: shop-id }
            (merge shop-data { active: false })
          )
          (ok true)
        )
        (err ERR-UNAUTHORIZED)
      )
      (err ERR-NOT-FOUND)
    )
  )
)

(define-read-only (get-shop (shop-id uint))
  (map-get? shops { shop-id: shop-id })
)

(define-read-only (get-shop-inventory (shop-id uint) (item-id uint))
  (map-get? shop-inventory { shop-id: shop-id, item-id: item-id })
)

(define-read-only (get-total-shops)
  (ok (var-get total-shops))
)
