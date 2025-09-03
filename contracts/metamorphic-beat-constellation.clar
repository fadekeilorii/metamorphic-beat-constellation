;; Metamorphic Beat Constellation
;; 
;; Facilitates distributed management of harmonic frequency tokens
;; Enables registration of sonic signatures, delegation of ownership privileges, and assembly of curated harmonies
;; Implemented using Clarity for secure and verifiable acoustic asset handling

;; System response codes for validation failures
(define-constant SIGNAL-MALFORMED-DURATION (err u304))
(define-constant SIGNAL-UNAUTHORIZED-CALLER (err u305))
(define-constant SIGNAL-ACCESS-DENIED (err u306))
(define-constant SIGNAL-ELEVATED-RIGHTS-NEEDED (err u307))
(define-constant SIGNAL-PROTOCOL-VIOLATION (err u308))
(define-constant SIGNAL-TOKEN-NOT_FOUND (err u301))
(define-constant SIGNAL-TOKEN-ALREADY-EXISTS (err u302))
(define-constant SIGNAL-INVALID-IDENTIFIER (err u303))

;; System authority principal
(define-constant VAULT-SUPREME-AUTHORITY tx-sender)

;; Global state tracking variables
(define-data-var harmonic-token-counter uint u0)
(define-data-var resonance-cluster-counter uint u0)

;; Primary token registry mapping
(define-map harmonic-token-vault
    {token-hash: uint}
    {
        sonic-title: (string-ascii 64),
        frequency-architect: (string-ascii 32),
        ownership-principal: principal,
        temporal-duration: uint,
        genesis-block: uint,
        harmonic-classification: (string-ascii 32),
        signature-markers: (list 8 (string-ascii 24))
    }
)

;; Access control matrix
(define-map resonance-permissions
    {harmonic-hash: uint, receptor-principal: principal}
    {permission-active: bool}
)

;; User collection management
(define-map curator-sequence-tracker
    {sequence-curator: principal}
    {current-sequence-index: uint}
)

;; Personal harmonic collections
(define-map frequency-assemblies
    {assembly-curator: principal, assembly-index: uint}
    {
        assembly-designation: (string-ascii 64),
        curatorial-notes: (string-ascii 128),
        initialization-block: uint,
        last-modified-block: uint,
        harmonic-count: uint,
        public-visibility: bool
    }
)

;; Collection membership tracking
(define-map assembly-harmonic-links
    {sequence-owner: principal, sequence-number: uint, harmonic-reference: uint}
    {
        inclusion-block: uint,
        ordering-position: uint
    }
)

;; Permission grant audit trail
(define-map access-chronology
    {harmonic-reference: uint, authority-source: principal, privilege-target: principal}
    {
        authorization-block: uint,
        revocation-block: uint,
        access-currently-valid: bool
    }
)

;; User evaluation system
(define-map harmonic-assessments
    {token-reference: uint, assessor-principal: principal}
    {
        numerical-rating: uint,
        textual-review: (optional (string-ascii 256)),
        revision-block: uint,
        original-assessment-block: uint
    }
)

;; Aggregated evaluation metrics
(define-map assessment-aggregates
    {harmonic-identifier: uint}
    {
        total-assessments: uint,
        most-recent-assessment-block: uint
    }
)

;; Collaborative resonance clusters
(define-map resonance-cluster-registry
    {cluster-identifier: uint}
    {
        cluster-name: (string-ascii 64),
        cluster-manifesto: (string-ascii 256),
        cluster-architect: principal,
        harmonic-genre: (string-ascii 32),
        establishment-block: uint,
        evolution-block: uint,
        total-harmonics: uint,
        collaboration-enabled: bool
    }
)

;; Cluster membership directory
(define-map cluster-participant-registry
    {cluster-hash: uint, participant-address: principal}
    {
        membership-status: bool,
        entry-block: uint,
        architect-privileges: bool
    }
)

;; Cluster harmonic inventory
(define-map cluster-harmonic-inventory
    {cluster-hash: uint, harmonic-hash: uint}
    {
        contributing-participant: principal,
        integration-block: uint
    }
)

;; Validation helper for harmonic token existence
(define-private (harmonic-token-registered (token-id uint))
    (is-some (map-get? harmonic-token-vault {token-hash: token-id}))
)

;; Validation helper for ownership verification
(define-private (verify-token-ownership (token-id uint) (claimant principal))
    (match (map-get? harmonic-token-vault {token-hash: token-id})
        token-record (is-eq (get ownership-principal token-record) claimant)
        false
    )
)

;; Utility function for temporal duration extraction
(define-private (extract-harmonic-duration (token-id uint))
    (default-to u0 
        (get temporal-duration 
            (map-get? harmonic-token-vault {token-hash: token-id})
        )
    )
)

;; Signature marker validation helper
(define-private (validate-signature-marker (marker (string-ascii 24)))
    (and 
        (> (len marker) u0)
        (< (len marker) u25)
    )
)

;; Collection of signature markers validation
(define-private (validate-marker-collection (markers (list 8 (string-ascii 24))))
    (and
        (> (len markers) u0)
        (<= (len markers) u8)
        (is-eq (len (filter validate-signature-marker markers)) (len markers))
    )
)

;; Retrieves latest collection index for curator
(define-private (fetch-current-sequence-index (curator principal))
    (get current-sequence-index (default-to {current-sequence-index: u0} 
        (map-get? curator-sequence-tracker {sequence-curator: curator})))
)

;; Harmonic identifier preparation for batch operations
(define-private (format-harmonic-reference (harmonic-id uint))
    {harmonic-id: harmonic-id}
)

;; Cluster integration helper for batch harmonic addition
(define-private (incorporate-harmonic-into-cluster (harmonic-reference {harmonic-id: uint}))
    (let
        ((target-harmonic (get harmonic-id harmonic-reference)))
        (and 
            (harmonic-token-registered target-harmonic)
            (map-insert cluster-harmonic-inventory
                {cluster-hash: (var-get resonance-cluster-counter), harmonic-hash: target-harmonic}
                {
                    contributing-participant: tx-sender,
                    integration-block: block-height
                }
            )
        )
    )
)

;; Primary harmonic token registration function
(define-public (inscribe-harmonic-signature 
        (sonic-title (string-ascii 64))
        (frequency-architect (string-ascii 32))
        (temporal-duration uint)
        (harmonic-classification (string-ascii 32))
        (signature-markers (list 8 (string-ascii 24)))
    )
    (let
        ((fresh-token-hash (+ (var-get harmonic-token-counter) u1)))

        ;; Parameter validation sequence
        (asserts! (and (> (len sonic-title) u0) (< (len sonic-title) u65)) SIGNAL-INVALID-IDENTIFIER)
        (asserts! (and (> (len frequency-architect) u0) (< (len frequency-architect) u33)) SIGNAL-INVALID-IDENTIFIER)
        (asserts! (and (> temporal-duration u0) (< temporal-duration u10000)) SIGNAL-MALFORMED-DURATION)
        (asserts! (and (> (len harmonic-classification) u0) (< (len harmonic-classification) u33)) SIGNAL-INVALID-IDENTIFIER)
        (asserts! (validate-marker-collection signature-markers) SIGNAL-INVALID-IDENTIFIER)

        ;; Token registration in vault
        (map-insert harmonic-token-vault
            {token-hash: fresh-token-hash}
            {
                sonic-title: sonic-title,
                frequency-architect: frequency-architect,
                ownership-principal: tx-sender,
                temporal-duration: temporal-duration,
                genesis-block: block-height,
                harmonic-classification: harmonic-classification,
                signature-markers: signature-markers
            }
        )

        ;; Initialize self-access privilege
        (map-insert resonance-permissions
            {harmonic-hash: fresh-token-hash, receptor-principal: tx-sender}
            {permission-active: true}
        )

        ;; Update global counter and return new identifier
        (var-set harmonic-token-counter fresh-token-hash)
        (ok fresh-token-hash)
    )
)

;; Token removal from vault system
(define-public (purge-harmonic-token (target-token-hash uint))
    (let
        ((token-record (unwrap! (map-get? harmonic-token-vault {token-hash: target-token-hash}) SIGNAL-TOKEN-NOT_FOUND)))

        ;; Existence and ownership validation
        (asserts! (harmonic-token-registered target-token-hash) SIGNAL-TOKEN-NOT_FOUND)
        (asserts! (is-eq (get ownership-principal token-record) tx-sender) SIGNAL-UNAUTHORIZED-CALLER)

        ;; Remove token and associated permissions
        (map-delete harmonic-token-vault {token-hash: target-token-hash})
        (map-delete resonance-permissions {harmonic-hash: target-token-hash, receptor-principal: tx-sender})
        (ok true)
    )
)

;; Ownership transfer protocol
(define-public (delegate-harmonic-ownership (target-token uint) (successor-principal principal))
    (let
        ((token-record (unwrap! (map-get? harmonic-token-vault {token-hash: target-token}) SIGNAL-TOKEN-NOT_FOUND)))

        ;; Authorization validation
        (asserts! (harmonic-token-registered target-token) SIGNAL-TOKEN-NOT_FOUND)
        (asserts! (is-eq (get ownership-principal token-record) tx-sender) SIGNAL-UNAUTHORIZED-CALLER)

        ;; Execute ownership transfer
        (map-set harmonic-token-vault
            {token-hash: target-token}
            (merge token-record {ownership-principal: successor-principal})
        )
        (ok true)
    )
)

;; Token metadata modification system
(define-public (revise-harmonic-metadata 
        (target-token uint) 
        (revised-title (string-ascii 64)) 
        (revised-duration uint) 
        (revised-classification (string-ascii 32)) 
        (revised-markers (list 8 (string-ascii 24)))
    )
    (let
        ((token-record (unwrap! (map-get? harmonic-token-vault {token-hash: target-token}) SIGNAL-TOKEN-NOT_FOUND)))

        ;; Authorization and parameter validation
        (asserts! (harmonic-token-registered target-token) SIGNAL-TOKEN-NOT_FOUND)
        (asserts! (is-eq (get ownership-principal token-record) tx-sender) SIGNAL-UNAUTHORIZED-CALLER)
        (asserts! (and (> (len revised-title) u0) (< (len revised-title) u65)) SIGNAL-INVALID-IDENTIFIER)
        (asserts! (and (> revised-duration u0) (< revised-duration u10000)) SIGNAL-MALFORMED-DURATION)
        (asserts! (and (> (len revised-classification) u0) (< (len revised-classification) u33)) SIGNAL-INVALID-IDENTIFIER)
        (asserts! (validate-marker-collection revised-markers) SIGNAL-INVALID-IDENTIFIER)

        ;; Apply metadata updates
        (map-set harmonic-token-vault
            {token-hash: target-token}
            (merge token-record {
                sonic-title: revised-title,
                temporal-duration: revised-duration,
                harmonic-classification: revised-classification,
                signature-markers: revised-markers
            })
        )
        (ok true)
    )
)

;; Personal collection integration protocol
(define-public (integrate-harmonic-to-sequence 
        (sequence-index uint)
        (target-harmonic uint)
    )
    (let
        ((sequence-record (unwrap! (map-get? frequency-assemblies {assembly-curator: tx-sender, assembly-index: sequence-index}) SIGNAL-TOKEN-NOT_FOUND))
         (harmonic-record (unwrap! (map-get? harmonic-token-vault {token-hash: target-harmonic}) SIGNAL-TOKEN-NOT_FOUND))
         (access-status (default-to {permission-active: false} (map-get? resonance-permissions {harmonic-hash: target-harmonic, receptor-principal: tx-sender}))))

        ;; Access privilege validation
        (asserts! (harmonic-token-registered target-harmonic) SIGNAL-TOKEN-NOT_FOUND)
        (asserts! (or 
                    (is-eq (get ownership-principal harmonic-record) tx-sender)
                    (get permission-active access-status)
                  ) 
                SIGNAL-ACCESS-DENIED)

        ;; Duplicate prevention check
        (asserts! (is-none (map-get? assembly-harmonic-links {sequence-owner: tx-sender, sequence-number: sequence-index, harmonic-reference: target-harmonic})) 
                 SIGNAL-TOKEN-ALREADY-EXISTS)

        (ok true)
    )
)

;; Access privilege delegation system
(define-public (authorize-harmonic-access 
        (target-harmonic uint)
        (beneficiary-principal principal)
    )
    (let
        ((harmonic-record (unwrap! (map-get? harmonic-token-vault {token-hash: target-harmonic}) SIGNAL-TOKEN-NOT_FOUND)))

        ;; Ownership verification and duplicate check
        (asserts! (harmonic-token-registered target-harmonic) SIGNAL-TOKEN-NOT_FOUND)
        (asserts! (is-eq (get ownership-principal harmonic-record) tx-sender) SIGNAL-UNAUTHORIZED-CALLER)
        (asserts! (not (is-eq tx-sender beneficiary-principal)) SIGNAL-INVALID-IDENTIFIER)
        (asserts! (is-none (map-get? resonance-permissions {harmonic-hash: target-harmonic, receptor-principal: beneficiary-principal})) 
                 SIGNAL-TOKEN-ALREADY-EXISTS)

        ;; Execute permission grant
        (map-insert resonance-permissions
            {harmonic-hash: target-harmonic, receptor-principal: beneficiary-principal}
            {permission-active: true}
        )

        ;; Maintain authorization audit trail
        (map-insert access-chronology
            {harmonic-reference: target-harmonic, authority-source: tx-sender, privilege-target: beneficiary-principal}
            {
                authorization-block: block-height,
                revocation-block: u0,
                access-currently-valid: true
            }
        )

        (ok true)
    )
)

;; Access privilege revocation protocol
(define-public (nullify-harmonic-access 
        (target-harmonic uint)
        (target-beneficiary principal)
    )
    (let
        ((harmonic-record (unwrap! (map-get? harmonic-token-vault {token-hash: target-harmonic}) SIGNAL-TOKEN-NOT_FOUND))
         (chronology-record (unwrap! (map-get? access-chronology {harmonic-reference: target-harmonic, authority-source: tx-sender, privilege-target: target-beneficiary}) SIGNAL-TOKEN-NOT_FOUND)))

        ;; Authority validation and active status check
        (asserts! (harmonic-token-registered target-harmonic) SIGNAL-TOKEN-NOT_FOUND)
        (asserts! (is-eq (get ownership-principal harmonic-record) tx-sender) SIGNAL-UNAUTHORIZED-CALLER)
        (asserts! (get access-currently-valid chronology-record) SIGNAL-ACCESS-DENIED)

        (ok true)
    )
)

;; Receptor evaluation submission interface
(define-public (register-harmonic-assessment 
        (evaluated-harmonic uint)
        (assessment-score uint)
        (evaluation-commentary (optional (string-ascii 256)))
    )
    (let
        ((harmonic-record (unwrap! (map-get? harmonic-token-vault {token-hash: evaluated-harmonic}) SIGNAL-TOKEN-NOT_FOUND))
         (access-status (default-to {permission-active: false} (map-get? resonance-permissions {harmonic-hash: evaluated-harmonic, receptor-principal: tx-sender})))
         (prior-assessment (map-get? harmonic-assessments {token-reference: evaluated-harmonic, assessor-principal: tx-sender})))

        ;; Access and parameter validation
        (asserts! (harmonic-token-registered evaluated-harmonic) SIGNAL-TOKEN-NOT_FOUND)
        (asserts! (or 
                    (is-eq (get ownership-principal harmonic-record) tx-sender)
                    (get permission-active access-status)
                  ) 
                SIGNAL-ACCESS-DENIED)
        (asserts! (and (>= assessment-score u1) (<= assessment-score u5)) SIGNAL-INVALID-IDENTIFIER)

        ;; Commentary length validation when provided
        (if (is-some evaluation-commentary)
            (asserts! (and 
                        (> (len (default-to "" evaluation-commentary)) u0) 
                        (< (len (default-to "" evaluation-commentary)) u257)
                      ) 
                    SIGNAL-INVALID-IDENTIFIER)
            true
        )

        ;; Assessment storage logic
        (if (is-some prior-assessment)
            ;; Modify existing assessment
            (map-set harmonic-assessments
                {token-reference: evaluated-harmonic, assessor-principal: tx-sender}
                {
                    numerical-rating: assessment-score,
                    textual-review: evaluation-commentary,
                    revision-block: block-height,
                    original-assessment-block: (get original-assessment-block (unwrap! prior-assessment SIGNAL-TOKEN-NOT_FOUND))
                }
            )
            ;; Create fresh assessment
            (map-insert harmonic-assessments
                {token-reference: evaluated-harmonic, assessor-principal: tx-sender}
                {
                    numerical-rating: assessment-score,
                    textual-review: evaluation-commentary,
                    revision-block: block-height,
                    original-assessment-block: block-height
                }
            )
        )

        ;; Update aggregate statistics
        (match (map-get? assessment-aggregates {harmonic-identifier: evaluated-harmonic})
            existing-aggregates (map-set assessment-aggregates
                {harmonic-identifier: evaluated-harmonic}
                (merge existing-aggregates {
                    total-assessments: (if (is-some prior-assessment) 
                                      (get total-assessments existing-aggregates) 
                                      (+ (get total-assessments existing-aggregates) u1)),
                    most-recent-assessment-block: block-height
                })
            )
            (map-insert assessment-aggregates
                {harmonic-identifier: evaluated-harmonic}
                {
                    total-assessments: u1,
                    most-recent-assessment-block: block-height
                }
            )
        )

        (ok true)
    )
)

;; Resonance cluster establishment protocol
(define-public (architect-resonance-cluster
        (cluster-designation (string-ascii 64))
        (manifesto-text (string-ascii 256))
        (genre-classification (string-ascii 32))
        (founding-harmonics (list 20 uint))
        (collaboration-mode bool)
    )
    (let
        ((emerging-cluster-id (+ (var-get resonance-cluster-counter) u1))
         (verified-harmonics (filter harmonic-token-registered founding-harmonics)))

        ;; Input parameter validation
        (asserts! (and (> (len cluster-designation) u0) (< (len cluster-designation) u65)) SIGNAL-INVALID-IDENTIFIER)
        (asserts! (and (> (len manifesto-text) u0) (< (len manifesto-text) u257)) SIGNAL-INVALID-IDENTIFIER)
        (asserts! (and (> (len genre-classification) u0) (< (len genre-classification) u33)) SIGNAL-INVALID-IDENTIFIER)

        ;; Establish cluster architect membership
        (map-insert cluster-participant-registry
            {cluster-hash: emerging-cluster-id, participant-address: tx-sender}
            {
                membership-status: true,
                entry-block: block-height,
                architect-privileges: true
            }
        )

        ;; Integrate verified harmonics into cluster
        (map incorporate-harmonic-into-cluster (map format-harmonic-reference verified-harmonics))

        ;; Update global cluster counter
        (var-set resonance-cluster-counter emerging-cluster-id)

        (ok emerging-cluster-id)
    )
)

