# mREVIEW: user guide (version 1.9.2)

mREVIEW lets a client review and annotate a video, an audio file, an image, a PDF or a design file, live. The client opens a link in a browser, or in the app. It needs macOS 14 or later. Languages: French, English, Spanish, Italian.

![Main window](img/main-en.png)

## Add and file documents

- Drop files on the window, or click **Document** (⌘N).
- **Project** creates a folder for documents to be approved together. Drag documents into it.
- Right-click a document to rename it, set its status, move it, set the client, archive or delete it.
- The client never sees archives.
- A new version of a document arrives through the Premiere panel, the Resolve script or the local bridge. The arrows at the top move between versions.
- Deleting a document or a version removes its feedback from mREVIEW. The original file is not erased.

Formats: video, audio, images, PDF, PSD and AI. For InDesign, XPress and other layouts, export to PDF first.

## Annotate

- Click the media to place a pin. With the zone tool, drag to draw a zone.
- On a video, a pin belongs to one exact frame. On audio, to a moment (or a passage with a zone). On a PDF, to a page.
- Your text joins the selected pin. With nothing selected, a pin is placed in the middle, on the current frame.
- The Open / Resolved button changes a note's status; the trash button deletes it.
- The microphone dictates the comment. Recognition runs on the Mac when the language model is there, otherwise through Apple's online service.

### Playback

| Key | Action |
| --- | --- |
| Space | play / pause |
| ← → | one frame (ten with ⇧) |
| ↓ ↑ | previous / next note |

The player bar sets speed (0.25 to 2×), loop and sound.

### Document statuses

- **To review**: no feedback yet.
- **Reviewed**: someone other than the provider has left feedback.
- **Approved** or **Rejected**: decided by the provider or the client.

## Invite a client

![Invitation](img/invite-en.png)

1. Click **Invite** (⌘I).
2. Choose **Browser** or **Client app**.
3. Copy the link, or show the QR code.

The client sees the document, or the whole project that holds it, and nothing else. They receive a lighter copy of the media, encrypted in transit. Your original files are not sent.

![Client page](img/web-en.png)

In the browser, the client enters a name, then annotates. Their feedback is kept if the connection drops. With the app: File › **Join a session…** (⌘J).

### Remote client

On the same network there is nothing to set up. Otherwise, in Settings › Network:

- **Port opening (UPnP)**: open during the session, then closed. Off by default.
- **Public address**: your domain name, with the port forwarded by you.
- **Relay**: the small server shipped with the app (`relay` folder), hosted by you.

The invitation window says whether the link works from the Internet. The browser page is served over http; media and feedback stay encrypted.

## Editing

- **Premiere Pro** 25.6 or later: Settings › Integrations › Install, restart Premiere, then Window › UXP Plugins › mREVIEW.
- **DaVinci Resolve** and **After Effects**: Settings › Integrations › Show, then copy the scripts.
- **Export Markers** (File menu): EDL, FCPXML, Premiere XML, After Effects script, CSV. Final Cut Pro uses FCPXML.
- **AI agents**: MCP server in `integrations/mcp`; see `integrations/LISEZMOI.md`. The **Send** button hands your feedback to the agent.

## Settings

![Settings](img/settings-en.png)

Light, dark or automatic appearance; Dock, menu bar or both; launch at login; the name your client sees; updates. The Network tab also sets the size of the local copy on the client side.

## License

MIT, provided as is, without warranty. Code: [github.com/starbudweiser/mREVIEW](https://github.com/starbudweiser/mREVIEW). Optional support: [GitHub Sponsors](https://github.com/sponsors/starbudweiser).
