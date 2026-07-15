# Plan de démonstration — 12 minutes

## Préparation

```bash
scripts/verify-supply-chain.sh
scripts/setup-demo.sh
```

Ouvrir trois terminaux : preuves cosign, état Kubernetes, attaques. Vérifier que les fichiers
`image-digest.txt`, `unsigned-digest.txt` et `tampered-digest.txt` sont présents.

## Déroulé chronométré

1. **0:00–1:30 — Menace.** Expliquer la substitution d'un artefact et la différence tag/digest.
2. **1:30–3:00 — Chaîne.** Montrer le workflow : build, SBOM, gate, push, signature, attestations.
3. **3:00–4:30 — Preuves.** Lancer `scripts/verify-supply-chain.sh`; pointer l'identité OIDC et les types d'attestation.
4. **4:30–6:00 — Admission.** Montrer quatre policies `Ready` et `Enforce`.
5. **6:00–7:30 — Cas nominal.** Montrer les Pods Running et `curl localhost:8080/health`.
6. **7:30–10:30 — Attaques.** Lancer `scripts/run-attacks.sh`; commenter au moins non signée, altérée et `latest`.
7. **10:30–12:00 — Limites.** Annoncer L2 pédagogique, pas L3, puis builder isolé et branche protégée comme suites.

## Commandes de secours

```bash
kubectl get clusterpolicy
kubectl -n app get pods -o wide
kubectl -n kyverno logs deploy/kyverno-admission-controller --tail=80
cosign tree "$(< livrables/image-digest.txt)"
```

## Plan B

Les sorties brutes sont dans `livrables/preuves/`. Avant la soutenance, enregistrer la séquence
complète avec le terminal lisible et conserver la vidéo hors du dépôt si elle dépasse la taille
raisonnable de Git. Une panne réseau ne doit pas empêcher de montrer les refus Kyverno déjà capturés.

## Questions probables

- **Un pull vérifie-t-il la signature ?** Non. La vérification est explicite par cosign ou Kyverno.
- **Pourquoi un digest ?** La signature porte sur le contenu ; un tag peut changer de cible.
- **Pourquoi keyless ?** Pas de clé privée longue durée, identité du workload OIDC et transparence Rekor.
- **Scan et admission sont-ils équivalents ?** Non : le scan détecte, l'admission empêche l'exécution.
- **Pourquoi pas L3 ?** Le builder n'est pas démontré hermétique et la provenance reste produite par le workflow modifiable.
