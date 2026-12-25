"""mREVIEW, document « Guide de l'utilisateur » (FR | EN)."""
from socle_pdf import *

d = Doc("guide", ("Guide de l'utilisateur", "User guide"), "cover-guide.jpg")
d.cover(("Ajouter des documents, inviter un client, recueillir et traiter ses retours.",
         "Add documents, invite a client, collect and handle the feedback."))
d.toc()
S1, S2, S3, S4, S5 = ("Démarrer", "Start"), ("Retours", "Feedback"), ("Client", "Client"), ("Montage", "Editing"), ("Réglages", "Settings")

d.opener("1", ("Prise en main", "Getting started"), ("La fenêtre, les documents, leur rangement.", "The window, your documents and how they are filed."), "start.jpg", S1)
d.add(title(S1, ("La fenêtre principale", "The main window")) +
      shot_marked("main", [(7.5, 40), (31, 3.8), (50, 45), (91, 25), (97.5, 3.6)],
                  [("Documents, rangés par client et par projet.", "Documents, grouped by client and project."),
                   ("État du document : un clic pour décider.", "Document status: click to decide."),
                   ("Média, épingles et zones.", "Media, pins and zones."),
                   ("Fil des retours.", "Feedback thread."),
                   ("Inviter un client.", "Invite a client.")]), S1)

d.add(title(S1, ("Ajouter et ranger", "Add and file documents")) +
      steps([("<b>Ajouter.</b> Glissez des fichiers sur la fenêtre, ou cliquez <b>Document</b> (⌘N).", "<b>Add.</b> Drop files on the window, or click <b>Document</b> (⌘N)."),
             ("<b>Grouper.</b> <b>Projet</b> crée un dossier pour les documents à valider ensemble. Glissez-y les documents.", "<b>Group.</b> <b>Project</b> creates a folder for documents to be approved together. Drag documents into it."),
             ("<b>Attribuer un client.</b> Clic droit sur un document ou un projet › Client.", "<b>Set a client.</b> Right-click a document or a project › Client."),
             ("<b>Archiver.</b> Clic droit › Archiver. Les archives ne sont pas visibles du client.", "<b>Archive.</b> Right-click › Archive. The client never sees archives.")]) +
      h3(("Les versions", "Versions")) +
      text("Une nouvelle version d'un document arrive par le panneau Premiere, le script Resolve ou le pont local. Les flèches en haut passent d'une version à l'autre.",
           "A new version of a document arrives through the Premiere panel, the Resolve script or the local bridge. The arrows at the top move between versions.") +
      note(("Supprimer un document ou une version retire ses retours de mREVIEW. Le fichier d'origine n'est jamais effacé.",
            "Deleting a document or a version removes its feedback from mREVIEW. The original file is never erased.")), S1)

d.opener("2", ("Annoter", "Annotating"), ("Épingles, zones, réponses et états.", "Pins, zones, replies and statuses."), "review.jpg", S2, right=True)
d.add(title(S2, ("Poser un retour", "Leave feedback")) +
      steps([("<b>Épingle</b> : un clic sur le média. <b>Zone</b> : choisissez l'outil zone et glissez.", "<b>Pin</b>: click the media. <b>Zone</b>: pick the zone tool and drag."),
             ("<b>Écrire.</b> Le texte saisi rejoint l'épingle sélectionnée. Sans sélection, une épingle est posée au centre, à l'image affichée.", "<b>Write.</b> Your text joins the selected pin. With nothing selected, a pin is placed in the middle, on the current frame."),
             ("<b>Traiter.</b> Le bouton Ouvert / Résolu change l'état du retour. La corbeille le supprime.", "<b>Handle.</b> The Open / Resolved button changes a note's status. The trash button deletes it."),
             ("<b>Dicter.</b> Le micro écrit ce que vous dites, sur le Mac quand le modèle de la langue y est, sinon par la reconnaissance en ligne d'Apple.", "<b>Dictate.</b> The microphone types what you say, on the Mac when the language model is there, otherwise through Apple's online recognition.")]) +
      table((["Média", "Ce que vise un retour"], ["Media", "What a note points at"]),
            [(["Vidéo", "une image précise"], ["Video", "one exact frame"]),
             (["Audio", "un instant, ou un passage (zone)"], ["Audio", "a moment, or a passage (zone)"]),
             (["PDF", "une page"], ["PDF", "a page"]),
             (["Image, PSD, AI", "un point ou une zone"], ["Image, PSD, AI", "a point or an area"])]), S2)

d.add(title(S2, ("Lecture et états", "Playback and statuses")) +
      table((["Touche", "Action"], ["Key", "Action"]),
            [(["<kbd>Espace</kbd>", "lecture / pause"], ["<kbd>Space</kbd>", "play / pause"]),
             (["<kbd>←</kbd> <kbd>→</kbd>", "une image ; avec <kbd>⇧</kbd>, dix"], ["<kbd>←</kbd> <kbd>→</kbd>", "one frame; with <kbd>⇧</kbd>, ten"]),
             (["<kbd>↓</kbd> <kbd>↑</kbd>", "retour précédent / suivant"], ["<kbd>↓</kbd> <kbd>↑</kbd>", "previous / next note"])]) +
      text("La barre de lecture règle aussi la vitesse (0,25 à 2×), la boucle et le son, et peut se réduire.", "The player bar also sets speed (0.25 to 2×), loop and sound, and can be collapsed.") +
      h3(("Les quatre états", "The four statuses")) +
      bullets([("<b>À reviewer</b> : pas encore de retour.", "<b>To review</b>: no feedback yet."),
               ("<b>Reviewé</b> : quelqu'un d'autre que le prestataire a fait un retour.", "<b>Reviewed</b>: someone other than the provider has left feedback."),
               ("<b>Validé</b> ou <b>Rejeté</b> : décidé par le prestataire ou le client, avec une ligne dans le fil.", "<b>Approved</b> or <b>Rejected</b>: decided by the provider or the client, recorded in the thread.")]), S2)

d.opener("3", ("Inviter un client", "Inviting a client"), ("Lien, QR code, navigateur ou appli.", "Link, QR code, browser or app."), "invite.jpg", S3)
d.add(title(S3, ("La fenêtre d'invitation", "The invitation window")) +
      shot("invite", ("Code de session, lien, QR code, et la mention de ce que le lien permet. Adresse fictive.", "Session code, link, QR code and a line saying where the link works. Fictitious address."), width="88%") +
      text(["Cliquez <b>Inviter</b> (⌘I). Choisissez <b>Navigateur</b> ou <b>App cliente</b>, puis copiez le lien. Le client voit le document, ou tout son projet, et rien d'autre."],
           ["Click <b>Invite</b> (⌘I). Choose <b>Browser</b> or <b>Client app</b>, then copy the link. The client sees the document, or its whole project, and nothing else."]), S3)

d.add(title(S3, ("Ce que voit le client", "What the client sees")) +
      shot("web", ("Page du navigateur : le client donne un nom, puis annote. « Suivez-moi » le fait suivre votre lecture.",
                   "Browser page: the client enters a name, then annotates. “Follow me” keeps them on your playback."), width="80%") +
      bullets([("Ses retours sont gardés si la connexion coupe, et envoyés au retour.", "Feedback is kept if the connection drops, and sent when it returns."),
               ("Avec l'appli : menu Fichier › <b>Rejoindre une session…</b> (⌘J), puis collez le lien.", "With the app: File menu › <b>Join a session…</b> (⌘J), then paste the link.")]), S3)

d.add(title(S3, ("Depuis Internet", "Over the Internet")) +
      text(["Sur le même réseau, rien à régler. Pour un client à distance, trois possibilités dans Réglages › Réseau.",
            "La fenêtre d'invitation dit si le lien marche depuis Internet."],
           ["On the same network there is nothing to set up. For a remote client, Settings › Network offers three options.",
            "The invitation window tells you whether the link works from the Internet."], tags=True) +
      cards([("Ouverture de port (UPnP)", "mREVIEW ouvre le port sur la box le temps de la session, puis le referme. Désactivée par défaut.", "Port opening (UPnP)", "mREVIEW opens the router port for the session, then closes it. Off by default."),
             ("Adresse publique", "Saisissez votre nom de domaine et redirigez le port vous-même.", "Public address", "Enter your domain name and forward the port yourself."),
             ("Relais", "Un petit serveur fourni avec l'appli, à héberger chez vous. Il ne voit que des trames chiffrées.", "Relay", "A small server shipped with the app, hosted by you. It only sees encrypted frames.")], cols=3), S3)

d.opener("4", ("Vers le montage", "Back to the edit"), ("Panneau Premiere, scripts, export de marqueurs.", "Premiere panel, scripts, marker export."), "tools.jpg", S4, right=True)
d.add(title(S4, ("Les intégrations", "Integrations")) +
      shot_side("integrations",
                "<p><b>Premiere Pro</b> (25.6 ou plus) : Réglages › Intégrations › Installer, redémarrez Premiere, puis Fenêtre › Plug-ins UXP › mREVIEW. Envoyez la séquence, lisez les commentaires, répondez.</p><p><b>Resolve, After Effects</b> : bouton Afficher, puis copiez les scripts dans le dossier de scripts du logiciel.</p>",
                "<p><b>Premiere Pro</b> (25.6 or later): Settings › Integrations › Install, restart Premiere, then Window › UXP Plugins › mREVIEW. Send the sequence, read comments, reply.</p><p><b>Resolve, After Effects</b>: click Show, then copy the scripts into the application's script folder.</p>", width="58mm"), S4)

d.add(title(S4, ("Exporter les marqueurs", "Export markers")) +
      text("Menu Fichier › <b>Exporter les marqueurs</b>, pour la version affichée.", "File menu › <b>Export Markers</b>, for the version on screen.") +
      table((["Format", "Pour"], ["Format", "For"]),
            [(["EDL", "DaVinci Resolve"], ["EDL", "DaVinci Resolve"]),
             (["FCPXML", "Final Cut Pro"], ["FCPXML", "Final Cut Pro"]),
             (["XML", "Premiere Pro"], ["XML", "Premiere Pro"]),
             (["Script .jsx", "After Effects"], [".jsx script", "After Effects"]),
             (["CSV", "tableur"], ["CSV", "spreadsheets"])]) +
      h3(("Agents IA", "AI agents")) +
      text("Le serveur MCP fourni (<code>integrations/mcp</code>) permet à un agent de publier un document, de lire les retours et d'y répondre. Le bouton <b>Envoyer</b> du fil lui transmet les vôtres. L'installation est décrite dans <code>integrations/LISEZMOI.md</code>.",
           "The bundled MCP server (<code>integrations/mcp</code>) lets an agent publish a document, read the feedback and reply. The thread's <b>Send</b> button hands yours over. Setup is described in <code>integrations/LISEZMOI.md</code>."), S4)

d.opener("5", ("Réglages", "Settings"), ("Apparence, présence, réseau.", "Appearance, presence, network."), "start.jpg", S5)
d.add(title(S5, ("Général", "General")) +
      shot_side("settings",
                "<p>Apparence claire, sombre ou automatique. Icône dans le Dock, la barre de menus ou les deux : avec la barre de menus, fermer la fenêtre ne quitte pas l'appli.</p><p>Lancement à l'ouverture de session, nom visible du client, mises à jour.</p>",
                "<p>Light, dark or automatic appearance. Icon in the Dock, the menu bar or both: with the menu bar, closing the window keeps the app running.</p><p>Launch at login, the name your client sees, updates.</p>", width="62mm"), S5)
d.add(title(S5, ("Réseau", "Network")) +
      shot_side("network",
                "<p>Mode de connexion, relais, serveurs STUN, proxy, ports, UPnP, adresse publique.</p><p>Plus bas : la taille maximale de la copie locale, quand vous êtes le client.</p>",
                "<p>Connection mode, relay, STUN servers, proxy, ports, UPnP, public address.</p><p>Further down: the size limit of the local copy, for when you are the client.</p>", width="62mm"), S5)

d.chapter("6", ("Licence et soutien", "License and support"))
d.add(title(("Licence", "License"), ("Libre et gratuit", "Free and open source")) +
      identity("mREVIEW fait partie du DESKTOP MAC TOOLKIT.", "mREVIEW is part of the DESKTOP MAC TOOLKIT.") +
      text(["mREVIEW est publié sous <b>licence MIT</b>, en l'état et sans garantie : github.com/starbudweiser/mREVIEW. Soutien facultatif : github.com/sponsors/starbudweiser."],
           ["mREVIEW is released under the <b>MIT license</b>, as is and without warranty: github.com/starbudweiser/mREVIEW. Optional support: github.com/sponsors/starbudweiser."], tags=True),
      ("Licence", "License"))
