;; Gender Equity DAO - Blockchain fund for gender equality initiatives
;; This contract manages proposals, voting, and funding for gender equality projects

;; Constants
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INSUFFICIENT_BALANCE (err u101))
(define-constant ERR_PROPOSAL_NOT_FOUND (err u102))
(define-constant ERR_ALREADY_VOTED (err u103))
(define-constant ERR_VOTING_ENDED (err u104))
(define-constant ERR_VOTING_NOT_ENDED (err u105))
(define-constant ERR_INSUFFICIENT_THRESHOLD (err u106))
(define-constant ERR_ALREADY_EXECUTED (err u107))
(define-constant ERR_INVALID_AMOUNT (err u108))
(define-constant ERR_NOT_MEMBER (err u109))

(define-constant CONTRACT_DEPLOYER tx-sender)
(define-constant VOTING_PERIOD u144) ;; blocks (~24 hours)
(define-constant QUORUM_THRESHOLD u51) ;; 51% participation required
(define-constant APPROVAL_THRESHOLD u60) ;; 60% approval required
(define-constant MIN_PROPOSAL_DEPOSIT u1000000) ;; 1 STX minimum
(define-constant MAX_FUNDING_AMOUNT u100000000) ;; 100 STX maximum per proposal

;; Data Variables
(define-data-var next-proposal-id uint u1)
(define-data-var total-members uint u1)
(define-data-var treasury-balance uint u0)
(define-data-var contract-active bool true)

;; Data Maps
(define-map members principal bool)
(define-map member-voting-power principal uint)
(define-map proposals uint {
    id: uint,
    proposer: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    recipient: principal,
    amount: uint,
    created-at: uint,
    voting-ends-at: uint,
    yes-votes: uint,
    no-votes: uint,
    total-votes: uint,
    executed: bool,
    cancelled: bool,
    category: (string-ascii 50)
})

(define-map votes {proposal-id: uint, voter: principal} {
    vote: bool,
    voting-power: uint,
    timestamp: uint
})

(define-map proposal-deposits uint {depositor: principal, amount: uint})
(define-map member-contributions principal uint)
(define-map funding-history uint {
    recipient: principal,
    amount: uint,
    purpose: (string-ascii 200),
    timestamp: uint
})

;; Initialize deployer as first member
(map-set members CONTRACT_DEPLOYER true)
(map-set member-voting-power CONTRACT_DEPLOYER u100)

;; Private Functions
(define-private (is-member (user principal))
    (default-to false (map-get? members user))
)

(define-private (get-voting-power (user principal))
    (default-to u0 (map-get? member-voting-power user))
)

(define-private (calculate-percentage (numerator uint) (denominator uint))
    (if (> denominator u0)
        (/ (* numerator u100) denominator)
        u0
    )
)

(define-private (is-valid-proposal-data (title (string-ascii 100)) (description (string-ascii 500)) (amount uint) (category (string-ascii 50)))
    (and
        (> (len title) u0)
        (> (len description) u0)
        (> amount u0)
        (<= amount MAX_FUNDING_AMOUNT)
        (> (len category) u0)
    )
)

(define-private (update-treasury-balance (amount uint) (operation (string-ascii 10)))
    (let ((current-balance (var-get treasury-balance)))
        (if (is-eq operation "add")
            (var-set treasury-balance (+ current-balance amount))
            (if (>= current-balance amount)
                (var-set treasury-balance (- current-balance amount))
                false
            )
        )
    )
)

;; Member Management Functions
(define-public (join-dao)
    (let ((caller tx-sender))
        (if (is-member caller)
            (err u200) ;; Already a member
            (begin
                (map-set members caller true)
                (map-set member-voting-power caller u50) ;; New members start with 50 voting power
                (var-set total-members (+ (var-get total-members) u1))
                (ok true)
            )
        )
    )
)

(define-public (contribute-to-treasury (amount uint))
    (let ((caller tx-sender))
        (if (and (is-member caller) (> amount u0))
            (begin
                (try! (stx-transfer? amount caller (as-contract tx-sender)))
                (update-treasury-balance amount "add")
                (map-set member-contributions caller 
                    (+ (default-to u0 (map-get? member-contributions caller)) amount)
                )
                ;; Increase voting power based on contribution
                (let ((current-power (get-voting-power caller))
                      (bonus-power (/ amount u1000000))) ;; 1 power per STX
                    (map-set member-voting-power caller (+ current-power bonus-power))
                )
                (ok amount)
            )
            ERR_NOT_MEMBER
        )
    )
)

;; Proposal Management Functions
(define-public (create-proposal 
    (title (string-ascii 100))
    (description (string-ascii 500))
    (recipient principal)
    (amount uint)
    (category (string-ascii 50))
)
    (let 
        (
            (caller tx-sender)
            (proposal-id (var-get next-proposal-id))
            (current-block stacks-block-height)
            (voting-end (+ current-block VOTING_PERIOD))
        )
        (if (and 
                (var-get contract-active)
                (is-member caller)
                (is-valid-proposal-data title description amount category)
                (<= amount (var-get treasury-balance))
            )
            (begin
                ;; Collect proposal deposit
                (try! (stx-transfer? MIN_PROPOSAL_DEPOSIT caller (as-contract tx-sender)))
                (map-set proposal-deposits proposal-id {depositor: caller, amount: MIN_PROPOSAL_DEPOSIT})
                
                ;; Create proposal
                (map-set proposals proposal-id {
                    id: proposal-id,
                    proposer: caller,
                    title: title,
                    description: description,
                    recipient: recipient,
                    amount: amount,
                    created-at: current-block,
                    voting-ends-at: voting-end,
                    yes-votes: u0,
                    no-votes: u0,
                    total-votes: u0,
                    executed: false,
                    cancelled: false,
                    category: category
                })
                
                (var-set next-proposal-id (+ proposal-id u1))
                (ok proposal-id)
            )
            ERR_UNAUTHORIZED
        )
    )
)

(define-public (vote-on-proposal (proposal-id uint) (vote-yes bool))
    (let 
        (
            (caller tx-sender)
            (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
            (voter-power (get-voting-power caller))
            (vote-key {proposal-id: proposal-id, voter: caller})
        )
        (if (and 
                (is-member caller)
                (< stacks-block-height (get voting-ends-at proposal))
                (is-none (map-get? votes vote-key))
                (not (get executed proposal))
                (not (get cancelled proposal))
                (> voter-power u0)
            )
            (begin
                ;; Record vote
                (map-set votes vote-key {
                    vote: vote-yes,
                    voting-power: voter-power,
                    timestamp: stacks-block-height
                })
                
                ;; Update proposal vote counts
                (let 
                    (
                        (current-yes (get yes-votes proposal))
                        (current-no (get no-votes proposal))
                        (current-total (get total-votes proposal))
                    )
                    (map-set proposals proposal-id 
                        (merge proposal {
                            yes-votes: (if vote-yes (+ current-yes voter-power) current-yes),
                            no-votes: (if vote-yes current-no (+ current-no voter-power)),
                            total-votes: (+ current-total voter-power)
                        })
                    )
                )
                (ok true)
            )
            (if (not (is-member caller))
                ERR_NOT_MEMBER
                (if (>= stacks-block-height (get voting-ends-at proposal))
                    ERR_VOTING_ENDED
                    ERR_ALREADY_VOTED
                )
            )
        )
    )
)

(define-public (execute-proposal (proposal-id uint))
    (let 
        (
            (proposal (unwrap! (map-get? proposals proposal-id) ERR_PROPOSAL_NOT_FOUND))
            (total-voting-power (* (var-get total-members) u75)) ;; Estimate total power
            (participation-rate (calculate-percentage (get total-votes proposal) total-voting-power))
            (approval-rate (calculate-percentage (get yes-votes proposal) (get total-votes proposal)))
        )
        (if (and 
                (>= stacks-block-height (get voting-ends-at proposal))
                (not (get executed proposal))
                (not (get cancelled proposal))
                (>= participation-rate QUORUM_THRESHOLD)
                (>= approval-rate APPROVAL_THRESHOLD)
            )
            (begin
                ;; Execute funding
                (try! (as-contract (stx-transfer? (get amount proposal) tx-sender (get recipient proposal))))
                (update-treasury-balance (get amount proposal) "subtract")
                
                ;; Mark as executed
                (map-set proposals proposal-id (merge proposal {executed: true}))
                
                ;; Record funding history
                (map-set funding-history proposal-id {
                    recipient: (get recipient proposal),
                    amount: (get amount proposal),
                    purpose: (get title proposal),
                    timestamp: stacks-block-height
                })
                
                ;; Return deposit to proposer
                (let ((deposit-info (unwrap! (map-get? proposal-deposits proposal-id) ERR_PROPOSAL_NOT_FOUND)))
                    (try! (as-contract (stx-transfer? (get amount deposit-info) tx-sender (get depositor deposit-info))))
                )
                
                (ok (get amount proposal))
            )
            ERR_INSUFFICIENT_THRESHOLD
        )
    )
)

;; Read-only functions
(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

(define-read-only (get-vote (proposal-id uint) (voter principal))
    (map-get? votes {proposal-id: proposal-id, voter: voter})
)

(define-read-only (get-member-info (member principal))
    {
        is-member: (is-member member),
        voting-power: (get-voting-power member),
        total-contributions: (default-to u0 (map-get? member-contributions member))
    }
)

(define-read-only (get-dao-stats)
    {
        total-members: (var-get total-members),
        treasury-balance: (var-get treasury-balance),
        next-proposal-id: (var-get next-proposal-id),
        contract-active: (var-get contract-active)
    }
)

(define-read-only (get-proposal-status (proposal-id uint))
    (match (map-get? proposals proposal-id)
        proposal 
        (some {
            voting-active: (< stacks-block-height (get voting-ends-at proposal)),
            can-execute: (and 
                (>= stacks-block-height (get voting-ends-at proposal))
                (not (get executed proposal))
            ),
            participation-rate: (calculate-percentage 
                (get total-votes proposal) 
                (* (var-get total-members) u75)
            ),
            approval-rate: (calculate-percentage 
                (get yes-votes proposal) 
                (get total-votes proposal)
            )
        })
        none
    )
)

(define-read-only (get-funding-history (funding-id uint))
    (map-get? funding-history funding-id)
)

;; Emergency functions (only deployer)
(define-public (emergency-pause)
    (if (is-eq tx-sender CONTRACT_DEPLOYER)
        (begin
            (var-set contract-active false)
            (ok true)
        )
        ERR_UNAUTHORIZED
    )
)

(define-public (emergency-unpause)
    (if (is-eq tx-sender CONTRACT_DEPLOYER)
        (begin
            (var-set contract-active true)
            (ok true)
        )
        ERR_UNAUTHORIZED
    )
)
