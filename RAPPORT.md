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

## Jour 4 – DAST, non-régression, performance du pipeline
