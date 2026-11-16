# CI : activer la construction sur GitHub (optionnel)

Pour présenter, la CI n'est **pas nécessaire** : `npm run bundle` en local produit `dist/presentation.html`.

La CI sert à :

- reconstruire le fichier unique à chaque push et le garder en artefact téléchargeable ;
- sur un tag (`git tag 2026-12-luge` puis `git push --tags`), créer une release GitHub avec le fichier présenté attaché : l'archive de ce qui a été montré.

## Pourquoi un secret

Les thèmes viennent du dépôt **privé** [MathieuR-Iolas/asciidoc-slides-themes](https://github.com/MathieuR-Iolas/asciidoc-slides-themes).
La CI de ce dépôt n'a pas le droit de le lire : il lui faut un jeton en lecture, rangé dans le secret `SLIDES_THEMES_TOKEN`.

- **Sans le secret**, la CI ne fait rien et ne signale pas d'échec. Le job `bundle` apparaît « skipped », avec une note « CI disabled ».
- **Les secrets ne sont pas recopiés** par « Use this template » : chaque dépôt de présentation qui veut la CI doit recevoir le sien.

## Mise en place (une fois par dépôt de présentation)

### 1. Créer le jeton

GitHub → photo de profil (en haut à droite) → **Settings** → tout en bas du menu de gauche, **Developer settings** → **Personal access tokens** → **Fine-grained tokens** → **Generate new token**.

En haut du formulaire :

| Champ | Valeur |
|---|---|
| Token name | `slides-themes read – <nom de la présentation>` |
| Resource owner | `MathieuR-Iolas` |
| Expiration | au choix (90 jours, 1 an…) ; noter la date |
| Repository access | **Only select repositories**, puis choisir `asciidoc-slides-themes` (et lui seul) |

Section **Permissions**, onglet **Repositories** :

1. Cliquer sur **+ Add permissions**.
2. Dans la liste (champ *Search* pour filtrer), cocher **Contents**, puis fermer la liste.
3. Sur la ligne **Contents** ajoutée, laisser ou mettre **Access: Read-only**.

La ligne **Metadata** (*Required*, Read-only) s'ajoute d'elle-même : la laisser.
Résultat attendu : onglet *Repositories* à **2** permissions (Contents et Metadata, toutes deux en Read-only), onglet *Account* à **0**. Rien d'autre.

En bas : **Generate token**, puis copier le jeton affiché (`github_pat_…`) : il n'est montré qu'une fois.

> **Usage personnel pour l'instant.** Ce montage suppose que les présentations sont sur le même compte que le dépôt des thèmes (`MathieuR-Iolas`).
> Pour partager avec d'autres personnes, la cible est de **transférer le dépôt des thèmes vers une organisation GitHub** (Settings → Transfer). Les collègues y sont alors membres, en lecture seule, et peuvent créer leur propre jeton fine-grained avec l'organisation comme *Resource owner*. GitHub redirige l'ancienne adresse, donc les présentations existantes continuent de s'installer ; on mettra à jour leur dépendance au fil de l'eau.

### 2. Le ranger dans le dépôt de la présentation

Dépôt de la présentation → **Settings** → **Secrets and variables** → **Actions** → **New repository secret** :

- Name : `SLIDES_THEMES_TOKEN`
- Secret : le jeton copié

### 3. Vérifier

Onglet **Actions** → workflow **Slides** → **Run workflow**.
Le job `bundle` doit passer au vert, et l'artefact `slides` contient le fichier unique.

## Le jeton est refusé

L'étape *Access to the private themes repository* échoue avec « No access to MathieuR-Iolas/asciidoc-slides-themes » : GitHub refuse le jeton.
Les causes habituelles :

- jeton créé en étant **connecté avec un autre compte GitHub** (perso au lieu de pro) : il ne voit pas le dépôt des thèmes ;
- *Repository access* laissé sur **Public repositories**, la valeur par défaut, qui exclut un dépôt privé ;
- permission **Contents** absente ;
- secret mal collé : une partie du jeton seulement, ou le nom du jeton au lieu de sa valeur `github_pat_…`.

Corriger le jeton, ou en créer un nouveau, mettre à jour le secret, puis **Run workflow**.

## Quand le jeton expire

La CI échoue à l'étape `npm ci`, avec une erreur d'accès au dépôt des thèmes (`Authentication failed`, `Repository not found`, ou `128`).
C'est normal : régénérer le jeton (bouton **Regenerate token** sur la page du jeton), puis mettre à jour le secret `SLIDES_THEMES_TOKEN` avec la nouvelle valeur.

Pour couper la CI d'une présentation, il suffit de supprimer le secret.
