(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u401))
(define-constant ERR_INVALID_AMOUNT (err u402))
(define-constant ERR_INSUFFICIENT_BALANCE (err u403))
(define-constant ERR_INVALID_QUOTA (err u404))
(define-constant ERR_QUOTA_EXCEEDED (err u405))
(define-constant ERR_INVALID_ENTITY (err u406))
(define-constant ERR_ALREADY_EXISTS (err u407))

(define-fungible-token plastic-credit)

(define-data-var total-plastic-credits uint u0)
(define-data-var next-usage-id uint u1)
(define-data-var next-quota-id uint u1)

(define-map water-usage-logs 
  uint
  {
    entity: principal,
    amount: uint,
    usage-type: (string-ascii 20),
    timestamp: uint,
    location: (string-ascii 50),
    verified: bool
  }
)

(define-map entity-registrations
  principal
  {
    name: (string-ascii 100),
    entity-type: (string-ascii 20),
    location: (string-ascii 50),
    registered-at: uint,
    active: bool
  }
)

(define-map fishing-quotas
  uint
  {
    entity: principal,
    species: (string-ascii 30),
    allocated-quota: uint,
    used-quota: uint,
    season-start: uint,
    season-end: uint,
    active: bool
  }
)

(define-map entity-total-water-usage
  principal
  uint
)

(define-map entity-plastic-credits
  principal
  uint
)

(define-read-only (get-contract-owner)
  CONTRACT_OWNER
)

(define-read-only (get-total-plastic-credits)
  (var-get total-plastic-credits)
)

(define-read-only (get-entity-registration (entity principal))
  (map-get? entity-registrations entity)
)

(define-read-only (get-water-usage-log (usage-id uint))
  (map-get? water-usage-logs usage-id)
)

(define-read-only (get-fishing-quota (quota-id uint))
  (map-get? fishing-quotas quota-id)
)

(define-read-only (get-entity-water-usage (entity principal))
  (default-to u0 (map-get? entity-total-water-usage entity))
)

(define-read-only (get-entity-plastic-credits (entity principal))
  (default-to u0 (map-get? entity-plastic-credits entity))
)

(define-read-only (get-plastic-credit-balance (entity principal))
  (ft-get-balance plastic-credit entity)
)

(define-public (register-entity (name (string-ascii 100)) (entity-type (string-ascii 20)) (location (string-ascii 50)))
  (let
    (
      (entity tx-sender)
      (current-time stx-liquid-supply)
    )
    (asserts! (is-none (map-get? entity-registrations entity)) ERR_ALREADY_EXISTS)
    (asserts! (> (len name) u0) ERR_INVALID_ENTITY)
    (asserts! (> (len entity-type) u0) ERR_INVALID_ENTITY)
    
    (map-set entity-registrations entity
      {
        name: name,
        entity-type: entity-type,
        location: location,
        registered-at: current-time,
        active: true
      }
    )
    (ok true)
  )
)

(define-public (log-water-usage (amount uint) (usage-type (string-ascii 20)) (location (string-ascii 50)))
  (let
    (
      (entity tx-sender)
      (usage-id (var-get next-usage-id))
      (current-time stx-liquid-supply)
      (current-usage (get-entity-water-usage entity))
    )
    (asserts! (is-some (map-get? entity-registrations entity)) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (> (len usage-type) u0) ERR_INVALID_ENTITY)
    
    (map-set water-usage-logs usage-id
      {
        entity: entity,
        amount: amount,
        usage-type: usage-type,
        timestamp: current-time,
        location: location,
        verified: false
      }
    )
    
    (map-set entity-total-water-usage entity (+ current-usage amount))
    (var-set next-usage-id (+ usage-id u1))
    (ok usage-id)
  )
)

(define-public (verify-water-usage (usage-id uint))
  (let
    (
      (usage-log (unwrap! (map-get? water-usage-logs usage-id) ERR_INVALID_ENTITY))
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get verified usage-log) false) ERR_INVALID_ENTITY)
    
    (map-set water-usage-logs usage-id
      (merge usage-log {verified: true})
    )
    (ok true)
  )
)

(define-public (mint-plastic-credits (recipient principal) (amount uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (is-some (map-get? entity-registrations recipient)) ERR_INVALID_ENTITY)
    
    (try! (ft-mint? plastic-credit amount recipient))
    (var-set total-plastic-credits (+ (var-get total-plastic-credits) amount))
    
    (let
      (
        (current-credits (get-entity-plastic-credits recipient))
      )
      (map-set entity-plastic-credits recipient (+ current-credits amount))
    )
    (ok true)
  )
)

(define-public (transfer-plastic-credits (amount uint) (recipient principal))
  (let
    (
      (sender tx-sender)
    )
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (is-some (map-get? entity-registrations recipient)) ERR_INVALID_ENTITY)
    (asserts! (>= (ft-get-balance plastic-credit sender) amount) ERR_INSUFFICIENT_BALANCE)
    
    (try! (ft-transfer? plastic-credit amount sender recipient))
    
    (let
      (
        (sender-credits (get-entity-plastic-credits sender))
        (recipient-credits (get-entity-plastic-credits recipient))
      )
      (map-set entity-plastic-credits sender (- sender-credits amount))
      (map-set entity-plastic-credits recipient (+ recipient-credits amount))
    )
    (ok true)
  )
)

(define-public (create-fishing-quota (entity principal) (species (string-ascii 30)) (allocated-quota uint) (season-start uint) (season-end uint))
  (let
    (
      (quota-id (var-get next-quota-id))
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-some (map-get? entity-registrations entity)) ERR_INVALID_ENTITY)
    (asserts! (> allocated-quota u0) ERR_INVALID_QUOTA)
    (asserts! (> season-end season-start) ERR_INVALID_QUOTA)
    (asserts! (> (len species) u0) ERR_INVALID_QUOTA)
    
    (map-set fishing-quotas quota-id
      {
        entity: entity,
        species: species,
        allocated-quota: allocated-quota,
        used-quota: u0,
        season-start: season-start,
        season-end: season-end,
        active: true
      }
    )
    
    (var-set next-quota-id (+ quota-id u1))
    (ok quota-id)
  )
)

(define-public (use-fishing-quota (quota-id uint) (amount uint))
  (let
    (
      (quota (unwrap! (map-get? fishing-quotas quota-id) ERR_INVALID_QUOTA))
      (current-time stx-liquid-supply)
    )
    (asserts! (is-eq tx-sender (get entity quota)) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (is-eq (get active quota) true) ERR_INVALID_QUOTA)
    (asserts! (>= current-time (get season-start quota)) ERR_INVALID_QUOTA)
    (asserts! (<= current-time (get season-end quota)) ERR_INVALID_QUOTA)
    (asserts! (<= (+ (get used-quota quota) amount) (get allocated-quota quota)) ERR_QUOTA_EXCEEDED)
    
    (map-set fishing-quotas quota-id
      (merge quota {used-quota: (+ (get used-quota quota) amount)})
    )
    (ok true)
  )
)

(define-public (deactivate-fishing-quota (quota-id uint))
  (let
    (
      (quota (unwrap! (map-get? fishing-quotas quota-id) ERR_INVALID_QUOTA))
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get active quota) true) ERR_INVALID_QUOTA)
    
    (map-set fishing-quotas quota-id
      (merge quota {active: false})
    )
    (ok true)
  )
)

(define-public (burn-plastic-credits (amount uint))
  (let
    (
      (sender tx-sender)
      (current-credits (get-entity-plastic-credits sender))
    )
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (>= (ft-get-balance plastic-credit sender) amount) ERR_INSUFFICIENT_BALANCE)
    
    (try! (ft-burn? plastic-credit amount sender))
    (var-set total-plastic-credits (- (var-get total-plastic-credits) amount))
    (map-set entity-plastic-credits sender (- current-credits amount))
    (ok true)
  )
)

(define-read-only (get-quota-utilization (quota-id uint))
  (match (map-get? fishing-quotas quota-id)
    quota (ok {
      used: (get used-quota quota),
      allocated: (get allocated-quota quota),
      utilization-percent: (/ (* (get used-quota quota) u100) (get allocated-quota quota))
    })
    ERR_INVALID_QUOTA
  )
)

(define-read-only (get-entity-active-quotas (entity principal))
  (let
    (
      (quota-ids (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10))
      (current-time stx-liquid-supply)
    )
    (filter is-entity-active-quota quota-ids)
  )
)

(define-private (is-entity-active-quota (quota-id uint))
  (match (map-get? fishing-quotas quota-id)
    quota (and 
      (is-eq (get entity quota) tx-sender)
      (is-eq (get active quota) true)
      (let ((current-time stx-liquid-supply))
        (and 
          (>= current-time (get season-start quota))
          (<= current-time (get season-end quota))
        )
      )
    )
    false
  )
)

(define-public (update-entity-status (entity principal) (active bool))
  (let
    (
      (registration (unwrap! (map-get? entity-registrations entity) ERR_INVALID_ENTITY))
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    (map-set entity-registrations entity
      (merge registration {active: active})
    )
    (ok true)
  )
)

(define-read-only (get-water-usage-stats (entity principal))
  (ok {
    total-usage: (get-entity-water-usage entity),
    plastic-credits: (get-entity-plastic-credits entity),
    plastic-credit-balance: (ft-get-balance plastic-credit entity)
  })
)

(define-constant ERR_INVALID_LISTING (err u408))

(define-map quota-marketplace
  uint
  {
    seller: principal,
    price: uint,
    listed-at: uint,
    active: bool
  }
)

(define-read-only (get-marketplace-listing (quota-id uint))
  (map-get? quota-marketplace quota-id)
)

(define-public (list-quota-for-sale (quota-id uint) (price uint))
  (let
    (
      (quota (unwrap! (map-get? fishing-quotas quota-id) ERR_INVALID_QUOTA))
      (current-time stx-liquid-supply)
    )
    (asserts! (is-eq tx-sender (get entity quota)) ERR_UNAUTHORIZED)
    (asserts! (> price u0) ERR_INVALID_AMOUNT)
    (asserts! (is-eq (get active quota) true) ERR_INVALID_QUOTA)
    (asserts! (is-none (map-get? quota-marketplace quota-id)) ERR_ALREADY_EXISTS)
    (map-set quota-marketplace quota-id
      {
        seller: tx-sender,
        price: price,
        listed-at: current-time,
        active: true
      }
    )
    (ok true)
  )
)

(define-public (buy-quota (quota-id uint))
  (let
    (
      (listing (unwrap! (map-get? quota-marketplace quota-id) ERR_INVALID_LISTING))
      (quota (unwrap! (map-get? fishing-quotas quota-id) ERR_INVALID_QUOTA))
      (buyer tx-sender)
      (price (get price listing))
      (seller (get seller listing))
    )
    (asserts! (is-eq (get active listing) true) ERR_INVALID_LISTING)
    (asserts! (not (is-eq buyer seller)) ERR_UNAUTHORIZED)
    (asserts! (>= (ft-get-balance plastic-credit buyer) price) ERR_INSUFFICIENT_BALANCE)
    (asserts! (is-some (map-get? entity-registrations buyer)) ERR_INVALID_ENTITY)
    (try! (ft-transfer? plastic-credit price buyer seller))
    (map-set fishing-quotas quota-id
      (merge quota {entity: buyer})
    )
    (map-set quota-marketplace quota-id
      (merge listing {active: false})
    )
    (ok true)
  )
)

(define-public (cancel-quota-listing (quota-id uint))
  (let
    (
      (listing (unwrap! (map-get? quota-marketplace quota-id) ERR_INVALID_LISTING))
    )
    (asserts! (is-eq tx-sender (get seller listing)) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get active listing) true) ERR_INVALID_LISTING)
    (map-set quota-marketplace quota-id
      (merge listing {active: false})
    )
    (ok true)
  )
)

(define-constant ERR_INVALID_STAKE (err u409))
(define-constant ERR_STAKE_NOT_FOUND (err u410))
(define-constant ERR_INSUFFICIENT_STAKE_TIME (err u411))
(define-constant ERR_USAGE_LIMIT_EXCEEDED (err u412))
(define-constant ERR_INVALID_LIMIT (err u413))
(define-constant ERR_INVALID_COLLECTION (err u414))
(define-constant ERR_COLLECTION_ALREADY_VERIFIED (err u415))

(define-data-var staking-reward-rate uint u5)
(define-data-var next-stake-id uint u1)
(define-data-var next-limit-id uint u1)
(define-data-var next-collection-id uint u1)

(define-map plastic-credit-stakes
  uint
  {
    staker: principal,
    amount: uint,
    staked-at: uint,
    duration: uint,
    claimed: bool
  }
)

(define-map water-usage-limits
  uint
  {
    entity: principal,
    limit-amount: uint,
    period-start: uint,
    period-end: uint,
    active: bool
  }
)

(define-map plastic-collection-reports
  uint
  {
    entity: principal,
    amount: uint,
    location: (string-ascii 50),
    reported-at: uint,
    verified: bool,
    reward-amount: uint
  }
)

(define-read-only (get-staking-reward-rate)
  (var-get staking-reward-rate)
)

(define-read-only (get-stake-info (stake-id uint))
  (map-get? plastic-credit-stakes stake-id)
)

(define-read-only (get-water-usage-limit (limit-id uint))
  (map-get? water-usage-limits limit-id)
)

(define-read-only (get-plastic-collection-report (collection-id uint))
  (map-get? plastic-collection-reports collection-id)
)

(define-public (stake-plastic-credits (amount uint) (duration uint))
  (let
    (
      (staker tx-sender)
      (stake-id (var-get next-stake-id))
      (current-time stx-liquid-supply)
    )
    (asserts! (is-some (map-get? entity-registrations staker)) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (>= duration u86400) ERR_INVALID_STAKE)
    (asserts! (>= (ft-get-balance plastic-credit staker) amount) ERR_INSUFFICIENT_BALANCE)
    (try! (ft-transfer? plastic-credit amount staker (as-contract tx-sender)))
    (map-set plastic-credit-stakes stake-id
      {
        staker: staker,
        amount: amount,
        staked-at: current-time,
        duration: duration,
        claimed: false
      }
    )
    (var-set next-stake-id (+ stake-id u1))
    (ok stake-id)
  )
)

(define-public (unstake-plastic-credits (stake-id uint))
  (let
    (
      (stake (unwrap! (map-get? plastic-credit-stakes stake-id) ERR_STAKE_NOT_FOUND))
      (staker tx-sender)
      (current-time stx-liquid-supply)
      (stake-end (+ (get staked-at stake) (get duration stake)))
    )
    (asserts! (is-eq staker (get staker stake)) ERR_UNAUTHORIZED)
    (asserts! (>= current-time stake-end) ERR_INSUFFICIENT_STAKE_TIME)
    (asserts! (is-eq (get claimed stake) false) ERR_INVALID_STAKE)
    (try! (as-contract (ft-transfer? plastic-credit (get amount stake) tx-sender staker)))
    (map-set plastic-credit-stakes stake-id
      (merge stake {claimed: true})
    )
    (ok true)
  )
)

(define-public (claim-staking-rewards (stake-id uint))
  (let
    (
      (stake (unwrap! (map-get? plastic-credit-stakes stake-id) ERR_STAKE_NOT_FOUND))
      (staker tx-sender)
      (current-time stx-liquid-supply)
      (stake-end (+ (get staked-at stake) (get duration stake)))
      (reward-amount (/ (* (get amount stake) (var-get staking-reward-rate) (get duration stake)) u31536000))
    )
    (asserts! (is-eq staker (get staker stake)) ERR_UNAUTHORIZED)
    (asserts! (>= current-time stake-end) ERR_INSUFFICIENT_STAKE_TIME)
    (asserts! (is-eq (get claimed stake) false) ERR_INVALID_STAKE)
    (try! (ft-mint? plastic-credit reward-amount staker))
    (var-set total-plastic-credits (+ (var-get total-plastic-credits) reward-amount))
    (let
      (
        (current-credits (get-entity-plastic-credits staker))
      )
      (map-set entity-plastic-credits staker (+ current-credits reward-amount))
    )
    (map-set plastic-credit-stakes stake-id
      (merge stake {claimed: true})
    )
    (ok reward-amount)
  )
)

(define-public (set-water-usage-limit (entity principal) (limit-amount uint) (period-start uint) (period-end uint))
  (let
    (
      (limit-id (var-get next-limit-id))
      (current-time stx-liquid-supply)
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-some (map-get? entity-registrations entity)) ERR_INVALID_ENTITY)
    (asserts! (> limit-amount u0) ERR_INVALID_LIMIT)
    (asserts! (> period-end period-start) ERR_INVALID_LIMIT)
    (asserts! (>= period-start current-time) ERR_INVALID_LIMIT)
    (map-set water-usage-limits limit-id
      {
        entity: entity,
        limit-amount: limit-amount,
        period-start: period-start,
        period-end: period-end,
        active: true
      }
    )
    (var-set next-limit-id (+ limit-id u1))
    (ok limit-id)
  )
)

(define-public (check-and-log-water-usage (amount uint) (usage-type (string-ascii 20)) (location (string-ascii 50)))
  (let
    (
      (entity tx-sender)
      (usage-id (var-get next-usage-id))
      (current-time stx-liquid-supply)
      (current-usage (get-entity-water-usage entity))
      (limit-id (find-entity-limit entity current-time))
      (limit (unwrap! (map-get? water-usage-limits limit-id) ERR_INVALID_LIMIT))
      (period-usage-state (get-period-usage entity (get period-start limit) (get period-end limit)))
      (period-usage (get accumulator period-usage-state))
    )
    (asserts! (is-some (map-get? entity-registrations entity)) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (> (len usage-type) u0) ERR_INVALID_ENTITY)
    (asserts! (> limit-id u0) ERR_INVALID_LIMIT)
    (asserts! (is-eq (get active limit) true) ERR_INVALID_LIMIT)
    (asserts! (>= current-time (get period-start limit)) ERR_INVALID_LIMIT)
    (asserts! (<= current-time (get period-end limit)) ERR_INVALID_LIMIT)
    (asserts! (<= (+ period-usage amount) (get limit-amount limit)) ERR_USAGE_LIMIT_EXCEEDED)
    (map-set water-usage-logs usage-id
      {
        entity: entity,
        amount: amount,
        usage-type: usage-type,
        timestamp: current-time,
        location: location,
        verified: false
      }
    )
    (map-set entity-total-water-usage entity (+ current-usage amount))
    (var-set next-usage-id (+ usage-id u1))
    (ok usage-id)
  )
)

(define-private (find-entity-limit (entity principal) (current-time uint))
  (let
    (
      (limit-ids (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10))
    )
    (fold find-active-limit limit-ids u0)
  )
)

(define-private (find-active-limit (limit-id uint) (accumulator uint))
  (if (> accumulator u0)
    accumulator
    (if (is-entity-limit-active limit-id)
      limit-id
      accumulator
    )
  )
)

(define-private (is-entity-limit-active (limit-id uint))
  (match (map-get? water-usage-limits limit-id)
    limit (and
      (is-eq (get entity limit) tx-sender)
      (is-eq (get active limit) true)
      (let ((current-time stx-liquid-supply))
        (and
          (>= current-time (get period-start limit))
          (<= current-time (get period-end limit))
        )
      )
    )
    false
  )
)

(define-private (get-period-usage (entity principal) (start-time uint) (end-time uint))
  (let
    (
      (usage-ids (list u1 u2 u3 u4 u5 u6 u7 u8 u9 u10))
    )
    (fold accumulate-period-usage usage-ids {accumulator: u0, entity: entity, start-time: start-time, end-time: end-time})
  )
)

(define-private (accumulate-period-usage (usage-id uint) (state {accumulator: uint, entity: principal, start-time: uint, end-time: uint}))
  (match (map-get? water-usage-logs usage-id)
    usage-log (if (and
      (is-eq (get entity usage-log) (get entity state))
      (>= (get timestamp usage-log) (get start-time state))
      (<= (get timestamp usage-log) (get end-time state))
    )
      {accumulator: (+ (get accumulator state) (get amount usage-log)), entity: (get entity state), start-time: (get start-time state), end-time: (get end-time state)}
      state
    )
    state
  )
)

(define-public (deactivate-water-usage-limit (limit-id uint))
  (let
    (
      (limit (unwrap! (map-get? water-usage-limits limit-id) ERR_INVALID_LIMIT))
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get active limit) true) ERR_INVALID_LIMIT)
    (map-set water-usage-limits limit-id
      (merge limit {active: false})
    )
    (ok true)
  )
)

(define-public (report-plastic-collection (amount uint) (location (string-ascii 50)))
  (let
    (
      (entity tx-sender)
      (collection-id (var-get next-collection-id))
      (current-time stx-liquid-supply)
    )
    (asserts! (is-some (map-get? entity-registrations entity)) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_COLLECTION)
    (asserts! (> (len location) u0) ERR_INVALID_COLLECTION)
    (map-set plastic-collection-reports collection-id
      {
        entity: entity,
        amount: amount,
        location: location,
        reported-at: current-time,
        verified: false,
        reward-amount: u0
      }
    )
    (var-set next-collection-id (+ collection-id u1))
    (ok collection-id)
  )
)

(define-public (verify-plastic-collection (collection-id uint) (reward-amount uint))
  (let
    (
      (report (unwrap! (map-get? plastic-collection-reports collection-id) ERR_INVALID_COLLECTION))
      (entity (get entity report))
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get verified report) false) ERR_COLLECTION_ALREADY_VERIFIED)
    (asserts! (> reward-amount u0) ERR_INVALID_AMOUNT)
    (try! (ft-mint? plastic-credit reward-amount entity))
    (var-set total-plastic-credits (+ (var-get total-plastic-credits) reward-amount))
    (let
      (
        (current-credits (get-entity-plastic-credits entity))
      )
      (map-set entity-plastic-credits entity (+ current-credits reward-amount))
    )
    (map-set plastic-collection-reports collection-id
      (merge report {verified: true, reward-amount: reward-amount})
    )
    (ok true)
  )
)
