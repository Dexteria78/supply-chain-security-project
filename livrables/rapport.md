# Rapport — Chaîne d'approvisionnement logicielle sécurisée

- **Groupe :** Dexteria78
- **Fork :** https://github.com/Dexteria78/supply-chain-security-project
- **Voie :** locale (`kind`) avec build hébergé GitHub Actions
- **Date :** 15 juillet 2026

## 1. Contexte et objectif

Une image conteneur traverse des dépendances, un runner de build, un registry et un cluster avant
d'être exécutée. Chacun de ces maillons peut être compromis. SolarWinds illustre l'altération
d'une chaîne de build et XZ Utils celle d'une dépendance amont malveillante. Un scan ponctuel ne
prouve ni l'identité du producteur, ni que l'image finalement déployée est celle qui a été scannée.

Le POC rend donc l'artefact vérifiable de bout en bout. Il génère un SBOM, bloque les vulnérabilités
critiques corrigeables, signe l'image par une identité OIDC, attache le SBOM et la provenance, puis
fait vérifier ces preuves par Kyverno avant toute admission dans le namespace `app`.

## 2. Architecture et chaîne de confiance

```text
Git commit
   │
   ▼
GitHub Actions ── build local ── Syft/SPDX ── Grype gate CRITICAL
   │                                                   │
   │                                                   └── échec avant publication
   ▼
GHCR image@sha256 ── cosign keyless/OIDC ── Rekor
   │                         ├── signature
   │                         ├── attestation SBOM
   │                         └── attestation SLSA v0.2
   ▼
kind + Kyverno Enforce
   ├── registry ghcr.io/dexteria78 uniquement
   ├── référence @sha256 obligatoire
   ├── identité exacte du workflow main
   └── provenance signée et builder attendu
```

Le digest est le pivot : la signature et les attestations portent sur un contenu immuable, pas sur
un tag. Le workflow a `id-token: write` pour obtenir une identité éphémère auprès de Fulcio et
`packages: write` pour GHCR. Il ne stocke aucune clé privée. Les politiques d'admission sont limitées
au namespace `app`, afin de ne pas bloquer les composants système du cluster.

## 3. Mise en œuvre et preuves

### 3.1 Build et tests

L'application Flask est construite en deux étapes, tourne avec l'UID non-root 10001 et expose des
probes. L'image saine a été reconstruite avec `--pull` afin de ne pas réutiliser une base Debian
obsolète présente dans le cache local.

```bash
docker build --pull -t ghcr.io/dexteria78/scs-demo-app:0.1.0 app
docker run --rm -d -p 8080:8080 --name scs ghcr.io/dexteria78/scs-demo-app:0.1.0
curl -fsS localhost:8080/health
app/.venv/bin/pytest -q app
```

Résultats : `/health` renvoie `status=ok` et les cinq tests passent.

### 3.2 SBOM et gate de vulnérabilités

```bash
syft ghcr.io/dexteria78/scs-demo-app:0.1.0 -o spdx-json=sbom.spdx.json
grype sbom:sbom.spdx.json
```

Le SBOM SPDX local contient 113 paquets. Le workflow conserve SPDX pour le scan et attache la
variante CycloneDX signée (moins de 1 MiB), afin de rester sous la limite de contexte de 2 MiB de
Kyverno lors de la vérification des attestations. Avec la base rafraîchie, l'image saine n'a pas de CVE
Critical corrigeable et la gate sort avec le code 0. La politique racine `.grype.yaml` fixe
`only-fixed: true` et `fail-on-severity: critical`.

Pour prouver l'échec, Flask a temporairement été épinglé à 2.0.1. La commande suivante a retourné
le code 2 et détecté `GHSA-m2qf-hxjv-5gpq` de sévérité High, corrigée en 2.2.5 :

```bash
grype ghcr.io/dexteria78/scs-demo-app:vuln --only-fixed --fail-on high
```

La dépendance saine 3.0.3 a ensuite été restaurée. Les sorties se trouvent dans
[`preuves/scan-image-saine.txt`](preuves/scan-image-saine.txt) et
[`preuves/scan-image-vulnerable.txt`](preuves/scan-image-vulnerable.txt).

### 3.3 Signature et attestations

Le Lab 2 a d'abord été reproduit par clé contre un registry OCI local. `cosign.key` est ignorée par
Git et n'est jamais committée ; seule la clé publique peut être publiée.

```bash
cosign sign --key cosign.key "$DIGEST_LOCAL"
cosign attest --key cosign.key --predicate sbom.spdx.json --type spdxjson "$DIGEST_LOCAL"
cosign attest --key cosign.key --predicate provenance.json --type slsaprovenance02 "$DIGEST_LOCAL"
cosign verify --key cosign.pub "$DIGEST_LOCAL"
```

La vérification locale confirme une attestation `https://spdx.dev/Document` et une provenance
`https://slsa.dev/provenance/v0.2` produite par `local:Dexteria78`. Voir
[`preuves/cosign-local-summary.txt`](preuves/cosign-local-summary.txt).

En CI, le mode retenu est keyless. L'identité exigée est exactement :

```text
https://github.com/Dexteria78/supply-chain-security-project/.github/workflows/supply-chain.yml@refs/heads/main
```

La commande indépendante de preuve est fournie par `scripts/verify-supply-chain.sh`. Elle exécute
`cosign verify`, vérifie l'attestation CycloneDX et la provenance avec l'issuer GitHub Actions, puis affiche
`cosign tree`.

### 3.4 Admission Kyverno

Les quatre `ClusterPolicy` sont en `Enforce`. Elles imposent le registry, un digest SHA-256,
l'identité keyless et une provenance v0.2. La politique de provenance vérifie aussi les champs
`buildType` et `builder.id`, ce qui empêche une attestation valide mais émise pour un autre builder.

```bash
scripts/setup-demo.sh
kubectl get clusterpolicy
kubectl -n app rollout status deployment/scs-demo-app
```

Kyverno 1.18.1 est épinglé dans le script pour rendre la démonstration reproductible. Le type
`ClusterPolicy` est conservé car il correspond au lab ; il est cependant déprécié depuis Kyverno
1.18 et devra être migré vers `ValidatingPolicy`/`ImageValidatingPolicy` avant son retrait annoncé.

## 4. Démonstration attaque/défense

Le workflow publie après les contrôles deux images volontairement différentes et non signées,
réservées à la démo. Le script `scripts/run-attacks.sh` attend un échec de chaque commande et
considère toute admission inattendue comme une erreur.

| Scénario | Résultat attendu | Contrôle déclenché | Preuve |
|---|---:|---|---|
| Image légitime par digest | acceptée | signature + provenance valides | rollout et `/health` |
| Image non signée | refusée | `verifyImages` keyless | `kyverno-unsigned.txt` |
| Image modifiée | refusée | aucune signature pour le nouveau digest | `kyverno-tampered.txt` |
| Docker Hub | refusée | `allowed-registries` | `kyverno-registry.txt` |
| Tag `:latest` | refusée | digest obligatoire | `kyverno-latest.txt` |

```bash
scripts/run-attacks.sh
```

Les messages d'admission sont conservés sous `livrables/preuves/`. Le déroulé de soutenance et le
plan B sont détaillés dans [`PLAN-DEMO.md`](PLAN-DEMO.md).

## 5. Positionnement SLSA et limites

Le POC possède une provenance signée, générée sur un build hébergé GitHub Actions et liée au commit :
il démontre les propriétés pédagogiques attendues d'un niveau L2. Il ne revendique toutefois pas
une conformité SLSA formellement auditée. Le prédicat est assemblé dans le workflow qui construit
l'image ; une modification malveillante du workflow sur `main` pourrait donc fabriquer une
provenance cohérente mais trompeuse.

SLSA L3 n'est pas atteint : le build n'est pas isolé d'une manière démontrée, le workflow reste
modifiable, aucune protection de branche ni revue à deux personnes n'est attestée, et la provenance
n'est pas émise par un builder séparé non contournable. Une évolution utiliserait un générateur
SLSA officiel, des actions épinglées par SHA, une branche protégée, des environnements approuvés et
un builder hermétique.

Autres limites :

- le SBOM et Grype ne couvrent ni les 0-day ni les vulnérabilités sans correctif retenues par la gate ;
- le registry et la disponibilité de Fulcio/Rekor restent des dépendances externes ;
- Kyverno protège l'admission, pas un runtime déjà compromis ni un accès direct au nœud ;
- la démo utilise des images d'attaque stockées volontairement dans le même registry ;
- les actions GitHub sont versionnées par tags majeurs et devraient être épinglées par SHA en production.

## 6. Reproductibilité

```bash
# 1. Outils et application
docker version && kind version && kubectl version --client
syft version && grype version && cosign version && jq --version
app/.venv/bin/pytest -q app

# 2. Vérifier les preuves OCI
scripts/verify-supply-chain.sh

# 3. Recréer le cluster et le cas nominal
scripts/setup-demo.sh
curl -fsS http://localhost:8080/health

# 4. Jouer les attaques
scripts/run-attacks.sh

# 5. Nettoyer
scripts/cleanup-demo.sh
```

Si le package GHCR est privé, `GHCR_TOKEN` doit contenir un PAT `read:packages` au moment du setup ;
le script crée alors le secret Kubernetes sans l'écrire dans le dépôt.

## 7. Bilan

Le résultat important n'est pas seulement un scan vert : chaque décision est vérifiable. Le digest
lie l'image aux preuves, l'identité OIDC évite une clé longue durée, la provenance documente le
build, et Kyverno transforme ces preuves en refus effectif. Les artefacts Graphify ajoutés au dépôt
documentent enfin les relations entre code, labs, contrôles et livrables.
