# Présentation (modèle)

Dépôt modèle pour écrire une présentation en AsciiDoc, rendue en reveal.js avec les thèmes maison.
On écrit `presentation.adoc` ; on présente `dist/presentation.html`, un fichier unique qui s'ouvre dans n'importe quel navigateur.

## Démarrer une nouvelle présentation

1. Sur GitHub : **Use this template** → nouveau dépôt.
2. Le cloner, puis lancer **une fois** :

   ```bat
   setup.cmd
   ```

   Ce script installe un Node.js portable (sans droits administrateur) et télécharge les thèmes dans `node_modules/`.
3. Ouvrir le dossier dans VSCodium.
4. Optionnel : activer la CI GitHub, voir [docs/CI.md](docs/CI.md). Sans elle, tout se fait en local.

## Au quotidien

| Je veux… | Commande (ou tâche VSCodium) |
|---|---|
| voir mes slides en direct pendant que j'écris | `npm run dev` (tâche « Slides: live preview ») |
| obtenir le fichier à présenter | `npm run bundle` → `dist/presentation.html` |
| connaître les thèmes disponibles | `npm run themes` |

Dans un autre terminal que celui de VSCodium : `. .\tools\env.ps1` (PowerShell) ou `tools\env.cmd` (cmd) d'abord.

Le thème se choisit dans l'en-tête du `.adoc` : `:slides-theme: iolas-luge`.
Les images vont dans `images/`.
Plusieurs présentations dans le même dépôt : un `.adoc` par présentation à la racine, chacun commençant par `= Titre`.

## Les thèmes : d'où ils viennent, comment ils bougent

Les thèmes et l'outil `slides` ne sont **pas** copiés ici : ils viennent du dépôt `slides-themes`, installé dans `node_modules/` comme un paquet npm.

- `package.json` dit **quelles versions sont acceptées** : `#semver:^1.1.0` = toute version 1.x.y à partir de la 1.1.0, jamais la 2.
- `package-lock.json` dit **laquelle est installée**, au commit près. C'est lui qui garantit que tout le monde (collègues, CI, vous dans deux ans) obtient exactement le même rendu.
- Une nouvelle version des thèmes **n'arrive jamais toute seule**. Pour la prendre :

  ```bat
  npm update @iolas/slides-themes
  ```

  puis vérifier avec `npm run dev`, et commiter `package.json` + `package-lock.json`.
- Passer à une version majeure (rupture annoncée dans le changelog des thèmes) :

  ```bat
  npm install "github:MathieuR-Iolas/asciidoc-slides-themes#semver:^2.0.0"
  ```

## Archiver ce qu'on a présenté

Le plus simple : ranger `dist/presentation.html` avec ses supports (drive…). Il ne dépend plus de rien.

Avec la CI (optionnelle), un tag (`git tag 2026-12-luge`, puis `git push --tags`) crée une release GitHub avec le fichier unique attaché.

> **La CI est en veille tant que le secret `SLIDES_THEMES_TOKEN` n'est pas configuré dans le dépôt.**
> Pour l'activer, et quand le jeton expire : [docs/CI.md](docs/CI.md).

## Accès au dépôt des thèmes (privé)

Les thèmes sont dans [MathieuR-Iolas/asciidoc-slides-themes](https://github.com/MathieuR-Iolas/asciidoc-slides-themes), dépôt privé.
npm les récupère avec git, donc avec **les identifiants git du poste**.

- Usage personnel pour l'instant. Pour partager avec d'autres personnes, le dépôt des thèmes sera transféré vers une organisation GitHub, dont elles seront membres.
- En local, rien d'autre à faire : Git Credential Manager (installé avec Git for Windows) demande la connexion GitHub la première fois.
- **Plusieurs comptes GitHub sur le poste** (pro et perso) : indiquer à git quel compte utiliser pour ces dépôts, une fois pour toutes :

  ```bat
  git config --global credential.https://github.com/MathieuR-Iolas.username <votre-compte-github>
  ```

  La règle ne s'applique qu'aux adresses `github.com/MathieuR-Iolas/…`.
- En CI : un secret `SLIDES_THEMES_TOKEN` par dépôt de présentation, voir [docs/CI.md](docs/CI.md).
