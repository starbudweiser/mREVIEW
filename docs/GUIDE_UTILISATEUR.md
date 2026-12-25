# mREVIEW : guide de l'utilisateur (version 1.9.2)

mREVIEW sert à faire relire et annoter en direct une vidéo, un son, une image, un PDF ou une maquette par un client. Le client ouvre un lien dans son navigateur, ou dans l'appli. Il faut macOS 14 ou plus récent. Langues : français, anglais, espagnol, italien.

![Fenêtre principale](img/main-fr.png)

## Ajouter et ranger les documents

- Glissez des fichiers sur la fenêtre, ou cliquez sur **Document** (⌘N).
- **Projet** crée un dossier pour les documents à valider ensemble. Glissez-y les documents.
- Clic droit sur un document : renommer, changer l'état, déplacer, choisir le client, archiver, supprimer.
- Les archives ne sont jamais visibles du client.
- Une nouvelle version d'un document arrive par le panneau Premiere, le script Resolve ou le pont local. Les flèches en haut passent d'une version à l'autre.
- Supprimer un document ou une version retire ses retours de mREVIEW. Le fichier d'origine n'est pas effacé.

Formats : vidéo, audio, images, PDF, PSD et AI. Pour InDesign, XPress et les autres mises en page, exportez d'abord en PDF.

## Annoter

- Un clic sur le média pose une épingle. Avec l'outil zone, un glissé dessine une zone.
- Sur une vidéo, l'épingle appartient à une image précise. Sur un son, à un instant (ou à un passage avec une zone). Sur un PDF, à une page.
- Le texte saisi rejoint l'épingle sélectionnée. Sans sélection, une épingle est posée au centre, à l'image affichée.
- Le bouton Ouvert / Résolu change l'état d'un retour, la corbeille le supprime.
- Le micro dicte le commentaire. La reconnaissance se fait sur le Mac quand le modèle de la langue y est, sinon par le service en ligne d'Apple.

### Lecture

| Touche | Action |
| --- | --- |
| Espace | lecture / pause |
| ← → | une image (dix avec ⇧) |
| ↓ ↑ | retour précédent / suivant |

La barre de lecture règle la vitesse (0,25 à 2×), la boucle et le son.

### États d'un document

- **À reviewer** : pas encore de retour.
- **Reviewé** : quelqu'un d'autre que le prestataire a fait un retour.
- **Validé** ou **Rejeté** : décidé par le prestataire ou le client.

## Inviter un client

![Invitation](img/invite-fr.png)

1. Cliquez sur **Inviter** (⌘I).
2. Choisissez **Navigateur** ou **App cliente**.
3. Copiez le lien, ou montrez le QR code.

Le client voit le document, ou tout le projet qui le contient, et rien d'autre. Il reçoit une copie allégée des médias, chiffrée pendant le transport. Vos fichiers d'origine ne sont pas envoyés.

![Page du client](img/web-fr.png)

Dans le navigateur, le client donne un nom puis annote. Ses retours sont gardés si la connexion coupe. Avec l'appli : Fichier › **Rejoindre une session…** (⌘J).

### Client à distance

Sur le même réseau, rien à régler. Sinon, dans Réglages › Réseau :

- **Ouverture de port (UPnP)** : ouverte pendant la session, puis refermée. Désactivée par défaut.
- **Adresse publique** : votre nom de domaine, avec la redirection du port faite par vous.
- **Relais** : le petit serveur fourni (dossier `relay`), à héberger chez vous.

La fenêtre d'invitation dit si le lien marche depuis Internet. La page du navigateur est servie en http ; les médias et les retours restent chiffrés.

## Montage

- **Premiere Pro** 25.6 ou plus : Réglages › Intégrations › Installer, redémarrez Premiere, puis Fenêtre › Plug-ins UXP › mREVIEW.
- **DaVinci Resolve** et **After Effects** : Réglages › Intégrations › Afficher, puis copiez les scripts.
- **Exporter les marqueurs** (menu Fichier) : EDL, FCPXML, XML Premiere, script After Effects, CSV. Final Cut Pro passe par le FCPXML.
- **Agents IA** : serveur MCP dans `integrations/mcp` ; voir `integrations/LISEZMOI.md`. Le bouton **Envoyer** transmet vos retours à l'agent.

## Réglages

![Réglages](img/settings-fr.png)

Apparence claire, sombre ou automatique ; Dock, barre de menus ou les deux ; lancement à l'ouverture de session ; nom visible du client ; mises à jour. L'onglet Réseau règle aussi la taille de la copie locale côté client.

## Licence

MIT, fourni en l'état, sans garantie. Code : [github.com/starbudweiser/mREVIEW](https://github.com/starbudweiser/mREVIEW). Soutien facultatif : [GitHub Sponsors](https://github.com/sponsors/starbudweiser).
