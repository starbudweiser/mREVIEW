"""mREVIEW, document « Présentation » (FR | EN)."""
from socle_pdf import *

d = Doc("presentation", ("Présentation", "Overview"), "cover-presentation.jpg")
d.cover(("Faire relire vidéos, sons, images, PDF et maquettes à un client, en direct, depuis son Mac.",
         "Have a client review video, audio, images, PDFs and design files live, from your Mac."))
d.toc()

d.opener("1", ("Le principe", "The idea"),
         ("Vous invitez, le client annote, vous voyez ses retours arriver.",
          "You invite, the client annotates, and you watch the feedback arrive."),
         "invite.jpg", ("Présentation", "Overview"))

d.add(title(("Présentation", "Overview"), ("Ce que fait mREVIEW", "What mREVIEW does")) +
      cards([("Une session entre deux", "Vous envoyez un lien ou un QR code. Le client l'ouvre dans son navigateur ou dans l'appli. Épingles, réponses et position de lecture circulent en direct.",
              "A session between two people", "You send a link or a QR code. The client opens it in a browser or in the app. Pins, replies and playback position travel live."),
             ("Vos originaux restent chez vous", "Le client reçoit une copie allégée de chaque document partagé, chiffrée pendant le transport. Aucun service d'hébergement entre vous.",
              "Your originals stay with you", "The client receives a lighter copy of each shared document, encrypted in transit. No hosting service sits between you."),
             ("Des retours précis", "Une épingle sur une vidéo appartient à une image. Sur un son, à un instant ou à un passage. Sur un PDF, à une page.",
              "Precise feedback", "A pin on a video belongs to one frame. On audio, to a moment or a passage. On a PDF, to a page."),
             ("Vers le montage", "Panneau Premiere Pro, scripts DaVinci Resolve et After Effects, export de marqueurs.",
              "Back to the edit", "Premiere Pro panel, DaVinci Resolve and After Effects scripts, marker export.")]),
      ("Présentation", "Overview"))

d.add(title(("Fenêtre", "Window"), ("Tout sur un écran", "Everything on one screen")) +
      shot("main", ("Les documents à gauche, rangés par client, le média au centre, les retours à droite. Données de démonstration.",
                    "Documents on the left, grouped by client, media in the middle, feedback on the right. Demo data.")),
      ("Présentation", "Overview"))

d.opener("2", ("Côté client", "On the client side"),
         ("Rien à installer : la page de review s'ouvre dans le navigateur.",
          "Nothing to install: the review page opens in the browser."),
         "review.jpg", ("Client", "Client"), right=True)

d.add(title(("Client", "Client"), ("La page de review", "The review page")) +
      shot("web", ("La page reçue par le client : mêmes épingles, mêmes numéros, même fil.",
                   "The page your client gets: same pins, same numbers, same thread."), width="92%"),
      ("Client", "Client"))

d.opener("3", ("En bref", "At a glance"),
         ("La fiche technique et les limites connues.", "Technical facts and known limits."),
         "tools.jpg", ("En bref", "At a glance"))

d.add(title(("En bref", "At a glance"), ("Fiche technique", "Facts and limits")) +
      table((["Sujet", "Détail"], ["Topic", "Detail"]),
            [(["Version", "1.9.2 · licence MIT"], ["Version", "1.9.2 · MIT license"]),
             (["Système", "macOS 14 ou plus récent"], ["System", "macOS 14 or later"]),
             (["Langues", "français, anglais, espagnol, italien"], ["Languages", "French, English, Spanish, Italian"]),
             (["Médias", "vidéo, audio, images, PDF, PSD et AI"], ["Media", "video, audio, images, PDF, PSD and AI"]),
             (["Chiffrement", "de bout en bout (AES-GCM)"], ["Encryption", "end to end (AES-GCM)"])]) +
      h3(("À savoir", "Good to know")) +
      bullets([("Hors du réseau local, il faut ouvrir un port sur la box (automatique par UPnP, ou à la main) ou héberger le relais fourni.", "Outside your local network, you need an open router port (automatic through UPnP, or by hand) or the bundled relay, hosted by you."),
               ("La page du navigateur est servie en http ; les médias et les retours restent chiffrés.", "The browser page is served over http; media and feedback stay encrypted."),
               ("InDesign, XPress et autres mises en page : exportez d'abord en PDF.", "InDesign, XPress and other layouts: export to PDF first."),
               ("Aucune intégration n'est livrée pour Final Cut Pro au-delà de l'export FCPXML.", "For Final Cut Pro there is only the FCPXML export, no plug-in.")]),
      ("En bref", "At a glance"))

d.chapter("4", ("Licence et soutien", "License and support"))
d.add(title(("Licence et soutien", "License and support"), ("Libre et gratuit", "Free and open source")) +
      identity("mREVIEW fait partie du DESKTOP MAC TOOLKIT.", "mREVIEW is part of the DESKTOP MAC TOOLKIT.") +
      text(["mREVIEW est publié sous <b>licence MIT</b>, en l'état et sans garantie. Le code source est sur <b>github.com/starbudweiser/mREVIEW</b>."],
           ["mREVIEW is released under the <b>MIT license</b>, as is and without warranty. The source code is at <b>github.com/starbudweiser/mREVIEW</b>."], tags=True) +
      note(("<b>♥ Soutenir le projet</b> : facultatif, sans contrepartie. Lien dans la fenêtre « À propos » : github.com/sponsors/starbudweiser.",
            "<b>♥ Support the project</b>: optional, with nothing expected in return. Link in the “About” window: github.com/sponsors/starbudweiser.")) +
      stats([("4", ("langues", "languages")), ("5", ("formats d'export de marqueurs", "marker export formats")), ("1.9.2", ("version décrite ici", "version described here"))]),
      ("Licence", "License"))
