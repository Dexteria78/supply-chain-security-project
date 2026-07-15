# Threat model — Chaîne d'approvisionnement logicielle

- **Périmètre :** fork Dexteria78, GHCR, GitHub Actions, cluster `kind`, namespace `app`
- **Date :** 15 juillet 2026

## Actif et propriétés de sécurité

L'actif principal est l'image exécutée dans le cluster. Elle doit correspondre au contenu construit
depuis le commit annoncé. Les propriétés recherchées sont l'intégrité, l'authenticité, la
traçabilité, l'immuabilité de la référence et la disponibilité des preuves.

## Frontières de confiance

```text
Développeur ── GitHub ── Runner Actions ── GHCR ── Admission Kyverno ── Runtime
                    │              │                 │
                    └── OIDC/Fulcio/Rekor             └── Kubernetes API
```

Le runner, le registry, les services Sigstore et le cluster sont des domaines distincts. Le passage
entre eux ne doit pas reposer sur un tag mutable ou une confiance implicite.

## Menaces, contrôles et résiduel

| # | Menace / vecteur | Contrôle | Couverture | Risque résiduel |
|---|---|---|---|---|
| T1 | Artefact remplacé dans GHCR après le build | signature cosign et déploiement du digest exact | Forte | indisponibilité du registry |
| T2 | Image pirate déployée avec un accès cluster | Kyverno `Enforce`, identité keyless exacte | Forte dans `app` | RBAC et accès nœud hors périmètre |
| T3 | Dépendance connue vulnérable | SBOM SPDX + Grype, gate Critical corrigeable avant push | Moyenne | 0-day, faux négatif, non corrigé |
| T4 | Provenance absente ou émise par un autre workflow | attestation v0.2, issuer, subject, builder et buildType vérifiés | Forte | workflow principal compromis |
| T5 | Substitution silencieuse sous `latest` | référence `@sha256` obligatoire | Forte | erreur hors namespace `app` |
| T6 | Registry pirate ou typosquatting | allowlist `ghcr.io/dexteria78/*` | Forte | compte GitHub compromis |
| T7 | Vol d'une clé de signature longue durée | signature CI keyless OIDC à courte durée | Forte | vol du jeton OIDC pendant le job |
| T8 | Runner ou workflow malveillant | provenance liée au commit, journal Rekor, revue Git | Faible à moyenne | provenance auto-déclarée dans le même job |
| T9 | Contournement par init/ephemeral container | allowlist couvre les trois types de conteneur | Forte | nouvelles formes de workload à surveiller |
| T10 | Déni de service des vérifications externes | timeout explicite, preuve de secours enregistrée | Faible | admission indisponible en cas de panne Sigstore/GHCR |

## Hypothèses

- la branche `main` et les permissions du fork sont administrées par le propriétaire légitime ;
- les racines de confiance Sigstore utilisées par cosign/Kyverno sont authentiques ;
- le cluster `kind` et l'hôte Docker ne sont pas déjà compromis ;
- le namespace `app` est le seul périmètre applicatif de la démonstration.

## Couverture SLSA

| Propriété | Visée | Atteinte | Justification |
|---|---:|---:|---|
| Provenance existe (L1) | oui | oui | prédicat v0.2 lié au commit et au digest |
| Build hébergé et provenance signée (L2 pédagogique) | oui | oui | GitHub Actions + OIDC/Fulcio/Rekor |
| Conformité SLSA formellement attestée | souhaitable | non démontrée | prédicat construit dans le workflow applicatif |
| Build isolé et provenance non contournable (L3) | non | non | builder hermétique séparé absent |

## Priorités d'amélioration

1. Protéger `main`, exiger deux revues et signer les commits.
2. Remplacer la provenance auto-déclarée par le générateur SLSA officiel.
3. Épingler chaque action GitHub sur un SHA vérifié.
4. Migrer les `ClusterPolicy` dépréciées vers les politiques CEL Kyverno.
5. Ajouter une attestation de scan et la vérifier à l'admission.
6. Renforcer RBAC, NetworkPolicy et sécurité runtime.
