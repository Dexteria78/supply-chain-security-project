# Graph Report - .  (2026-07-15)

## Corpus Check
- 32 files · ~23,598 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 150 nodes · 171 edges · 20 communities (10 shown, 10 thin omitted)
- Extraction: 87% EXTRACTED · 13% INFERRED · 0% AMBIGUOUS · INFERRED: 22 edges (avg confidence: 0.87)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- [[_COMMUNITY_Chaîne et runtime|Chaîne et runtime]]
- [[_COMMUNITY_Menaces et admission|Menaces et admission]]
- [[_COMMUNITY_Projet et évaluation|Projet et évaluation]]
- [[_COMMUNITY_Générateur de consigne|Générateur de consigne]]
- [[_COMMUNITY_CI et preuves signées|CI et preuves signées]]
- [[_COMMUNITY_Slides du cours|Slides du cours]]
- [[_COMMUNITY_Slides du projet|Slides du projet]]
- [[_COMMUNITY_Rapport et contrôles|Rapport et contrôles]]
- [[_COMMUNITY_API Flask|API Flask]]
- [[_COMMUNITY_Tests applicatifs|Tests applicatifs]]
- [[_COMMUNITY_Script attaques|Script attaques]]
- [[_COMMUNITY_Threat model initial|Threat model initial]]
- [[_COMMUNITY_Nettoyage démo|Nettoyage démo]]
- [[_COMMUNITY_Setup démo|Setup démo]]
- [[_COMMUNITY_Vérification cosign|Vérification cosign]]
- [[_COMMUNITY_Réseau kind|Réseau kind]]
- [[_COMMUNITY_Substitution de tags|Substitution de tags]]
- [[_COMMUNITY_Registry pirate|Registry pirate]]
- [[_COMMUNITY_Serveur Gunicorn|Serveur Gunicorn]]
- [[_COMMUNITY_Métriques Prometheus|Métriques Prometheus]]

## God Nodes (most connected - your core abstractions)
1. `_client()` - 6 edges
2. `shade_cell()` - 6 edges
3. `Parcours pédagogique sur trois jours` - 6 edges
4. `Build → SBOM → scan → signature → attestations → admission` - 6 edges
5. `Admission Kyverno` - 6 edges
6. `Supply-chain GitHub Actions workflow` - 6 edges
7. `_set_cell_margins()` - 5 edges
8. `rect()` - 5 edges
9. `header()` - 5 edges
10. `banner()` - 4 edges

## Surprising Connections (you probably didn't know these)
- `Admission zero-trust Kubernetes` --semantically_similar_to--> `Décision d'admission Kyverno`  [INFERRED] [semantically similar]
  README.md → docs/architecture.md
- `Écart entre SLSA L2 et L3` --semantically_similar_to--> `Objectif SLSA L2`  [INFERRED] [semantically similar]
  labs/lab5-ci-bout-en-bout.md → docs/00-presentation-projet.md
- `Preuves reproductibles exigées` --semantically_similar_to--> `Checklist de réussite du POC`  [INFERRED] [semantically similar]
  evaluation/grille-rapport.md → docs/03-livrables-evaluation.md
- `Preuve live du blocage Kyverno` --semantically_similar_to--> `Suite de tests adversariaux`  [INFERRED] [semantically similar]
  evaluation/grille-soutenance.md → labs/lab4-attaque-defense.md
- `Attestations SBOM et provenance` --semantically_similar_to--> `SLSA Provenance v0.2 Attestation`  [INFERRED] [semantically similar]
  livrables/TEMPLATE-rapport.md → policies/kyverno/04-require-provenance.yaml

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Build, SBOM, scan, sign, and attest pipeline** — workflows_supply_chain_workflow, workflows_supply_chain_sbom, workflows_supply_chain_grype_gate, workflows_supply_chain_keyless_signing, workflows_supply_chain_slsa_provenance [EXTRACTED 1.00]
- **Kyverno Supply Chain Admission Controls** — kyverno_01_allowed_registries_allowed_registries, kyverno_02_disallow_latest_disallow_latest_tag, kyverno_03_verify_signature_verify_image_signature, kyverno_04_require_provenance_require_provenance_attestation [INFERRED 0.95]

## Communities (20 total, 10 thin omitted)

### Community 0 - "Chaîne et runtime"
Cohesion: 0.12
Nodes (19): Cluster kind scs à deux nœuds, Accès au registre GHCR, Toolchain locale du projet, Parcours pédagogique sur trois jours, Confiance cryptographique liée au digest, Décision d'admission Kyverno, Stockage OCI des signatures et attestations, Gate Grype sur vulnérabilités critiques corrigeables (+11 more)

### Community 1 - "Menaces et admission"
Cohesion: 0.11
Nodes (19): allowed-registries ClusterPolicy, ghcr.io/dexteria78 Image Allowlist, disallow-latest-tag ClusterPolicy, Immutable @sha256 Digest Reference, Cosign Keyless Workflow Identity, verify-image-signature ClusterPolicy, require-provenance-attestation ClusterPolicy, SLSA Provenance v0.2 Attestation (+11 more)

### Community 2 - "Projet et évaluation"
Cohesion: 0.13
Nodes (16): Quatre briques de sécurité supply-chain, POC opérationnel attendu, Objectif SLSA L2, Variante Azure AKS et ACR, Démonstration attaque-défense, Modèle d'évaluation du projet, Checklist de réussite du POC, Grille du rapport et threat model (+8 more)

### Community 3 - "Générateur de consigne"
Cohesion: 0.21
Nodes (13): banner(), bullet(), callout(), mono(), Bandeau coloré pleine largeur (table 1x1 shadée)., Encadré (astuce / attention) : table 1x1 shadée avec titre + corps., Bloc « code » : paragraphe grisé en Consolas., parts = liste de (texte, color, bold) ; ajoute des runs à un paragraphe. (+5 more)

### Community 4 - "CI et preuves signées"
Cohesion: 0.15
Nodes (13): Immutable image digest 891bfdc0, scs-demo-app Kubernetes Deployment and Service, Signed image digest 891bfdc0, Secure software supply-chain report, SLSA L2 pedagogical properties, Complete signature and attestation verification, Tampered image admission rejection, Unsigned image admission rejection (+5 more)

### Community 5 - "Slides du cours"
Cohesion: 0.26
Nodes (10): bg(), chip(), code(), footer(), header(), notes(), Ajoute les notes du présentateur (lignes = liste de str)., rect() (+2 more)

### Community 6 - "Slides du projet"
Cohesion: 0.26
Nodes (9): arrow(), bg(), chip(), footer(), header(), En-tête standard des slides de contenu (fond clair)., runs = liste de (texte, taille, couleur, gras) OU liste de paragraphes (liste de, rect() (+1 more)

### Community 7 - "Rapport et contrôles"
Cohesion: 0.22
Nodes (9): Build → SBOM → scan → signature → attestations → admission, Garantie prouvable par une commande, Rapport — Chaîne d'approvisionnement logicielle sécurisée, SBOM avec Syft, Scan de vulnérabilités avec Grype, Signature avec cosign, Positionnement SLSA L1/L2, T1 — Artefact altéré après build (+1 more)

### Community 9 - "Tests applicatifs"
Cohesion: 0.43
Nodes (7): _client(), Tests unitaires minimaux — exécutés par le pipeline CI (pytest)., test_health_ok(), test_hello_default(), test_hello_named(), test_index_has_version(), test_metrics_exposed()

### Community 11 - "Threat model initial"
Cohesion: 0.67
Nodes (3): Artefact de production issu du code revu, Intégrité, authenticité et traçabilité, Threat model — Chaîne d'approvisionnement logicielle

## Knowledge Gaps
- **34 isolated node(s):** `Runtime Flask 3.0.3`, `Métriques Prometheus`, `Serveur Gunicorn 22.0.0`, `Mappage NodePort 30080 vers localhost 8080`, `Accès au registre GHCR` (+29 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **10 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Admission Kyverno` connect `Menaces et admission` to `Rapport et contrôles`?**
  _High betweenness centrality (0.019) - this node is a cross-community bridge._
- **Why does `Build → SBOM → scan → signature → attestations → admission` connect `Rapport et contrôles` to `Menaces et admission`?**
  _High betweenness centrality (0.019) - this node is a cross-community bridge._
- **Why does `Parcours pédagogique sur trois jours` connect `Chaîne et runtime` to `Projet et évaluation`?**
  _High betweenness centrality (0.016) - this node is a cross-community bridge._
- **Are the 4 inferred relationships involving `Admission Kyverno` (e.g. with `allowed-registries ClusterPolicy` and `disallow-latest-tag ClusterPolicy`) actually correct?**
  _`Admission Kyverno` has 4 INFERRED edges - model-reasoned connections that need verification._
- **What connects `Application de démonstration — API Flask instrumentée pour Prometheus.  Le but p`, `Tests unitaires minimaux — exécutés par le pipeline CI (pytest).`, `parts = liste de (texte, color, bold) ; ajoute des runs à un paragraphe.` to the rest of the system?**
  _45 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Chaîne et runtime` be split into smaller, more focused modules?**
  _Cohesion score 0.12280701754385964 - nodes in this community are weakly interconnected._
- **Should `Menaces et admission` be split into smaller, more focused modules?**
  _Cohesion score 0.1111111111111111 - nodes in this community are weakly interconnected._