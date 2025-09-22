;; Campus Link - University Asset Tokenization with Student Governance
;; A smart contract for tokenizing university assets with student-driven governance

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-ALREADY-EXISTS (err u101))
(define-constant ERR-NOT-FOUND (err u102))
(define-constant ERR-INSUFFICIENT-BALANCE (err u103))
(define-constant ERR-INVALID-AMOUNT (err u104))
(define-constant ERR-VOTING-PERIOD-ENDED (err u105))
(define-constant ERR-ALREADY-VOTED (err u106))
(define-constant ERR-NOT-STUDENT (err u107))
(define-constant ERR-PROPOSAL-NOT-ACTIVE (err u108))

;; Contract owner (University)
(define-constant CONTRACT-OWNER tx-sender)

;; Asset token name and symbol
(define-fungible-token campus-token)

;; Data variables
(define-data-var total-assets uint u0)
(define-data-var next-proposal-id uint u1)

;; Data maps
(define-map students principal bool)
(define-map assets 
  uint 
  {
    name: (string-ascii 100),
    description: (string-ascii 300),
    value: uint,
    tokens-issued: uint,
    is-active: bool,
    created-by: principal
  })

(define-map student-balances 
  {student: principal, asset-id: uint} 
  uint)

(define-map proposals
  uint
  {
    title: (string-ascii 100),
    description: (string-ascii 300),
    proposer: principal,
    asset-id: uint,
    action-type: (string-ascii 20), ;; "create", "modify", "retire"
    votes-for: uint,
    votes-against: uint,
    voting-end-block: uint,
    is-executed: bool,
    created-at-block: uint
  })

(define-map votes
  {proposal-id: uint, voter: principal}
  {vote: bool, voted-at-block: uint})

;; Public functions

;; Register a student (only contract owner can do this)
(define-public (register-student (student principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map-set students student true))))

;; Register multiple students at once
(define-public (register-students (student-list (list 50 principal)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (ok (map register-single-student student-list))))

;; Create a new asset (only registered students can propose)
(define-public (propose-asset 
  (name (string-ascii 50))
  (description (string-ascii 200))
  (value uint)
  (tokens-to-issue uint))
  (let
    ((proposal-id (var-get next-proposal-id))
     (voting-period u144)) ;; approximately 24 hours in blocks
    (begin
      (asserts! (is-student tx-sender) ERR-NOT-STUDENT)
      (asserts! (> tokens-to-issue u0) ERR-INVALID-AMOUNT)
      
      ;; Create proposal
      (map-set proposals proposal-id
        {
          title: name,
          description: description,
          proposer: tx-sender,
          asset-id: u0, ;; Will be set when executed
          action-type: "create",
          votes-for: u0,
          votes-against: u0,
          voting-end-block: (+ stacks-block-height voting-period),
          is-executed: false,
          created-at-block: stacks-block-height
        })
      
      ;; Store asset details temporarily in a proposal-specific way
      (var-set next-proposal-id (+ proposal-id u1))
      
      (ok proposal-id))))

;; Vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
  (let
    ((proposal (unwrap! (map-get? proposals proposal-id) ERR-NOT-FOUND))
     (current-votes-for (get votes-for proposal))
     (current-votes-against (get votes-against proposal)))
    (begin
      (asserts! (is-student tx-sender) ERR-NOT-STUDENT)
      (asserts! (<= stacks-block-height (get voting-end-block proposal)) ERR-VOTING-PERIOD-ENDED)
      (asserts! (is-none (map-get? votes {proposal-id: proposal-id, voter: tx-sender})) ERR-ALREADY-VOTED)
      (asserts! (not (get is-executed proposal)) ERR-PROPOSAL-NOT-ACTIVE)
      
      ;; Record the vote
      (map-set votes 
        {proposal-id: proposal-id, voter: tx-sender}
        {vote: vote-for, voted-at-block: stacks-block-height})
      
      ;; Update vote counts
      (if vote-for
        (map-set proposals proposal-id
          (merge proposal {votes-for: (+ current-votes-for u1)}))
        (map-set proposals proposal-id
          (merge proposal {votes-against: (+ current-votes-against u1)})))
      
      (ok true))))

;; Execute a proposal after voting period
(define-public (execute-proposal (proposal-id uint) (tokens-to-issue uint))
  (let
    ((proposal (unwrap! (map-get? proposals proposal-id) ERR-NOT-FOUND))
     (asset-id (+ (var-get total-assets) u1)))
    (begin
      (asserts! (> stacks-block-height (get voting-end-block proposal)) ERR-VOTING-PERIOD-ENDED)
      (asserts! (not (get is-executed proposal)) ERR-PROPOSAL-NOT-ACTIVE)
      (asserts! (> (get votes-for proposal) (get votes-against proposal)) ERR-NOT-AUTHORIZED)
      (asserts! (is-eq (get action-type proposal) "create") ERR-NOT-AUTHORIZED)
      
      ;; Create the asset
      (map-set assets asset-id
        {
          name: (get title proposal),
          description: (get description proposal),
          value: u100000, ;; Default value, should be passed as parameter in real implementation
          tokens-issued: tokens-to-issue,
          is-active: true,
          created-by: (get proposer proposal)
        })
      
      ;; Mint tokens to the proposer
      (try! (ft-mint? campus-token tokens-to-issue (get proposer proposal)))
      
      ;; Update balances
      (map-set student-balances 
        {student: (get proposer proposal), asset-id: asset-id}
        tokens-to-issue)
      
      ;; Mark proposal as executed
      (map-set proposals proposal-id
        (merge proposal {is-executed: true, asset-id: asset-id}))
      
      ;; Update total assets count
      (var-set total-assets asset-id)
      
      (ok asset-id))))

;; Transfer tokens between students
(define-public (transfer-tokens (recipient principal) (asset-id uint) (amount uint))
  (let
    ((sender-balance (default-to u0 (map-get? student-balances {student: tx-sender, asset-id: asset-id})))
     (recipient-balance (default-to u0 (map-get? student-balances {student: recipient, asset-id: asset-id}))))
    (begin
      (asserts! (is-student tx-sender) ERR-NOT-STUDENT)
      (asserts! (is-student recipient) ERR-NOT-STUDENT)
      (asserts! (>= sender-balance amount) ERR-INSUFFICIENT-BALANCE)
      (asserts! (> amount u0) ERR-INVALID-AMOUNT)
      
      ;; Update balances
      (map-set student-balances {student: tx-sender, asset-id: asset-id} (- sender-balance amount))
      (map-set student-balances {student: recipient, asset-id: asset-id} (+ recipient-balance amount))
      
      ;; Transfer fungible tokens
      (try! (ft-transfer? campus-token amount tx-sender recipient))
      
      (ok true))))

;; Read-only functions

;; Check if address is a registered student
(define-read-only (is-student (student principal))
  (default-to false (map-get? students student)))

;; Get asset information
(define-read-only (get-asset (asset-id uint))
  (map-get? assets asset-id))

;; Get student balance for specific asset
(define-read-only (get-student-balance (student principal) (asset-id uint))
  (default-to u0 (map-get? student-balances {student: student, asset-id: asset-id})))

;; Get proposal information
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals proposal-id))

;; Get vote information
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes {proposal-id: proposal-id, voter: voter}))

;; Get total number of assets
(define-read-only (get-total-assets)
  (var-get total-assets))

;; Get next proposal ID
(define-read-only (get-next-proposal-id)
  (var-get next-proposal-id))

;; Get contract owner
(define-read-only (get-contract-owner)
  CONTRACT-OWNER)

;; Get total token supply
(define-read-only (get-total-supply)
  (ft-get-supply campus-token))

;; Get token balance
(define-read-only (get-balance (account principal))
  (ft-get-balance campus-token account))

;; Helper functions

;; Private function to register a single student (used in batch registration)
(define-private (register-single-student (student principal))
  (map-set students student true))

;; Get current block height (helper for testing)
(define-read-only (get-current-block)
  stacks-block-height)