// mREVIEW — panneau de gauche : clients, projets, documents et versions, repliables ; archives en bas.
import SwiftUI

struct ProjectPanel: View {
    @ObservedObject var model: AppModel
    @State private var target: String?          // ligne survolée pendant un glisser-déposer

    private var searching: Bool { !model.search.isEmpty }
    private func matches(_ text: String) -> Bool { text.localizedCaseInsensitiveContains(model.search) }
    private func visible(_ p: Project) -> Bool { !searching || matches(p.name) || matches(p.client) || matches(model.folder(p.folderID)?.name ?? "") }
    private func documents(in f: Folder) -> [Project] { model.projects.filter { $0.folderID == f.id && visible($0) } }
    private func visible(_ f: Folder) -> Bool { !searching || matches(f.name) || matches(f.client) || !documents(in: f).isEmpty }
    private func open(_ key: String) -> Bool { searching || !model.collapsed.contains(key) }
    private func toggle(_ key: String) { if model.collapsed.remove(key) == nil { model.collapsed.insert(key) } }

    /// Un document dont le projet n'existe plus est traité comme hors projet.
    private func loose(_ p: Project) -> Bool { model.folder(p.folderID) == nil }
    private var activeFolders: [Folder] { model.store.folders.filter { $0.archived != true && visible($0) } }
    private var activeLoose: [Project] { model.projects.filter { loose($0) && $0.archived != true && visible($0) } }
    private var archivedFolders: [Folder] { model.store.folders.filter { $0.archived == true && visible($0) } }
    private var archivedDocs: [Project] { model.projects.filter { p in p.archived == true && model.folder(p.folderID)?.archived != true && visible(p) } }
    private var clients: [String] { Set(activeFolders.map(\.client) + activeLoose.map(\.client)).sorted() }

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            // nom de l'appli : centré dans la largeur du panneau, sur l'axe des boutons de la fenêtre (centre à 23 px du haut du panneau)
            brandText("mREVIEW").font(.system(size: 18, weight: .bold)).lineLimit(1)
                .frame(maxWidth: .infinity).frame(height: M.topRow - 10).offset(y: -6)
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").font(.system(size: 12)).foregroundStyle(Theme.text2)
                TextField(L.t("projects.search"), text: $model.search).textFieldStyle(.plain).font(.system(size: 13))
            }
            .padding(.horizontal, 12).frame(height: 32).background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Theme.fill)).padding(.bottom, 4)
            ScrollView {
                VStack(alignment: .leading, spacing: 3) {
                    if model.projects.isEmpty && model.store.folders.isEmpty {
                        Text(L.t("projects.empty")).font(.system(size: 12)).foregroundStyle(Theme.text2).padding(12)
                    }
                    ForEach(clients, id: \.self) { client in clientSection(client) }
                    if !archivedFolders.isEmpty || !archivedDocs.isEmpty { archives }
                }
            }
            Spacer(minLength: 0)
            HStack(spacing: 8) {
                Button { model.chooseFile() } label: { Label(L.t("document.new"), systemImage: "doc.badge.plus").labelStyle(.titleAndIcon).lineLimit(1).frame(maxWidth: .infinity) }
                    .buttonStyle(PillButtonStyle(action: true, side: 6))
                Button { newFolder(client: model.project?.client ?? "") } label: { Label(L.t("projects.new"), systemImage: "folder.badge.plus").labelStyle(.titleAndIcon).lineLimit(1).frame(maxWidth: .infinity) }
                    .buttonStyle(PillButtonStyle(side: 6))
                Button { model.showSettings = true; AppDelegate.shared?.openSettings() } label: { Image(systemName: "slider.horizontal.3") }
                    .buttonStyle(PillButtonStyle(round: true))
            }.padding(.top, 6)
        }
        .padding(10).frame(width: M.panel).surface(radius: M.panelRadius)
    }

    private func newFolder(client: String) {
        if let n = askText(L.t("folder.new"), "") { model.addFolder(name: n, client: client) }
    }

    @ViewBuilder private func clientSection(_ client: String) -> some View {
        let key = "c:" + client
        // en-tête de groupe : le client ; « Sans client » seulement s'il y a aussi des clients
        let title = client.isEmpty ? (clients.count > 1 ? L.t("projects.noClient") : L.t("projects.title")) : client
        Button { toggle(key) } label: {
            HStack(spacing: 6) {
                Chevron(open: open(key))
                Image(systemName: client.isEmpty ? "tray" : "person.crop.square").font(.system(size: 10, weight: .semibold))
                Text(title.uppercased()).font(.system(size: 10.5, weight: .semibold)).tracking(0.4).lineLimit(1)
                Spacer(minLength: 0)
            }.foregroundStyle(Theme.text3).padding(.horizontal, 6).frame(height: 22).contentShape(Rectangle())
                .background(drop(key))
        }
        .buttonStyle(.plain).padding(.top, 8)
        .dropDestination(for: String.self, action: { items, _ in
            // déposé sur le client : sorti de son projet et rangé chez ce client
            dropped(items) { id in model.move(id, to: nil); model.updateProject(id, client: client) }
        }, isTargeted: { target = $0 ? key : nil })
        .contextMenu {
            Button(L.t("folder.new")) { newFolder(client: client) }
            if !client.isEmpty { Button(L.t("archive.client")) { model.archive(client: client) } }
        }
        if open(key) {
            ForEach(activeFolders.filter { $0.client == client }) { f in folderSection(f, documents: documents(in: f).filter { $0.archived != true }) }
            ForEach(activeLoose.filter { $0.client == client }) { p in documentRows(p, indent: 0) }
        }
    }

    @ViewBuilder private func folderSection(_ f: Folder, documents: [Project]) -> some View {
        let key = "f:" + f.id.uuidString
        let summary = model.state(ofAll: documents)
        HStack(spacing: 8) {
            Chevron(open: open(key)).foregroundStyle(Theme.text3)
            Image(systemName: "folder.fill").font(.system(size: 13)).foregroundStyle(Theme.text2)
            Text(f.name).font(.system(size: 13, weight: .semibold)).lineLimit(1)
            Spacer(minLength: 4)
            if let s = summary { Image(systemName: s.symbol).font(.system(size: 11)).foregroundStyle(s.color).help(s.label) }
            Text("\(documents.count)").font(.system(size: 11).monospacedDigit()).foregroundStyle(Theme.text2)
            if f.archived != true {
                Button { model.chooseFile(into: f.id) } label: { Image(systemName: "plus").font(.system(size: 11, weight: .bold)).frame(width: 18, height: 18).contentShape(Rectangle()) }
                    .buttonStyle(.plain).foregroundStyle(Theme.text2).help(L.t("document.add"))
            }
        }
        .padding(.horizontal, 6).frame(height: 30).contentShape(Rectangle()).background(drop(key))
        .onTapGesture { toggle(key) }
        .dropDestination(for: String.self, action: { items, _ in dropped(items) { model.move($0, to: f.id) } }, isTargeted: { target = $0 ? key : nil })
        .contextMenu {
            if f.archived == true { Button(L.t("archive.restore")) { model.updateFolder(f.id, archived: false) } }
            else {
                Button(L.t("document.add")) { model.chooseFile(into: f.id) }
                Button(L.t("folder.rename")) { if let n = askText(L.t("folder.rename"), f.name) { model.updateFolder(f.id, name: n) } }
                Menu(L.t("project.client")) {
                    Button(L.t("projects.noClient")) { model.updateFolder(f.id, client: "") }
                    ForEach(model.clients, id: \.self) { c in Button { model.updateFolder(f.id, client: c) } label: { checked(c, c == f.client) } }
                    Divider()
                    Button(L.t("project.newClient")) { if let n = askText(L.t("project.newClient"), f.client) { model.updateFolder(f.id, client: n) } }
                }
                Button(L.t("archive.add")) { model.updateFolder(f.id, archived: true) }
            }
            Divider()
            Button(L.t("folder.delete")) { model.removeFolder(f.id) }
        }
        if open(key) {
            if documents.isEmpty { Text(L.t("folder.empty")).font(.system(size: 11.5)).foregroundStyle(Theme.text3).padding(.leading, 40).frame(height: 22) }
            ForEach(documents) { p in documentRows(p, indent: 14) }
        }
    }

    private var archives: some View {
        let shown = searching || model.archivesOpen
        return VStack(alignment: .leading, spacing: 3) {
            Button { model.archivesOpen.toggle() } label: {
                HStack(spacing: 6) {
                    Chevron(open: shown)
                    Image(systemName: "archivebox").font(.system(size: 10, weight: .semibold))
                    Text(L.t("archive.title").uppercased()).font(.system(size: 10.5, weight: .semibold)).tracking(0.4)
                    Spacer(minLength: 0)
                }.foregroundStyle(Theme.text3).padding(.horizontal, 6).frame(height: 22).contentShape(Rectangle()).background(drop("archives"))
            }
            .buttonStyle(.plain).padding(.top, 8)
            .dropDestination(for: String.self, action: { items, _ in dropped(items) { model.setArchived($0, true) } }, isTargeted: { target = $0 ? "archives" : nil })
            if shown {
                ForEach(archivedFolders) { f in folderSection(f, documents: documents(in: f)) }
                ForEach(archivedDocs) { p in documentRows(p, indent: 0) }
            }
        }
    }

    @ViewBuilder private func documentRows(_ p: Project, indent: CGFloat) -> some View {
        let selected = p.id == model.selectedProjectID
        let expanded = selected && p.versions.count > 1 && !model.collapsed.contains("v:" + p.id.uuidString)
        DocumentRow(model: model, project: p, expanded: expanded)
            .padding(.leading, indent)
            .draggable(p.id.uuidString)
        // les versions sont rangées sous leur document, jamais à part
        if expanded {
            VStack(alignment: .leading, spacing: 1) {
                ForEach(p.versions.sorted { $0.number > $1.number }) { v in
                    let count = model.store.annotations(for: v.id).filter { $0.status == .open }.count
                    let s = model.state(of: v.id)
                    HStack(spacing: 8) {
                        Image(systemName: s.symbol).font(.system(size: 10)).foregroundStyle(s.color).help(s.label)
                        Text("V\(v.number)").font(.system(size: 12, weight: .semibold).monospacedDigit())
                        Text(v.date.formatted(Date.RelativeFormatStyle(presentation: .named, locale: L.locale))).font(.system(size: 11.5)).foregroundStyle(Theme.text2).lineLimit(1)
                        Spacer()
                        if count > 0 { Text("\(count)").font(.system(size: 11, weight: .semibold)).foregroundStyle(Theme.text2) }
                    }
                    .padding(.horizontal, 10).frame(height: 28)
                    .background(RoundedRectangle(cornerRadius: 9, style: .continuous).fill((model.version?.id == v.id) ? Theme.fill2 : .clear))
                    .contentShape(Rectangle()).onTapGesture { model.selectedVersionID = v.id }
                    .contextMenu { Button(L.t("version.delete"), role: .destructive) { if confirmDelete(L.t("version.delete.confirm", "V\(v.number)")) { model.deleteVersion(project: p.id, version: v.id) } } }
                }
            }
            .padding(.leading, 22).overlay(alignment: .leading) { Rectangle().fill(Theme.sep).frame(width: 1).padding(.leading, 12).padding(.vertical, 2) }
            .padding(.leading, indent).padding(.bottom, 4)
        }
    }

    private func drop(_ key: String) -> some View { RoundedRectangle(cornerRadius: 9, style: .continuous).fill(target == key ? Theme.accentText.opacity(0.22) : .clear) }
    private func dropped(_ items: [String], _ action: (UUID) -> Void) -> Bool {
        let ids = items.compactMap(UUID.init(uuidString:)).filter { id in model.projects.contains { $0.id == id } }
        ids.forEach(action)
        return !ids.isEmpty
    }
}

private struct Chevron: View {
    var open: Bool
    var body: some View { Image(systemName: open ? "chevron.down" : "chevron.right").font(.system(size: 8, weight: .bold)).frame(width: 10) }
}

/// Entrée de menu cochée par une icône.
@ViewBuilder func checked(_ text: String, _ on: Bool) -> some View {
    if on { Label(text, systemImage: "checkmark") } else { Text(text) }
}

struct DocumentRow: View {
    @ObservedObject var model: AppModel
    var project: Project
    var expanded: Bool
    var body: some View {
        let count = project.versions.flatMap { model.store.annotations(for: $0.id) }.filter { $0.status == .open }.count
        let state = model.state(of: project)
        let selected = project.id == model.selectedProjectID
        HStack(spacing: 10) {
            KindTile(kind: project.kind)
            VStack(alignment: .leading, spacing: 1) {
                Text(project.name).font(.system(size: 13, weight: .medium)).lineLimit(1)
                HStack(spacing: 4) {
                    Image(systemName: state.symbol).font(.system(size: 10, weight: .semibold))
                    Text(state.label).font(.system(size: 11, weight: .semibold)).lineLimit(1)
                    Text("· V\(project.currentVersion?.number ?? 1)").font(.system(size: 11)).foregroundStyle(Theme.text2).lineLimit(1)
                }.foregroundStyle(state.color)
            }
            Spacer(minLength: 4)
            if count > 0 { Text("\(count)").font(.system(size: 11, weight: .semibold)).foregroundStyle(Theme.text).padding(.horizontal, 6).frame(minWidth: 20, minHeight: 18).background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Theme.fill2)) }
            if selected && project.versions.count > 1 { Chevron(open: expanded).foregroundStyle(Theme.text2) }
        }
        .padding(.horizontal, 10).frame(height: 44)
        .background(RoundedRectangle(cornerRadius: 9, style: .continuous).fill(selected ? Theme.fill2 : .clear))
        .contentShape(Rectangle())
        .onTapGesture {
            // un second clic sur le document affiché replie ou déplie ses versions
            if selected { let k = "v:" + project.id.uuidString; if model.collapsed.remove(k) == nil { model.collapsed.insert(k) } }
            else { model.selectedProjectID = project.id; model.selectedVersionID = project.currentVersion?.id }
        }
        .contextMenu {
            Button(L.t("project.rename")) { if let n = askText(L.t("project.rename"), project.name) { model.updateProject(project.id, name: n) } }
            if let v = project.currentVersion {
                Menu(L.t("state.title")) { ForEach(ReviewState.allCases, id: \.self) { s in Button { model.setState(s, version: v.id) } label: { Label(s.label, systemImage: s == state ? "checkmark" : s.symbol) } } }
            }
            Menu(L.t("folder.moveTo")) {
                Button { model.move(project.id, to: nil) } label: { checked(L.t("folder.none"), model.folder(project.folderID) == nil) }
                ForEach(model.store.folders.filter { $0.archived != true }) { f in
                    Button { model.move(project.id, to: f.id) } label: { checked(f.client.isEmpty ? f.name : "\(f.client) · \(f.name)", project.folderID == f.id) }
                }
                Divider()
                Button(L.t("folder.new")) { if let n = askText(L.t("folder.new"), ""), let id = model.addFolder(name: n, client: project.client) { model.move(project.id, to: id) } }
            }
            Menu(L.t("project.client")) {
                Button(L.t("projects.noClient")) { model.updateProject(project.id, client: "") }
                ForEach(model.clients, id: \.self) { c in Button { model.updateProject(project.id, client: c) } label: { checked(c, c == project.client) } }
                Divider()
                Button(L.t("project.newClient")) { if let n = askText(L.t("project.newClient"), project.client) { model.updateProject(project.id, client: n) } }
            }
            if model.isArchived(project) { Button(L.t("archive.restore")) { model.setArchived(project.id, false) } }
            else { Button(L.t("archive.add")) { model.setArchived(project.id, true) } }
            Divider()
            Button(L.t("project.delete"), role: .destructive) { if confirmDelete(L.t("project.delete.confirm", project.name)) { model.deleteProject(project.id) } }
        }
    }
}

/// État du document affiché, à côté de son nom ; un clic permet de décider (prestataire comme client).
struct StateMenu: View {
    @ObservedObject var model: AppModel
    var body: some View {
        if let v = model.version {
            let state = model.state(of: v.id)
            Menu {
                ForEach(ReviewState.allCases, id: \.self) { s in Button { model.setState(s, version: v.id) } label: { Label(s.label, systemImage: s == state ? "checkmark" : s.symbol) } }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: state.symbol).font(.system(size: 12, weight: .semibold))
                    Text(state.label).font(.system(size: 12.5, weight: .semibold)).lineLimit(1)
                    Image(systemName: "chevron.down").font(.system(size: 8, weight: .bold))
                }.foregroundStyle(state.color)
            }
            .menuStyle(.button).buttonStyle(.plain).menuIndicator(.hidden)
            .padding(.horizontal, 12).frame(height: 36).fixedSize().surface(radius: 10).help(L.t("state.title"))
        }
    }
}

/// Une décision dans le fil des retours.
struct VerdictLine: View {
    var state: ReviewState
    var name: String
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: state.symbol).font(.system(size: 11, weight: .semibold))
            Text("\(state.label) · \(name)").font(.system(size: 11.5, weight: .semibold)).lineLimit(1)
        }
        .foregroundStyle(state.color).padding(.horizontal, 10).padding(.vertical, 4)
        .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(state.color.opacity(0.14)))
        .frame(maxWidth: .infinity)
    }
}
