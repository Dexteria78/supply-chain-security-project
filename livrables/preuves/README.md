# Index des preuves

| Fichier | Contenu |
|---|---|
| `versions-outils.txt` | versions réellement utilisées |
| `scan-image-saine.txt` | scan de l'image saine, gate Critical passée |
| `build-image-vulnerable.txt` | build pédagogique avec Flask 2.0.1 |
| `scan-image-vulnerable.txt` | gate High en échec, code non nul |
| `cosign-local-summary.txt` | signature, SBOM et provenance vérifiés par clé |
| `ci-*` | sorties téléchargées du workflow keyless |
| `kyverno-*` | refus d'admission capturés par le script d'attaque |

Les SBOM complets et les sorties cosign volumineuses restent dans les artefacts GitHub Actions ;
le dépôt conserve les extraits utiles à l'évaluation.
