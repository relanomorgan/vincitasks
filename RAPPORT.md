# Rapport de TP – CI/CD M1

Nom(s) : RELANO Morgan
Dépôt : https://github.com/relanomorgan/vincitasks

## Jour 1 – Contrôle des changements et premier pipeline

- Règles de protection choisies et justification :

La règle cible toutes les branches pour une sécurité maximale.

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

- Résultat du test de PR et analyse du job :

`Current runner version: '2.338.2'
Runner Image Provisioner
Operating System
Runner Image
GITHUB_TOKEN Permissions
Secret source: Actions
Cache mode: write
Prepare workflow directory
Prepare all required actions
Getting action download info
Download action repository 'actions/checkout@v4' (SHA:11d5960a326750d5838078e36cf38b85af677262)
Download action repository 'actions/setup-python@v5' (SHA:a26af69be951a213d495a4c3e4e4022e16d87065)
Complete job name: test
1s
Run actions/checkout@v4
Syncing repository: relanomorgan/vincitasks
Getting Git version info
Temporarily overriding HOME='/home/runner/work/_temp/239fd564-7a0f-47cf-a2bb-52a932d73d13' before making global git config changes
Adding repository directory to the temporary git global config as a safe directory
/usr/bin/git config --global --add safe.directory /home/runner/work/vincitasks/vincitasks
Deleting the contents of '/home/runner/work/vincitasks/vincitasks'
Initializing the repository
Disabling automatic garbage collection
Setting up auth
Fetching the repository
Determining the checkout info
/usr/bin/git sparse-checkout disable
/usr/bin/git config --local --unset-all extensions.worktreeConfig
Checking out the ref
/usr/bin/git log -1 --format=%H
5cd4a220f148e8eaab8a3745f3e247f09142347a
0s
Run actions/setup-python@v5
Installed versions
4s
Run pip install -r requirements-dev.txt
Collecting Flask==3.0.3 (from -r /home/runner/work/vincitasks/vincitasks/requirements.txt (line 1))
  Downloading flask-3.0.3-py3-none-any.whl.metadata (3.2 kB)
Collecting Werkzeug==3.0.3 (from -r /home/runner/work/vincitasks/vincitasks/requirements.txt (line 2))
  Downloading werkzeug-3.0.3-py3-none-any.whl.metadata (3.7 kB)
Collecting Jinja2==3.1.4 (from -r /home/runner/work/vincitasks/vincitasks/requirements.txt (line 3))
  Downloading jinja2-3.1.4-py3-none-any.whl.metadata (2.6 kB)
Collecting gunicorn==22.0.0 (from -r /home/runner/work/vincitasks/vincitasks/requirements.txt (line 4))
  Downloading gunicorn-22.0.0-py3-none-any.whl.metadata (4.4 kB)
Collecting PyYAML==6.0.2 (from -r /home/runner/work/vincitasks/vincitasks/requirements.txt (line 5))
  Downloading PyYAML-6.0.2-cp312-cp312-manylinux_2_17_x86_64.manylinux2014_x86_64.whl.metadata (2.1 kB)
Collecting requests==2.31.0 (from -r /home/runner/work/vincitasks/vincitasks/requirements.txt (line 6))
  Downloading requests-2.31.0-py3-none-any.whl.metadata (4.6 kB)
Collecting pytest==8.3.3 (from -r requirements-dev.txt (line 2))
  Downloading pytest-8.3.3-py3-none-any.whl.metadata (7.5 kB)
Collecting ruff==0.7.4 (from -r requirements-dev.txt (line 3))
  Downloading ruff-0.7.4-py3-none-manylinux_2_17_x86_64.manylinux2014_x86_64.whl.metadata (25 kB)
Collecting itsdangerous>=2.1.2 (from Flask==3.0.3->-r /home/runner/work/vincitasks/vincitasks/requirements.txt (line 1))
  Downloading itsdangerous-2.2.0-py3-none-any.whl.metadata (1.9 kB)
Collecting click>=8.1.3 (from Flask==3.0.3->-r /home/runner/work/vincitasks/vincitasks/requirements.txt (line 1))
  Downloading click-8.5.1-py3-none-any.whl.metadata (2.6 kB)
Collecting blinker>=1.6.2 (from Flask==3.0.3->-r /home/runner/work/vincitasks/vincitasks/requirements.txt (line 1))
  Downloading blinker-1.9.0-py3-none-any.whl.metadata (1.6 kB)
Collecting MarkupSafe>=2.1.1 (from Werkzeug==3.0.3->-r /home/runner/work/vincitasks/vincitasks/requirements.txt (line 2))
  Downloading markupsafe-3.0.4-cp312-cp312-manylinux2014_x86_64.manylinux_2_17_x86_64.manylinux_2_28_x86_64.whl.metadata (2.7 kB)
Collecting packaging (from gunicorn==22.0.0->-r /home/runner/work/vincitasks/vincitasks/requirements.txt (line 4))
  Downloading packaging-26.4-py3-none-any.whl.metadata (3.5 kB)
Collecting charset-normalizer<4,>=2 (from requests==2.31.0->-r /home/runner/work/vincitasks/vincitasks/requirements.txt (line 6))
  Downloading charset_normalizer-3.5.3-cp312-cp312-manylinux1_x86_64.manylinux_2_28_x86_64.manylinux_2_5_x86_64.whl.metadata (43 kB)
Collecting idna<4,>=2.5 (from requests==2.31.0->-r /home/runner/work/vincitasks/vincitasks/requirements.txt (line 6))
  Downloading idna-3.20-py3-none-any.whl.metadata (7.2 kB)
Collecting urllib3<3,>=1.21.1 (from requests==2.31.0->-r /home/runner/work/vincitasks/vincitasks/requirements.txt (line 6))
  Downloading urllib3-2.8.0-py3-none-any.whl.metadata (7.4 kB)
Collecting certifi>=2017.4.17 (from requests==2.31.0->-r /home/runner/work/vincitasks/vincitasks/requirements.txt (line 6))
  Downloading certifi-2026.11.20-py3-none-any.whl.metadata (2.5 kB)
Collecting iniconfig (from pytest==8.3.3->-r requirements-dev.txt (line 2))
  Downloading iniconfig-2.3.1-py3-none-any.whl.metadata (2.8 kB)
Collecting pluggy<2,>=1.5 (from pytest==8.3.3->-r requirements-dev.txt (line 2))
  Downloading pluggy-1.7.0-py3-none-any.whl.metadata (5.0 kB)
Downloading flask-3.0.3-py3-none-any.whl (101 kB)
Downloading werkzeug-3.0.3-py3-none-any.whl (227 kB)
Downloading jinja2-3.1.4-py3-none-any.whl (133 kB)
Downloading gunicorn-22.0.0-py3-none-any.whl (84 kB)
Downloading PyYAML-6.0.2-cp312-cp312-manylinux_2_17_x86_64.manylinux2014_x86_64.whl (767 kB)
   ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 767.5/767.5 kB 95.0 MB/s  0:00:00
Downloading requests-2.31.0-py3-none-any.whl (62 kB)
Downloading pytest-8.3.3-py3-none-any.whl (342 kB)
Downloading ruff-0.7.4-py3-none-manylinux_2_17_x86_64.manylinux2014_x86_64.whl (11.1 MB)
   ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 11.1/11.1 MB 184.1 MB/s  0:00:00
Downloading charset_normalizer-3.5.3-cp312-cp312-manylinux1_x86_64.manylinux_2_28_x86_64.manylinux_2_5_x86_64.whl (257 kB)
Downloading idna-3.20-py3-none-any.whl (69 kB)
Downloading pluggy-1.7.0-py3-none-any.whl (27 kB)
Downloading urllib3-2.8.0-py3-none-any.whl (135 kB)
Downloading blinker-1.9.0-py3-none-any.whl (8.5 kB)
Downloading certifi-2026.11.20-py3-none-any.whl (127 kB)
Downloading click-8.5.1-py3-none-any.whl (126 kB)
Downloading itsdangerous-2.2.0-py3-none-any.whl (16 kB)
Downloading markupsafe-3.0.4-cp312-cp312-manylinux2014_x86_64.manylinux_2_17_x86_64.manylinux_2_28_x86_64.whl (22 kB)
Downloading iniconfig-2.3.1-py3-none-any.whl (7.6 kB)
Downloading packaging-26.4-py3-none-any.whl (140 kB)
Installing collected packages: urllib3, ruff, PyYAML, pluggy, packaging, MarkupSafe, itsdangerous, iniconfig, idna, click, charset-normalizer, certifi, blinker, Werkzeug, requests, pytest, Jinja2, gunicorn, Flask

Successfully installed Flask-3.0.3 Jinja2-3.1.4 MarkupSafe-3.0.4 PyYAML-6.0.2 Werkzeug-3.0.3 blinker-1.9.0 certifi-2026.11.20 charset-normalizer-3.5.3 click-8.5.1 gunicorn-22.0.0 idna-3.20 iniconfig-2.3.1 itsdangerous-2.2.0 packaging-26.4 pluggy-1.7.0 pytest-8.3.3 requests-2.31.0 ruff-0.7.4 urllib3-2.8.0
0s
Run ruff check .
All checks passed!
1s
Run pytest --junitxml=rapport-tests.xml
============================= test session starts ==============================
platform linux -- Python 3.12.16, pytest-8.3.3, pluggy-1.7.0
rootdir: /home/runner/work/vincitasks/vincitasks
collected 9 items

tests/test_tasks.py .........                                            [100%]

- generated xml file: /home/runner/work/vincitasks/vincitasks/rapport-tests.xml -
============================== 9 passed in 0.10s ===============================
0s
Post job cleanup.
(node:2422) [DEP0040] DeprecationWarning: The `punycode` module is deprecated. Please use a userland alternative instead.
(Use `node --trace-deprecation ...` to show where the warning was created)
0s
Post job cleanup.
/usr/bin/git version
git version 2.56.1
Temporarily overriding HOME='/home/runner/work/_temp/0484f673-9390-449c-bb4d-dd5a841ee9cb' before making global git config changes
Adding repository directory to the temporary git global config as a safe directory
/usr/bin/git config --global --add safe.directory /home/runner/work/vincitasks/vincitasks
/usr/bin/git config --local --name-only --get-regexp core\.sshCommand
/usr/bin/git submodule foreach --recursive sh -c "git config --local --name-only --get-regexp 'core\.sshCommand' && git config --local --unset-all 'core.sshCommand' || :"
/usr/bin/git config --local --name-only --get-regexp http\.https\:\/\/github\.com\/\.extraheader
http.https://github.com/.extraheader
/usr/bin/git config --local --unset-all http.https://github.com/.extraheader
/usr/bin/git submodule foreach --recursive sh -c "git config --local --name-only --get-regexp 'http\.https\:\/\/github\.com\/\.extraheader' && git config --local --unset-all 'http.https://github.com/.extraheader' || :"
/usr/bin/git config --local --name-only --get-regexp ^includeIf\.gitdir:
/usr/bin/git submodule foreach --recursive git config --local --show-origin --name-only --get-regexp remote.origin.url
0s
Cleaning up orphan processes
Warning: Node.js 20 is deprecated. The following actions target Node.js 20 but are being forced to run on Node.js 24: actions/checkout@v4, actions/setup-python@v5. For more information see: https://github.blog/changelog/2025-09-19-deprecation-of-node-20-on-github-actions-runners/`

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

- Difficultés rencontrées : X

## Jour 2 – Build, versionnement et déploiement continu

## Jour 3 – Sécurité dans le pipeline (secrets, SAST, SCA)

## Jour 4 – DAST, non-régression, performance du pipeline
