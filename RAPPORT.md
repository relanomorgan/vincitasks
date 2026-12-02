# Rapport de TP – CI/CD M1

Nom(s) : RELANO Morgan
Dépôt : https://github.com/relanomorgan/vincitasks

## Jour 1 – Contrôle des changements et premier pipeline

- Règles de protection choisies et justification :

La règle cible la branche main.

Voici les règles que j'ai coché :

> Restrict deletion (pour contrôler la suppression d'éléments sur le dépôt).

> Require a pull request before merging (pour contrôler les différentes modification apportées sur le dépôt).
    > Dismiss stale pull request approvals when new commits are pushed (pour éviter de surcharger le menu des PR);
    > Require review from Code Owners (pour récolter les avis / review des utilisateurs menés à travailler sur le dépôt);
    > Require conversation resolution before merging (forcer la résolution des commentaires sur le code avant de merge);
    > Require an additional approval for unattributed Copilot pull requests (mesure de prévention quant à l'utilisation de l'IA sur le dépôt).

> Block force pushes (pour empêcher les erreurs liées au push).

- Preuve du refus de push direct (capture) :

`Morgan@Morgan UCRT64 ~/Documents/git/VinciTasks_code_depart (chore/regles-contribution)
$ git checkout main && git pull
echo "test" >> README.md
git commit -am "test: push direct interdit"
git push
M       requirements.txt
Switched to branch 'main'
Your branch is up to date with 'origin/main'.
Enter passphrase for key '/c/Users/Morgan/.ssh/id_ed25519': 
Already up to date.
warning: in the working copy of 'README.md', LF will be replaced by CRLF the next time Git touches it
[main b37d19e] test: push direct interdit
 2 files changed, 3 insertions(+), 2 deletions(-)
Enter passphrase for key '/c/Users/Morgan/.ssh/id_ed25519': 
Enumerating objects: 7, done.
Counting objects: 100% (7/7), done.
Delta compression using up to 8 threads
Compressing objects: 100% (4/4), done.
Writing objects: 100% (4/4), 411 bytes | 411.00 KiB/s, done.
Total 4 (delta 2), reused 0 (delta 0), pack-reused 0 (from 0)
remote: Resolving deltas: 100% (2/2), completed with 2 local objects.
remote: error: GH013: Repository rule violations found for refs/heads/main.
remote: Review all repository rules at https://github.com/relanomorgan/vincitasks/rules?ref=refs%2Fheads%2Fmain
remote: 
remote: - Changes must be made through a pull request.
remote: 
To github.com:relanomorgan/vincitasks.git
 ! [remote rejected] main -> main (push declined due to repository rule violations)
error: failed to push some refs to 'github.com:relanomorgan/vincitasks.git'`

- Durée du pipeline avant / après cache : 

> Avant le cache : 11 secondes
> Après le cache : 12 secondes

- Résultat du premier pipeline et analyse du job :

Le premier pipeline (un seul job `test`, Python 3.12) s'est exécuté avec succès sur la PR. En dépliant chaque étape dans l'onglet Actions, on observe :

| Étape | Rôle | Ce qu'on voit dans les logs |
|---|---|---|
| Set up job | Préparation de la machine virtuelle Ubuntu fournie par GitHub | Version du runner, permissions du `GITHUB_TOKEN` |
| `actions/checkout@v4` | Récupération du code du dépôt | `Checking out the ref` puis le SHA du commit testé |
| `actions/setup-python@v5` | Installation de Python 3.12 | `Installed versions` |
| `pip install -r requirements-dev.txt` | Installation des dépendances | Chaque paquet est téléchargé (`Downloading flask-3.0.3...`) : aucun cache n'est encore utilisé |
| `ruff check .` | Analyse de style du code | `All checks passed!` |
| `pytest --junitxml=rapport-tests.xml` | Exécution des tests | `9 passed` et `generated xml file: rapport-tests.xml` |
| Post job cleanup | Nettoyage de la machine | Suppression des identifiants git temporaires |

On remarque aussi un avertissement : `Node.js 20 is deprecated` pour `actions/checkout@v4` et `actions/setup-python@v5`. Il ne bloque pas le pipeline, mais il signale que ces actions devront être mises à jour vers une version plus récente.

> Durée totale du job : 8 secondes
> Durée de `pip install`: 4 secondes

- Modification du `py.test` et apport d'une preuve d'échec : 

`Run pytest
============================= test session starts ==============================
platform linux -- Python 3.11.18, pytest-8.3.3, pluggy-1.7.0
rootdir: /home/runner/work/vincitasks/vincitasks
collected 6 items

tests/test_tasks.py F.....                                               [100%]

=================================== FAILURES ===================================
_________________________________ test_health __________________________________

client = <FlaskClient <Flask 'app'>>

    def test_health(client):
        resp = client.get("/health")
        assert resp.status_code == 200
>       assert resp.get_json()["status"] == "ko"
E       AssertionError: assert 'ok' == 'ko'
E         
E         - ko
E         + ok

tests/test_tasks.py:4: AssertionError
=========================== short test summary info ============================
FAILED tests/test_tasks.py::test_health - AssertionError: assert 'ok' == 'ko'
  
  - ko
  + ok
========================= 1 failed, 5 passed in 0.07s ==========================
Error: Process completed with exit code 1.`

Donc là, j'ai revert les changements, et j'ai push une nouvelle fois.

![alt text](captures/image.png)

Et voilà !

Il s'est déroulé environ 14 secondes entre mon push et l'aparition de la croix rouge.

Cette durée est important pour l'équipe car plus le retour est rapide, plus l'erreur est détectée rapidement et simple à réparer.

Tests Python 3.11 et 3.12 : 

![alt text](captures/image-1.png)

Premier job "sans cache" : 4 secondes

![alt text](captures/image-4.png)

![alt text](captures/image-2.png)

Deuxième passage, "avec cache" : 4 secondes

![alt text](captures/image-5.png)

![alt text](captures/image-3.png)

Dernier job : 4 secondes

![alt text](captures/image-6.png)

Les durées sont courtes car les dépendances sont très légères.

Ajout des conditions avant de merge la modification : 

![alt text](captures/image-7.png)

Suite à la casse volontaire de test_tasks.py :

![alt text](captures/image-8.png)

Après rétablissement :

![alt text](captures/image-9.png)

Voici l'action annulée : 

![alt text](captures/image-10.png)

- Difficultés rencontrées : 

Au niveau de la création du fichier ci.yml (début sur les notions de CI/CD);


## Jour 2 – Build, versionnement et déploiement continu

# Premier build (test 1) : 

![alt text](captures/jour2-image.png)

# Deuxième build (cette fois-ci en local pour le test de conteneurisation) :

![alt text](captures/jour2-image-1.png)

On remarque que le build est relativement léger et prend très peu de temps.

On démarre le conteneur : `docker run -d --name vt -p 8000:8000 vincitasks:local`

![alt text](captures/jour2-image-2.png)

On va maintenant build une image non pas avec la version SLIM de Python mais la version normale puis comparer :

![alt text](captures/jour2-image-3.png)

On se rend compte que le build est beaucoup plus long que le premier.

On compare nos deux images : `docker images vincitasks` 

![alt text](captures/jour2-image-4.png)

Pour des raisons de place sur mon disque, je vais supprimer l'image trop lourde : `docker rmi vincitasks:full`

Ensuite on va publier l'image et observer la pipeline : 

![alt text](captures/jour2-cd-1.png)

![alt text](captures/jour2-cd-2.png)

![alt text](captures/jour2-cd-3.png)

La CD est ok !

On voit bien le package apparaître sur le dépôt : 

![alt text](captures/jour2-package-1.png)

![alt text](captures/jour2-package-2.png)

Voici le digest de l'image 1.0.0 (`ghcr.io/relanomorgan/vincitasks:1.0.0`) : `sha256:bfe9d3a75551d76e28994395d65fc13d7adff134ea4641b14c176e8d112ce6b1`

![alt text](captures/jour2-digest.png)

Un tag (comme `1.0.0` ou `latest`) est une étiquette lisible mais modifiable : on peut la déplacer vers une autre image en republiant, donc elle ne garantit pas le contenu exact.

Un digest (`sha256:...`) est l'empreinte calculée à partir du contenu même de l'image : il est immuable et désigne toujours exactement la même image, ce qui en fait la référence fiable pour déployer ou vérifier ce qui tourne.

# TP 2B

Création des environnements :

- `recette` : aucune règle d'approbation, déploiement autorisé uniquement depuis `main` et les tags `v*`.
- `production` : approbation obligatoire (Required reviewers), auto-approbation interdite (Prevent self-review), et mêmes restrictions de branches et de tags.

Limiter les branches autorisées empêche de déployer depuis une branche de travail non relue. L'approbation obligatoire garde une validation humaine avant la mise en production.

Le pipeline CD enchaîne : construction et publication de l'image → déploiement en recette + test de fumée → attente d'approbation → déploiement en production + test de fumée.
Le déploiement se fait par digest (`@sha256:...`) : la production reçoit exactement l'image testée en recette, sans risque qu'un tag ait été déplacé entre-temps.
Le test de fumée vérifie que l'application répond et que la version servie est bien celle attendue.

Le script interroge `/health` jusqu'à 20 fois (toutes les 2 s) le temps que l'application démarre, puis affiche la réponse reçue et compare la version au SHA attendu (`sha-b25c90b`) :

![alt text](captures/jour2-test-fumee.png)

![alt text](captures/jour2-environnements.png)

Deux branches par environnements, `main` et `v*` 

Déploiement en production : 

![alt text](captures/jour2-cd-v1.1.0-en-cours.png)

![alt text](captures/jour2-resume-production.png)

# TP 2C

## Release automatique (v1.1.0)

Un job `release` a été ajouté à la fin du pipeline CD. Il ne s'exécute que pour un tag de version (`if: startsWith(github.ref, 'refs/tags/v')`), uniquement après un déploiement réussi en production (`needs: deploy-production`), et il est le seul job à avoir la permission `contents: write`.
Il crée la release GitHub avec `gh release create --generate-notes --verify-tag` : les notes de version sont générées automatiquement à partir des PR fusionnées depuis la version précédente.

Pourquoi 1.1.0 est un incrément mineur :

Le versionnement sémantique (MAJEUR.MINEUR.CORRECTIF) indique la nature des changements :
- MAJEUR : changement incompatible (un client existant peut casser) ;
- MINEUR : nouvelle fonctionnalité rétrocompatible ;
- CORRECTIF : correction de bug sans nouvelle fonctionnalité.

La 1.1.0 ajoute le champ `priority` aux tâches. C'est une nouvelle fonctionnalité, mais elle est rétrocompatible : le champ est facultatif à la création (valeur par défaut `normale`), et les clients existants qui envoient seulement `{"title": "..."}` continuent de fonctionner. La réponse contient un champ en plus, ce qui ne casse pas un client qui l'ignore.
Ce n'est donc ni un correctif (1.0.1), ni un changement majeur (2.0.0) : c'est un incrément mineur.

## Workflow de retour arrière (rollback.yml)

Le workflow `Rollback production` se lance manuellement (`workflow_dispatch`) avec une entrée obligatoire `version`. Il s'exécute dans l'environnement `production`, donc avec la même approbation qu'un déploiement.
Il vérifie le format de la version, tire l'image `ghcr.io/relanomorgan/vincitasks:<version>` (échec explicite avec un message clair si elle n'existe pas), la déploie, puis lance le test de fumée avec cette version.
Il ne reconstruit rien : il redéploie une image déjà présente dans le registre.

## Exercice d'incident : retour de la 1.1.0 vers la 1.0.0

Scénario : la 1.1.0 est déclarée défectueuse par le support, il faut revenir à la 1.0.0.

Décision prise à **14h18**, on lance le workflow `Rollback production` :

![alt text](captures/jour2-rollback-workflow.png)

On choisit la version à restaurer :

![alt text](captures/jour2-rollback-version.png)

Après approbation, le retour arrière de la production fonctionne, test de fumée compris :

![alt text](captures/jour2-rollback-succes.png)

Le test de fumée a réussi à **14h20**.

**Temps de restauration mesuré : environ 2 minutes.**

L'exécution du job elle-même ne dure que 9 secondes : l'essentiel du temps est passé à lancer le workflow et surtout à obtenir l'approbation humaine.

Deux idées pour réduire ce temps :
1. **Préparer et automatiser la décision** : documenter la procédure (runbook) et désigner à l'avance plusieurs approbateurs possibles pour ne pas dépendre d'une seule personne disponible. On peut aller plus loin avec un rollback automatique, déclenché quand le test de fumée ou la supervision détecte une erreur juste après un déploiement.
2. **Ne pas redéployer, mais basculer** : garder l'ancienne version prête à tourner à côté de la nouvelle (déploiement blue/green). Le retour arrière devient une simple bascule du trafic vers l'ancienne version, quasi instantanée, sans téléchargement d'image ni démarrage de conteneur.



## Jour 3 – Sécurité dans le pipeline (secrets, SAST, SCA)

### Étape 1 – Inventaire des secrets

Commande lancée à la racine du dépôt (gitleaks 8.30.1) :

```bash
gitleaks git -v
```

Résultat : 28 commits analysés, **1 fuite détectée**.

| Fichier et ligne | Règle gitleaks | Vrai secret ou faux positif ? | Justification |
|---|---|---|---|
| `app/config.py:10` (commit `4fc8af5`) | `generic-api-key` | **Vrai secret** | `STORAGE_SECRET_ACCESS_KEY` contient une clé d'accès au stockage écrite en dur. C'est une chaîne aléatoire de 40 caractères (entropie 5,13), au format d'une clé secrète de type AWS. Elle est dans l'historique Git depuis le premier commit : même supprimée du code, elle reste lisible dans l'historique. Il faut donc la considérer comme compromise, la révoquer et la remplacer. |

Gitleaks ne détecte pas tout. Le même fichier contient deux autres valeurs sensibles qu'il n'a pas signalées :
- `app/config.py:8` : `SECRET_KEY = "vinci-super-…"` (valeur masquée). C'est la clé Flask qui signe les sessions, donc un **vrai secret**. Gitleaks ne la signale pas, car son entropie est trop faible (des mots lisibles).
- `app/config.py:9` : `STORAGE_ACCESS_KEY_ID = "AKIA…"` (valeur masquée). C'est l'identifiant associé à la clé secrète. Ce n'est pas un secret à lui seul, mais il ne doit pas non plus être dans le code. Gitleaks 8.30 ne le reconnaît pas, car sa règle AWS exige l'alphabet exact des vrais identifiants, qui exclut les chiffres `0` et `1`. L'ancienne version 8.24, elle, le détecte (voir l'étape 4).

> Les valeurs sont volontairement masquées dans ce rapport : recopier un secret dans la documentation crée une nouvelle fuite.

Le commentaire `# TODO : sortir ces valeurs du code avant la mise en production` confirme que ces valeurs n'ont rien à faire dans le dépôt. Elles doivent être lues depuis des variables d'environnement, alimentées par les secrets GitHub en CI/CD.

### Analyse statique avec bandit

Commande lancée : `bandit -r app wsgi.py`. Bandit a analysé 110 lignes et remonté **5 problèmes** (2 de sévérité faible, 3 de sévérité moyenne) :

| Fichier et ligne | Règle bandit | Sévérité / confiance | Analyse |
|---|---|---|---|
| `wsgi.py:6` | B104 `hardcoded_bind_all_interfaces` | Moyenne / Moyenne | `app.run(host="0.0.0.0", debug=True)` écoute sur toutes les interfaces, **avec le mode debug activé**. Ce bloc ne sert qu'au lancement local (en production, c'est gunicorn qui démarre l'application), mais le debugger Werkzeug exposé sur le réseau permet d'exécuter du code à distance. Il faut désactiver `debug` ou écouter uniquement sur `127.0.0.1`. |
| `app/config.py:8` | B105 `hardcoded_password_string` | Faible / Moyenne | Même `SECRET_KEY` que ci-dessus : **vrai secret**. |
| `app/config.py:10` | B105 `hardcoded_password_string` | Faible / Moyenne | Même clé que celle détectée par gitleaks : **vrai secret**. |
| `app/routes.py:70` | B608 `hardcoded_sql_expressions` | Moyenne / Faible | **Vraie injection SQL** : le paramètre `q` venant de l'utilisateur est concaténé directement dans la requête. Correction : requête paramétrée, `execute("... WHERE title LIKE ?", (f"%{q}%",))`. |
| `app/routes.py:78` | B506 `yaml_load` | Moyenne / Haute | **Vraie vulnérabilité** : `yaml.load(..., Loader=yaml.Loader)` sur le corps de la requête permet d'instancier des objets Python arbitraires, donc d'exécuter du code à distance. Correction : `yaml.safe_load(...)`. |

Bandit retrouve deux des trois secrets, mais pas l'identifiant de clé. En plus, il détecte des failles de code (injection SQL, désérialisation YAML) que gitleaks ne peut pas voir. Les deux outils sont donc complémentaires.

### Étape 2 – Procédure de remédiation

Voici ce que l'équipe ferait si ces secrets étaient réels. Le principe directeur : **un secret poussé est un secret compromis**. Le supprimer du code ne suffit pas.

**1. En premier : révoquer, puis remplacer (dans l'heure)**
- Clé de stockage (`STORAGE_ACCESS_KEY_ID` / `STORAGE_SECRET_ACCESS_KEY`) : la désactiver puis la supprimer chez le fournisseur, et en générer une nouvelle. C'est la priorité absolue, car elle donne accès aux données.
- `SECRET_KEY` Flask : en générer une nouvelle (`python -c "import secrets; print(secrets.token_hex(32))"`). Toutes les sessions signées avec l'ancienne deviennent invalides, et les utilisateurs devront se reconnecter.
- Ranger les nouvelles valeurs **uniquement** dans le gestionnaire de secrets (secrets d'environnement GitHub), jamais dans le code.

**2. Ensuite : corriger le code et redéployer**
- Lire les secrets depuis l'environnement (étape 3), puis redéployer avec les nouvelles valeurs.
- Vérifier que l'application fonctionne avec les nouveaux secrets (test de fumée).

**3. Prévenir**
- Le responsable technique et l'équipe sécurité (RSSI), dès la découverte.
- L'équipe qui exploite le stockage, pour la rotation et l'analyse des accès.
- Si des données personnelles ont pu être consultées : le DPO, qui juge s'il faut notifier la CNIL (sous 72 h selon le RGPD) et les personnes concernées.

**4. Vérifier qu'aucun usage frauduleux n'a eu lieu**
- Délimiter la fenêtre d'exposition, du premier commit contenant le secret (`4fc8af5`, le 30/11/2026) jusqu'à sa révocation.
- Analyser les journaux d'accès du stockage sur cette période (CloudTrail pour AWS, par exemple) : appels faits avec cette clé, adresses IP inconnues, volumes de téléchargement anormaux, création de ressources.
- Contrôler la facturation, car un pic peut trahir un usage détourné (minage, stockage).
- Pour la `SECRET_KEY` : rechercher dans les logs applicatifs des sessions incohérentes ou des comptes accédés de façon anormale.
- Vérifier qui a pu voir le dépôt : dépôt public ou non, forks, clones.

**5. Faut-il réécrire l'historique Git ?**

| | |
|---|---|
| **Avantages** | Le secret disparaît de l'historique : les futurs clones, les scanners et les curieux ne le trouvent plus. On évite aussi de le revoir à chaque scan gitleaks. |
| **Risques** | Tous les SHA de commits changent à partir du commit réécrit. Il faut forcer le push (`git push --force`) sur `main`, ce qui casse les clones et les branches de tout le monde. Les PR, les tags, les releases et les liens vers des commits sont désynchronisés. Les images déjà publiées (`sha-xxxxxxx`) ne correspondent plus à un commit existant. Une erreur de manipulation (`git filter-repo`, BFG) peut aussi détruire du travail. |
| **Ce que ça ne résout pas** | Le secret a déjà fuité : il reste dans les clones locaux, les forks, les caches de GitHub (vues de commits, PR), les logs de CI et les éventuels miroirs. **Seule la révocation protège réellement.** |

**Notre choix :** ne pas réécrire l'historique. Les secrets étant révoqués, ils ne valent plus rien, et la réécriture coûterait plus cher qu'elle ne rapporte. On documente plutôt leurs empreintes dans `.gitleaksignore` (étape 4). On ne réécrirait l'historique que pour un secret impossible à révoquer, ou pour des données personnelles qui ne doivent légalement plus être conservées.

### Étape 3 – Externaliser les secrets

- `app/config.py` : chaque valeur en dur est remplacée par `os.environ.get("NOM", "")`.
- Le secret d'environnement `SECRET_KEY` est ajouté dans GitHub (*Settings › Environments › production › Add secret*).
- `scripts/deploy.sh` passe la variable au conteneur avec `-e SECRET_KEY`. Sans valeur après le nom, Docker reprend celle de l'environnement du job, donc le secret n'apparaît ni dans la commande ni dans les logs.
- Dans `cd.yml` (job `deploy-production`) et `rollback.yml`, l'étape de déploiement reçoit le secret par `env: SECRET_KEY: ${{ secrets.SECRET_KEY }}`.

Les tests passent toujours (`pytest` : 9 tests réussis) et `ruff check` ne signale rien.

### Étape 4 – gitleaks en CI et en pre-commit

Le workflow `.github/workflows/security.yml` lance gitleaks sur tout l'historique (`fetch-depth: 0`) à chaque push et à chaque PR sur `main`.

**Le job échoue-t-il alors que les secrets ont été retirés ? Oui.** Gitleaks n'analyse pas seulement la dernière version des fichiers, mais **chaque commit de l'historique**. Or le commit `4fc8af5` contient toujours la clé : la retirer dans un nouveau commit ne modifie pas les commits passés. C'est d'ailleurs la raison pour laquelle un secret poussé doit être révoqué.

Puisque le secret est révoqué et que l'historique n'est pas réécrit (étape 2), son empreinte est ajoutée dans `.gitleaksignore`, avec la date de révocation en commentaire. Gitleaks l'ignore désormais, mais détectera toujours tout **nouveau** secret. Vérification en local : `gitleaks git -v` affiche `no leaks found`.

**Incident lors de la première PR :** le job a échoué sur `RAPPORT.md`, avec la règle `aws-access-token`. Le rapport recopiait l'identifiant de clé en clair, et l'action utilisait par défaut gitleaks 8.24.3, dont la règle AWS est plus large que celle de la 8.30.1 installée en local. Corrections :
- les valeurs sont masquées dans le rapport ;
- la version est fixée dans le workflow (`GITLEAKS_VERSION: 8.30.1`), la même que celle du hook pre-commit, pour avoir les mêmes règles partout ;
- l'empreinte de l'identifiant révoqué dans `config.py` est ajoutée au `.gitleaksignore`.

Leçon : un secret recopié dans la documentation est une fuite comme une autre, et le scanner l'a vu.

Un hook pre-commit (`.pre-commit-config.yaml`) lance gitleaks sur les fichiers indexés **avant** chaque commit. Le secret est ainsi bloqué sur le poste du développeur, avant même d'entrer dans l'historique. Test : commit d'un faux jeton `ghp_` suivi de 36 caractères.

Le commit est refusé, le jeton est détecté par la règle `github-pat` :

![alt text](captures/jour3-pre-commit-gitleaks.png)

Secret Protection et Push protection activés dans *Settings › Code security*. GitHub bloque alors côté serveur un push contenant un secret reconnu. C'est un deuxième filet si le hook local n'est pas installé.

![alt text](captures/jour3-secret-protection.png)

Les trois niveaux de protection se complètent :

| Niveau | Outil | Quand ? |
|---|---|---|
| Poste du développeur | Hook pre-commit gitleaks | Avant le commit : le secret n'entre jamais dans l'historique. |
| Serveur GitHub | Push protection | Au moment du push : utile si le hook n'est pas installé ou a été contourné (`--no-verify`). |
| Pipeline | Job `Secrets (gitleaks)` + Secret scanning | À chaque push et chaque PR, puis surveillance continue du dépôt (alertes). |

### Étape 5 – Durcir les workflows

Appliqué aux quatre workflows (`ci.yml`, `cd.yml`, `rollback.yml`, `security.yml`) :
- **`permissions: {}`** au niveau du workflow, puis uniquement les droits nécessaires job par job (`contents: read` partout, `packages: write` pour publier l'image, `packages: read` pour la déployer, `contents: write` seulement pour créer la release). Si une action est compromise, le jeton qu'elle reçoit ne peut presque rien faire.
- **`persist-credentials: false`** sur chaque `actions/checkout` : aucun job ne pousse sur le dépôt, donc le jeton n'est pas laissé dans `.git/config`, où une étape suivante pourrait le lire.
- **Épinglage par SHA de commit complet** de toutes les actions, avec la version en commentaire (ex. `actions/checkout@11d5960a… # v4.4.0`). Un tag comme `v4` peut être déplacé vers du code malveillant, alors qu'un SHA est immuable. Dependabot se charge ensuite de proposer les mises à jour.
- **Aucune commande `run:` n'utilise `${{ github.event... }}`** (vérifié par recherche dans `.github/`). Les valeurs externes, comme l'entrée `version` du rollback, passent par `env:` puis par `"$VERSION"`, ce qui évite l'injection de commandes shell.

### Étape 6 – Dependabot

Le fichier `.github/dependabot.yml` surveille chaque semaine trois écosystèmes :
- `pip` : `requirements.txt` ;
- `github-actions` : les actions épinglées par SHA ;
- `docker` : l'image de base `python:3.12-slim`.

Peu après le merge, Dependabot a ouvert 6 PR (non fusionnées à ce stade) :

![alt text](captures/jour3-dependabot-pr.png)

| PR | Mise à jour | Observation |
|---|---|---|
| #17 | Image `python` 3.12-slim → 3.15-slim | Saut de trois versions de Python. La CI est verte, mais elle teste en Python 3.11 et 3.12, pas dans l'image : il faudrait aligner la matrice de tests sur la version de l'image avant de fusionner. |
| #18 | `requests` 2.31.0 → 2.34.2 | Version mineure ; la 2.31.0 est concernée par des vulnérabilités connues. À fusionner en priorité. |
| #19 | `werkzeug` 3.0.3 → 3.1.9 | Version mineure, contient des correctifs de sécurité (le serveur de développement en particulier). |
| #20 | `pytest` 8.3.3 → 9.2.0 | Dépendance de développement uniquement (`deps-dev`), version majeure : sans impact sur la production. |
| #21 | `flask` 3.0.3 → 3.1.3 | **CI en échec.** Flask 3.1 exige Werkzeug 3.1 ou plus, alors que `requirements.txt` fixe encore Werkzeug 3.0.3 : l'installation échoue. Ces deux mises à jour doivent être faites ensemble. |
| #22 | `jinja2` 3.1.4 → 3.1.6 | Version corrective avec des correctifs de sécurité (bac à sable des templates). |

Ce que l'on retient :
- Dependabot ouvre **une PR par dépendance**, et chacune passe par la CI. Une mise à jour incompatible est donc détectée avant d'arriver sur `main`, comme le montre la #21.
- Une CI verte ne garantit pas tout : pour la #17, la CI ne teste pas la version de Python de l'image.
- On pourrait regrouper les mises à jour liées (option `groups` de `dependabot.yml`), par exemple Flask et Werkzeug, pour éviter ce genre de conflit.

## Jour 4 – DAST, non-régression, performance du pipeline
