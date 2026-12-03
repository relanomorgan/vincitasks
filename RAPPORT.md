# Rapport de TP – CI/CD M1

**Nom :** RELANO Morgan
**Dépôt :** https://github.com/relanomorgan/vincitasks

**Sommaire**
- [Jour 1 – Contrôle des changements et premier pipeline](#jour-1--contrôle-des-changements-et-premier-pipeline)
- [Jour 2 – Artefacts, versionnement et déploiement continu](#jour-2--artefacts-versionnement-et-déploiement-continu)
- [Jour 3 – Sécurité dans le pipeline](#jour-3--sécurité-dans-le-pipeline)
- [Jour 4 – DAST, non-régression, performance du pipeline](#jour-4--dast-non-régression-performance-du-pipeline)

---

## Jour 1 – Contrôle des changements et premier pipeline

### TP 1A – Dépôt et règles de contribution

#### Étape 3 – Règles de protection de `main`

La règle cible la branche `main`. Voici les règles que j'ai cochées :

| Règle | Justification |
|---|---|
| Restrict deletions | Pour contrôler la suppression d'éléments sur le dépôt. |
| Block force pushes | Pour empêcher les erreurs liées au push. |
| Require a pull request before merging | Pour contrôler les différentes modifications apportées sur le dépôt. |
| ↳ Dismiss stale pull request approvals when new commits are pushed | Pour éviter de surcharger le menu des PR. |
| ↳ Require review from Code Owners | Pour récolter les avis / reviews des utilisateurs amenés à travailler sur le dépôt. |
| ↳ Require conversation resolution before merging | Forcer la résolution des commentaires sur le code avant de merge. |
| ↳ Require an additional approval for unattributed Copilot pull requests | Mesure de prévention quant à l'utilisation de l'IA sur le dépôt. |

Je travaille seul sur le dépôt : GitHub n'autorise pas l'auteur d'une PR à l'approuver, donc le nombre d'approbations obligatoires est à **0**. La liste de contournement (bypass list) est **vide** : personne, même pas l'administrateur, ne peut passer outre ces règles.

#### Étape 4 – Preuve du refus de push direct

```text
$ git checkout main && git pull
$ echo "test" >> README.md
$ git commit -am "test: push direct interdit"
$ git push
[...]
remote: error: GH013: Repository rule violations found for refs/heads/main.
remote: Review all repository rules at https://github.com/relanomorgan/vincitasks/rules?ref=refs%2Fheads%2Fmain
remote:
remote: - Changes must be made through a pull request.
remote:
To github.com:relanomorgan/vincitasks.git
 ! [remote rejected] main -> main (push declined due to repository rule violations)
error: failed to push some refs to 'github.com:relanomorgan/vincitasks.git'
```

### TP 1B – Premier pipeline d'intégration continue

#### Étape 8 – Observer l'exécution

Le premier pipeline (un seul job `test`, Python 3.12) s'est exécuté avec succès sur la PR.

| Étape | Rôle |
|---|---|
| Set up job | Préparation de la machine virtuelle Ubuntu fournie par GitHub |
| `actions/checkout@v4` | Récupération du code du dépôt |
| `actions/setup-python@v5` | Installation de Python 3.12 |
| `pip install -r requirements-dev.txt` | Installation des dépendances (aucun cache à ce stade) |
| `ruff check .` | Analyse de style : `All checks passed!` |
| `pytest --junitxml=rapport-tests.xml` | Exécution des tests et génération du rapport JUnit |

- **Durée totale du job :** 8 secondes
- **Durée de `pip install` :** 4 secondes

On remarque aussi un avertissement `Node.js 20 is deprecated` pour `actions/checkout@v4` et `actions/setup-python@v5` : il ne bloque pas le pipeline, mais ces actions devront être mises à jour.

![Pipeline au vert sur la PR](captures/image.png)

#### Étape 9 – Casser volontairement un test

J'ai modifié `test_health` pour attendre `"status" == "ko"`. Extrait des logs, la ligne qui indique la cause de l'échec est `E AssertionError: assert 'ok' == 'ko'` :

```text
tests/test_tasks.py F.....                                               [100%]

    def test_health(client):
        resp = client.get("/health")
        assert resp.status_code == 200
>       assert resp.get_json()["status"] == "ko"
E       AssertionError: assert 'ok' == 'ko'

tests/test_tasks.py:4: AssertionError
FAILED tests/test_tasks.py::test_health - AssertionError: assert 'ok' == 'ko'
========================= 1 failed, 5 passed in 0.07s ==========================
Error: Process completed with exit code 1.
```

Ensuite, j'ai revert les changements (`git revert HEAD`) et j'ai push une nouvelle fois : le pipeline est revenu au vert.

**Temps de retour :** il s'est écoulé environ 14 secondes entre mon push et l'apparition de la croix rouge.

Cette durée est importante pour l'équipe, car plus le retour est rapide, plus l'erreur est détectée rapidement et simple à réparer.

### TP 1C – Industrialiser le pipeline

#### Étape 10 – Deux jobs et une matrice

Le workflow contient un job `lint` (ruff) et un job `test` qui dépend de `lint` (`needs: lint`), exécuté en Python 3.11 et 3.12. Le rapport JUnit est archivé avec `actions/upload-artifact@v4`, même en cas d'échec (`if: always()`).

![Les trois checks : Lint, Tests 3.11 et Tests 3.12](captures/image-1.png)

#### Étape 11 – Cache des dépendances

| Passage | Durée de `pip install` |
|---|---|
| Sans cache | 4 secondes |
| Premier passage avec cache (cache vide, `pip cache is not found`) | 4 secondes |
| Second passage avec cache (`Cache restored successfully`) | 4 secondes |

Durée totale du pipeline : 11 secondes avant le cache, 12 secondes après.

Les durées sont courtes car les dépendances sont très légères : le gain du cache n'est pas visible ici, mais il le serait sur un projet avec beaucoup de dépendances.

Premier job « sans cache » :

![pip install sans cache](captures/image-4.png)

![Cache pip introuvable](captures/image-2.png)

Deuxième passage, « avec cache » :

![pip install, premier passage avec cache](captures/image-5.png)

![Premier passage avec cache](captures/image-3.png)

Dernier job :

![Cache pip restauré](captures/image-6.png)

#### Étape 12 – Rendre le pipeline obligatoire

Ajout des conditions avant de merge la modification (`Require status checks to pass` avec les trois checks, et `Require branches to be up to date before merging`) :

![Checks obligatoires dans la règle de main](captures/image-7.png)

Suite à la casse volontaire de `test_tasks.py`, la PR ne peut plus être fusionnée :

![PR bloquée par un test en échec](captures/image-8.png)

Après rétablissement :

![PR de nouveau au vert](captures/image-9.png)

#### Étape 13 – Badge et annulation des exécutions obsolètes

Le badge CI est ajouté en haut du README, et un bloc `concurrency` annule l'exécution en cours quand un nouveau commit est poussé sur la même branche. Voici l'action annulée :

![Exécution annulée par concurrency](captures/image-10.png)

### Difficultés rencontrées

Au niveau de la création du fichier `ci.yml` (début sur les notions de CI/CD).

---

## Jour 2 – Artefacts, versionnement et déploiement continu

### TP 2A – Construire et publier l'image

#### Étapes 1 et 2 – Dockerfile et test en local

Premier build :

![Premier build de l'image](captures/jour2-image.png)

Deuxième build (cette fois-ci en local pour le test de conteneurisation) :

![Build local](captures/jour2-image-1.png)

On remarque que le build est relativement léger et prend très peu de temps.

On démarre le conteneur : `docker run -d --name vt -p 8000:8000 vincitasks:local`

![Conteneur vt démarré](captures/jour2-image-2.png)

On va maintenant build une image non pas avec la version slim de Python mais la version normale, puis comparer :

![Build avec python:3.12](captures/jour2-image-3.png)

On se rend compte que le build est beaucoup plus long que le premier. On compare nos deux images : `docker images vincitasks`

![Comparaison des tailles d'image](captures/jour2-image-4.png)

| Image | Base | Taille |
|---|---|---|
| `vincitasks:local` | `python:3.12-slim` | 196 MB |
| `vincitasks:full` | `python:3.12` | 1,62 GB |

Pour des raisons de place sur mon disque, je supprime l'image trop lourde : `docker rmi vincitasks:full`.

#### Étape 3 – Publier l'image depuis le pipeline

Ensuite on publie l'image et on observe la pipeline :

![Pipeline CD (1)](captures/jour2-cd-1.png)

![Pipeline CD (2)](captures/jour2-cd-2.png)

![Pipeline CD (3)](captures/jour2-cd-3.png)

La CD est ok !

#### Étape 4 – Première version

On voit bien le package apparaître sur le dépôt, avec les tags `1.0.0` et `sha-xxxxxxx` :

![Package vincitasks](captures/jour2-package-1.png)

![Tags du package](captures/jour2-package-2.png)

Digest de l'image 1.0.0 (`ghcr.io/relanomorgan/vincitasks:1.0.0`) : `sha256:bfe9d3a75551d76e28994395d65fc13d7adff134ea4641b14c176e8d112ce6b1`

![Digest de l'image 1.0.0](captures/jour2-digest.png)

**Tag ou digest ?** Un tag (comme `1.0.0` ou `latest`) est une étiquette lisible mais modifiable : on peut la déplacer vers une autre image en republiant, donc elle ne garantit pas le contenu exact. Un digest (`sha256:...`) est l'empreinte calculée à partir du contenu même de l'image : il est immuable et désigne toujours exactement la même image.

### TP 2B – Déploiement continu en recette et en production

#### Étape 5 – Environnements

| Environnement | Règles |
|---|---|
| `recette` | Aucune approbation ; déploiement autorisé uniquement depuis `main` et les tags `v*` |
| `production` | Approbation obligatoire (Required reviewers : moi), mêmes branches autorisées |

Limiter les branches autorisées empêche de déployer depuis une branche de travail non relue. L'approbation obligatoire garde une validation humaine avant la mise en production.

*Prevent self-review* n'est pas activé : je suis seul sur le dépôt, et cette option m'empêcherait d'approuver mes propres déploiements.

![Environnements recette et production](captures/jour2-environnements.png)

> **Incident constaté au jour 3 :** le déploiement du merge de la PR #30 est parti en production sans attendre d'approbation. La règle *Required reviewers* n'était plus présente sur l'environnement `production`, seule la restriction de branches restait. Elle a été remise en place. Leçon : une règle de protection se vérifie, elle ne se suppose pas.

#### Étape 6 – Jobs de déploiement

Le pipeline CD enchaîne : image → recette + test de fumée → approbation → production + test de fumée.

Le déploiement se fait **par digest** (`@sha256:...`) : la production reçoit exactement l'image testée en recette. Le test de fumée interroge `/health` jusqu'à ce que l'application réponde, puis vérifie que la version servie est celle attendue :

![Test de fumée réussi](captures/jour2-test-fumee.png)

#### Étape 7 – Processus complet

Déploiement en production :

![Pipeline CD en cours](captures/jour2-cd-v1.1.0-en-cours.png)

Après la recette, le pipeline s'arrête et attend l'approbation avant la production :

![Attente d'approbation avant la production](captures/jour2-attente-approbation.png)

![Résumé du déploiement en production](captures/jour2-resume-production.png)

### TP 2C – Release versionnée et retour arrière

#### Étape 8 – Release automatique

Le job `release` ne s'exécute que pour un tag de version (`if: startsWith(github.ref, 'refs/tags/v')`), après la production, et il est le seul à avoir `contents: write`. Il crée la release avec `gh release create --generate-notes --verify-tag`.

**Pourquoi 1.1.0 est un incrément mineur :** la 1.1.0 ajoute le champ `priority`, c'est une nouvelle fonctionnalité. Elle est rétrocompatible : le champ est facultatif (valeur par défaut `normale`), donc les clients existants continuent de fonctionner. Ce n'est ni un correctif (1.0.1), ni un changement incompatible (2.0.0).

#### Étape 9 – Workflow de retour arrière

`rollback.yml` se lance à la main (`workflow_dispatch`) avec une entrée obligatoire `version`. Il s'exécute dans l'environnement `production` (donc avec approbation), tire l'image `ghcr.io/relanomorgan/vincitasks:<version>` (échec explicite si elle n'existe pas), la déploie et lance le test de fumée. Il ne reconstruit rien.

#### Étape 10 – Exercice d'incident

Scénario : la 1.1.0 est déclarée défectueuse, il faut revenir à la 1.0.0.

Décision prise à **14h18**, on lance le workflow `Rollback production` :

![Lancement du rollback](captures/jour2-rollback-workflow.png)

On choisit la version à restaurer :

![Choix de la version 1.0.0](captures/jour2-rollback-version.png)

Après approbation, le retour arrière fonctionne, test de fumée compris :

![Rollback réussi](captures/jour2-rollback-succes.png)

Le test de fumée a réussi à **14h20**.

**Temps de restauration : environ 2 minutes**, dont seulement 9 secondes d'exécution du job. L'essentiel du temps est passé à lancer le workflow et à obtenir l'approbation.

Deux idées pour le réduire :
1. **Préparer la décision :** une procédure écrite (runbook) et plusieurs approbateurs désignés à l'avance, voire un rollback automatique si le test de fumée échoue après un déploiement.
2. **Basculer au lieu de redéployer :** garder l'ancienne version prête à côté de la nouvelle (blue/green), le retour arrière devient une simple bascule du trafic.

---

## Jour 3 – Sécurité dans le pipeline

### TP 3A – Chasse aux secrets et durcissement

#### Étape 1 – Inventaire des secrets

`gitleaks git -v` (gitleaks 8.30.1) : 28 commits analysés, **1 fuite détectée**.

| Fichier et ligne | Règle gitleaks | Vrai secret ou faux positif ? | Justification |
|---|---|---|---|
| `app/config.py:10` (commit `4fc8af5`) | `generic-api-key` | Vrai secret | `STORAGE_SECRET_ACCESS_KEY` : clé d'accès au stockage écrite en dur, présente dans l'historique depuis le premier commit. |

Gitleaks ne signale pas deux autres valeurs du même fichier : `SECRET_KEY` (ligne 8, vrai secret mais entropie trop faible) et `STORAGE_ACCESS_KEY_ID` (ligne 9, identifiant de la clé). Les valeurs sont volontairement masquées dans ce rapport.

`bandit -r app wsgi.py` : 5 alertes, dont 2 **B105** (`hardcoded_password_string`) sur `config.py:8` et `config.py:10`.

| Fichier et ligne | Règle bandit | Sévérité | Problème |
|---|---|---|---|
| `wsgi.py:6` | B104 | Moyenne | `0.0.0.0` avec `debug=True` |
| `app/config.py:8` | B105 | Faible | `SECRET_KEY` en dur |
| `app/config.py:10` | B105 | Faible | Clé de stockage en dur |
| `app/routes.py:70` | B608 | Moyenne | Injection SQL (`q` concaténé dans la requête) |
| `app/routes.py:78` | B506 | Moyenne | `yaml.load` non sécurisé |

**Les deux outils trouvent-ils les mêmes choses ?** Non. Gitleaks cherche des motifs de secrets (formats connus, entropie) dans **tout l'historique Git**, quel que soit le langage. Bandit analyse le **code Python actuel** : il repère une chaîne affectée à une variable au nom suspect (`KEY`, `SECRET`...), d'où la détection de `SECRET_KEY` que gitleaks a manqué, et trouve aussi des failles de code (SQL, YAML). Les deux sont complémentaires.

#### Étape 2 – Procédure de remédiation

Principe : **un secret poussé est un secret compromis.**

1. **En premier – révoquer et remplacer :** désactiver la clé de stockage chez le fournisseur et en générer une nouvelle, générer une nouvelle `SECRET_KEY`. Les nouvelles valeurs vont uniquement dans le gestionnaire de secrets.
2. **Ensuite – corriger et redéployer :** lire les secrets depuis l'environnement (étape 3), redéployer, vérifier avec le test de fumée.
3. **Qui prévenir :** le responsable technique et le RSSI dès la découverte, l'équipe qui gère le stockage, et le DPO si des données personnelles ont pu être lues (notification CNIL sous 72 h).
4. **Vérifier l'absence d'usage frauduleux :** sur la période d'exposition (depuis le commit `4fc8af5`), analyser les journaux d'accès du stockage (IP inconnues, volumes anormaux), la facturation, et les logs applicatifs pour des sessions suspectes.
5. **Réécrire l'historique Git ?**
   - *Avantages :* le secret disparaît des futurs clones et des scans.
   - *Risques :* tous les SHA changent, push forcé sur `main`, clones, PR et tags désynchronisés.
   - *Ce que ça ne résout pas :* le secret reste dans les clones, forks, caches GitHub et logs de CI. **Seule la révocation protège.**

   **Choix :** pas de réécriture, les secrets étant révoqués. Leurs empreintes sont documentées dans `.gitleaksignore`.

#### Étape 3 – Externaliser les secrets

- `app/config.py` : chaque valeur en dur est remplacée par `os.environ.get("NOM", "")`.
- Secret d'environnement `SECRET_KEY` ajouté dans *Settings › Environments › production*.
- `scripts/deploy.sh` le passe au conteneur avec `-e SECRET_KEY`, et les jobs de déploiement en production (`cd.yml`, `rollback.yml`) le reçoivent par `env:`.
- Les tests passent toujours (9 tests réussis).

#### Étape 4 – gitleaks en CI et en pre-commit

**Le job échoue-t-il alors que les secrets ont été retirés ? Oui**, car gitleaks analyse tout l'historique, et le commit `4fc8af5` contient toujours la clé. Les empreintes des secrets révoqués sont donc listées dans `.gitleaksignore`, avec la date de révocation.

Lors de la première PR, le job a aussi échoué sur `RAPPORT.md` : le rapport recopiait l'identifiant de clé en clair. Les valeurs ont été masquées, et la version de gitleaks a été fixée dans le workflow (8.30.1, la même qu'en local).

Le hook pre-commit refuse le commit d'un faux jeton `ghp_` :

![Commit refusé par le hook gitleaks](captures/jour3-pre-commit-gitleaks.png)

Secret Protection et Push protection activés :

![Secret Protection et Push protection](captures/jour3-secret-protection.png)

#### Étape 5 – Durcir les workflows

Appliqué aux quatre workflows (`ci.yml`, `cd.yml`, `rollback.yml`, `security.yml`) :
- `permissions: {}` au niveau du workflow, puis les droits nécessaires job par job ;
- `persist-credentials: false` sur chaque `actions/checkout`, aucun job ne pousse sur le dépôt ;
- toutes les actions épinglées par SHA de commit complet, version en commentaire (ex. `actions/checkout@11d5960a… # v4.4.0`) : un tag peut être déplacé, un SHA non ;
- aucun `${{ github.event... }}` dans les `run:`, les entrées passent par `env:`.

#### Étape 6 – Dependabot

`.github/dependabot.yml` surveille `pip`, `github-actions` et `docker` chaque semaine. Dependabot a ouvert 6 PR (non fusionnées) :

![PR ouvertes par Dependabot](captures/jour3-dependabot-pr.png)

La PR Flask (#21) échoue en CI : Flask 3.1 a besoin de Werkzeug 3.1, encore fixé en 3.0.3. Les deux mises à jour devront être faites ensemble.

### TP 3B – Pipeline de sécurité

#### Étape 7 – Compléter `security.yml`

Déclencheurs : push et PR sur `main`, chaque lundi à 6 h (`schedule`), et à la main (`workflow_dispatch`). Le lancement hebdomadaire détecte les nouvelles CVE même quand le code ne change pas.

Les 5 jobs s'exécutent en parallèle :

| Job | Outil | Bloquant ? | Règle PSSI |
|---|---|---|---|
| `secrets` | gitleaks | Oui | R1 |
| `sast` | Semgrep (`p/python`, `p/owasp-top-ten`), SARIF envoyé dans Code scanning | Non (rapport) | R4 |
| `bandit` | Bandit, `--severity-level medium` | Oui | R4 |
| `sca` | pip-audit + Trivy `fs` (HIGH/CRITICAL avec correctif) | Oui | R3 |
| `image` | Trivy sur l'image + SBOM CycloneDX archivé 90 jours | Oui | R5, R6, R10 |

#### Étape 8 – Rendre les contrôles obligatoires

`Secrets (gitleaks)`, `SAST (Bandit)`, `SCA (pip-audit + Trivy)` et `Image (Trivy + SBOM)` sont ajoutés aux status checks requis de `main`. Sur le code actuel (PR #30), le workflow échoue sur 3 jobs bloquants : `bandit`, `sca` et `image`. `secrets` et `sast` passent.

![Workflow Sécurité en échec sur la PR #30, avec le SBOM archivé](captures/jour3-securite-echec.png)

**Problèmes détectés**

| Outil | Règle ou CVE | Fichier | Sévérité |
|---|---|---|---|
| Bandit | B104 `hardcoded_bind_all_interfaces` | `wsgi.py:6` | Moyenne |
| Bandit | B608 `hardcoded_sql_expressions` (injection SQL) | `app/routes.py:70` | Moyenne |
| Bandit | B506 `yaml_load` (désérialisation dangereuse) | `app/routes.py:78` | Moyenne |
| pip-audit | PYSEC-2026-2151 | `flask` 3.0.3 (corrigé en 3.1.3) | Inférieure à HIGH |
| pip-audit | PYSEC-2026-1860, -2044, -2045, -2046, -2320, -3417, -4312 | `werkzeug` 3.0.3 (corrigé en 3.1.9) | Inférieure à HIGH |
| pip-audit | PYSEC-2026-1471, -1472, -1475 | `jinja2` 3.1.4 (corrigé en 3.1.6) | Inférieure à HIGH |
| pip-audit | PYSEC-2026-1872, -1873, -2275 | `requests` 2.31.0 (corrigé en 2.33.0) | Inférieure à HIGH |
| Trivy (image) | CVE-2026-124851 | `libzstd1` 1.5.7+dfsg-1, paquet Debian de l'image de base (corrigé en 1.5.7+dfsg-1+deb13u1) | **HIGH** |
| Semgrep | `tainted-sql-string` (injection SQL) | `app/routes.py:70` | Erreur |
| Semgrep | `avoid-pyyaml-load` | `app/routes.py:78` | Erreur |
| Semgrep | `avoid_app_run_with_bad_host` | `wsgi.py:6` | Avertissement |
| Semgrep | `dependabot-missing-cooldown` (×3) | `.github/dependabot.yml` | Avertissement |

Observations :
- **pip-audit et Trivy n'ont pas le même seuil.** pip-audit signale toutes les vulnérabilités connues (14, dans 4 paquets) et fait échouer le job. Trivy `fs` n'en remonte aucune, car aucune n'atteint HIGH ou CRITICAL : `pip-audit` est donc plus strict que la règle R3.
- **Trivy sur l'image** trouve une faille que l'analyse du code ne pouvait pas voir : elle est dans un paquet système Debian de l'image de base, pas dans nos dépendances Python.
- **Semgrep** retrouve les mêmes failles que Bandit, et ajoute une remarque sur la configuration Dependabot. Il n'est pas bloquant : ses résultats sont publiés dans *Security › Code scanning*.
- Le SBOM CycloneDX est bien produit et archivé (artefact `sbom-cyclonedx`, conservé 90 jours), même si le scan de l'image échoue.
- Les deux B105 de la partie A ont disparu : les secrets ne sont plus dans le code.

Les alertes Semgrep du tableau ci-dessus sont celles publiées dans *Security › Code scanning* (6 alertes ouvertes).

### TP 3C – Remédiation, non-régression et conformité

#### Étape 9 – Corriger le code

Les failles ont été corrigées dès que le pipeline de la partie B les a signalées (PR #30), afin de remettre `main` au vert. Les tests de non-régression sont regroupés dans `tests/test_security.py` (branche `fix/securite`) :

| Faille | Correction | Test de non-régression |
|---|---|---|
| Injection SQL (`routes.py`) | Requête paramétrée : `execute("... LIKE ?", (f"%{q}%",))` | `?q=' OR '1'='1` ne renvoie aucune tâche |
| `yaml.load` (`routes.py`) | `yaml.safe_load`, réponse 400 si le YAML est invalide | `!!python/object/apply:os.system` est refusé (400) |
| `debug=True` (`wsgi.py`) | Debug supprimé | `app.run` n'a pas `debug=True` |
| `0.0.0.0` (`wsgi.py`) | Écoute sur `127.0.0.1` (lancement local ; gunicorn en production) | `app.run` n'écoute pas sur toutes les interfaces |

**Échec puis succès :** les tests ont été exécutés sur le code d'avant correction (commit `ecf6a68`), puis sur le code corrigé.

```text
# Ancien code (ecf6a68)
FAILED tests/test_security.py::test_recherche_injection_sql
FAILED tests/test_security.py::test_import_yaml_refuse_objet_python
FAILED tests/test_security.py::test_serveur_dev_sans_debug
FAILED tests/test_security.py::test_serveur_dev_ecoute_locale
4 failed in 0.82s

# Code corrigé
4 passed in 0.19s
```

Au total, 13 tests passent (9 fonctionnels + 4 de sécurité).

En bonus, une règle Semgrep personnalisée (`.semgrep/regles.yml`, id `flask-debug-interdit`) interdit `app.run(..., debug=True)`. Elle est ajoutée au job `sast`.

#### Étape 10 – Mettre à jour les dépendances

| Paquet | Avant | Après |
|---|---|---|
| Flask | 3.0.3 | 3.1.3 |
| Werkzeug | 3.0.3 | 3.1.9 |
| Jinja2 | 3.1.4 | 3.1.6 |
| requests | 2.31.0 | 2.34.2 |

Flask 3.1 exige Werkzeug 3.1, donc les deux sont mis à jour ensemble (c'est ce qui faisait échouer la PR Dependabot #21). La CVE de l'image (`libzstd1`) est corrigée par un `apt-get upgrade` dans le Dockerfile. Résultat : `pip-audit` affiche `No known vulnerabilities found`, les tests passent, et Dependabot a fermé ses PR devenues inutiles (#18, #19, #21, #22).

Un délai `cooldown: default-days: 7` est aussi ajouté à Dependabot (alerte Semgrep) : une nouvelle version n'est proposée qu'après 7 jours, le temps qu'une version piégée soit repérée.

#### Étape 11 – Documenter une exception

Aucune vulnérabilité ne reste sans correctif. `.trivyignore` contient donc une exception **fictive**, commentée, pour montrer le format : identifiant, composant, justification, validé par, date d'expiration (`exp:2027-01-01`, soit 30 jours, règle R8). Passé cette date, Trivy signale de nouveau la faille : l'exception ne peut pas être oubliée.

#### Étape 12 – Matrice de conformité PSSI

| Règle | Contrôle automatisé | Où dans le pipeline | Preuve produite | Limite ou risque résiduel |
|---|---|---|---|---|
| **R1** Aucun secret | gitleaks (historique complet), hook pre-commit, Push protection GitHub | `security.yml` › `secrets` (bloquant), poste du développeur, serveur GitHub | Log du job, rapport SARIF `gitleaks-results` | Secrets peu aléatoires mal détectés (`SECRET_KEY` manquée) ; la révocation sous 24 h reste manuelle |
| **R2** Revue et approbation | PR obligatoire, Code Owners, approbation de l'environnement `production` | Règle de `main`, `cd.yml` › `deploy-production` | Historique des PR et des approbations de déploiement | **Partiellement couverte** : seul sur le dépôt, 0 approbation et auto-approbation possibles, donc pas de « personne distincte ». La règle a aussi disparu une fois (incident du jour 3). Proposition : un binôme, 1 approbation et *Prevent self-review* |
| **R3** Pas de vulnérabilité HIGH/CRITICAL corrigeable | pip-audit, Trivy `fs`, Trivy image, Dependabot | `security.yml` › `sca` et `image` (bloquants) + scan hebdomadaire | Logs des jobs, PR Dependabot | `ignore-unfixed` laisse passer les failles sans correctif ; l'image scannée est reconstruite à part, ce n'est pas exactement celle publiée par `cd.yml` |
| **R4** Analyse du code à chaque modification, moyenne et plus bloquante | Bandit (`--severity-level medium`), Semgrep | `security.yml` › `bandit` (bloquant), `sast` (rapport) | Logs, alertes *Security › Code scanning* | Semgrep n'est pas bloquant ; seules les règles connues sont détectées (pas de faille de logique métier) |
| **R5** Image minimale, non root, analysée avant publication | Dockerfile `python:3.12-slim`, UID 10001, Trivy image | `Dockerfile`, `security.yml` › `image` | Log Trivy, `docker exec id` (jour 2) | Le scan se fait dans `security.yml`, pas dans `cd.yml` juste avant le push : proposition, scanner l'image dans le job `image` du CD avant publication |
| **R6** SBOM pour chaque version | SBOM CycloneDX généré par Trivy | `security.yml` › `image` | Artefact `sbom-cyclonedx` (90 jours) | Généré par exécution du workflow, pas rattaché à chaque version livrée : proposition, le joindre à la release GitHub dans `cd.yml` |
| **R7** Moindre privilège, secrets dans un coffre | `permissions: {}` puis droits par job, actions épinglées par SHA, `persist-credentials: false`, secrets d'environnement GitHub | Tous les workflows | Fichiers de workflow versionnés et relus en PR | Le `GITHUB_TOKEN` reste puissant dans les jobs qui écrivent ; le coffre est celui de GitHub (pas de rotation automatique) |
| **R8** Dérogation justifiée, validée, 30 jours max | `exp:` dans `.trivyignore`, dates dans `.gitleaksignore` | Lu par Trivy et gitleaks à chaque scan | Fichiers versionnés (qui, quand, pourquoi) | La validation par le RSSI n'est pas imposée techniquement : proposition, ajouter le RSSI comme Code Owner de `.trivyignore` et `.gitleaksignore` |
| **R9** Tests dynamiques (DAST) en recette | **Non couverte** | — | — | Proposition : un scan OWASP ZAP *baseline* sur l'application en recette, dans `cd.yml` entre `deploy-recette` et `deploy-production` (prévu au jour 4) |
| **R10** Journaux et preuves conservés 90 jours | Rétention des artefacts (`retention-days: 90`) | `security.yml` › `image` ; rétention par défaut des logs GitHub | Artefacts et logs des exécutions | **Partiellement couverte** : les logs dépendent du réglage de rétention du dépôt et ne sont pas archivés hors de GitHub |

---

## Jour 4 – DAST, non-régression, performance du pipeline

Dépôt de référence : Baptiste VIDAL
