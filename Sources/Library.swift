// mREVIEW — classement des documents (client, projet, archives) et état de chacun.
import SwiftUI

extension AppModel {
    func folder(_ id: UUID?) -> Folder? { id.flatMap { i in store.folders.first { $0.id == i } } }
    func isArchived(_ p: Project) -> Bool { p.archived == true || folder(p.folderID)?.archived == true }
    func isShared(_ id: UUID) -> Bool { sharedDocuments.contains { $0.id == id } }
    /// Ce que le client invité voit : les documents du projet partagé, ou le seul document ; jamais les archives.
    var sharedDocuments: [Project] {
        let list = projects.filter { p in !isArchived(p) && (sharedFolderID.map { p.folderID == $0 } ?? (p.id == sharedProjectID)) }
        return list.sorted { ($0.id == sharedProjectID ? 0 : 1) < ($1.id == sharedProjectID ? 0 : 1) }
    }

    // MARK: État

    private var providerID: String? { session?.role == .client ? peer?.authorID : store.author.id }
    func state(of versionID: UUID) -> ReviewState { store.state(of: versionID, provider: providerID) }
    func state(of p: Project) -> ReviewState { p.currentVersion.map { state(of: $0.id) } ?? .toReview }
    /// État d'un projet : le plus urgent de ses documents.
    func state(ofAll docs: [Project]) -> ReviewState? {
        let states = Set(docs.map { state(of: $0) })
        return [.rejected, .toReview, .reviewed, .approved].first { states.contains($0) }
    }
    func setState(_ s: ReviewState, version: UUID) {
        guard state(of: version) != s else { return }
        store.addMessage(versionID: version, text: s.label, verdict: s)
    }

    // MARK: Projets et archives

    /// Après tout changement de classement : enregistré, et le client invité voit la nouvelle liste.
    func libraryChanged() {
        store.saveProjects(); objectWillChange.send()
        guard session?.role == .host else { return }
        if sharedDocuments.isEmpty { stopSession(); showInvite = false } else { prepareProxies() }
    }
    @discardableResult func addFolder(name: String, client: String) -> UUID? {
        let name = name.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return nil }
        let f = Folder(id: UUID(), name: name, client: client)
        store.folders.append(f); collapsed.remove("c:" + client); libraryChanged()
        return f.id
    }
    func updateFolder(_ id: UUID, name: String? = nil, client: String? = nil, archived: Bool? = nil) {
        guard let i = store.folders.firstIndex(where: { $0.id == id }) else { return }
        if let n = name?.trimmingCharacters(in: .whitespaces), !n.isEmpty { store.folders[i].name = n }
        if let a = archived { store.folders[i].archived = a }
        if let c = client?.trimmingCharacters(in: .whitespaces) {
            store.folders[i].client = c
            for j in store.projects.indices where store.projects[j].folderID == id { store.projects[j].client = c }
        }
        libraryChanged()
    }
    /// Retire le projet ; ses documents restent, sous le même client.
    func removeFolder(_ id: UUID) {
        let archived = folder(id)?.archived == true
        for j in store.projects.indices where store.projects[j].folderID == id { store.projects[j].folderID = nil; if archived { store.projects[j].archived = true } }
        store.folders.removeAll { $0.id == id }
        libraryChanged()
    }
    func move(_ document: UUID, to folderID: UUID?) {
        guard let i = store.projects.firstIndex(where: { $0.id == document }) else { return }
        store.projects[i].folderID = folderID
        if let f = folder(folderID) { store.projects[i].client = f.client; collapsed.remove("f:" + f.id.uuidString) }
        store.projects[i].archived = nil
        libraryChanged()
    }
    func setArchived(_ document: UUID, _ archived: Bool) {
        guard let i = store.projects.firstIndex(where: { $0.id == document }) else { return }
        store.projects[i].archived = archived ? true : nil
        if !archived, folder(store.projects[i].folderID)?.archived == true { store.projects[i].folderID = nil }
        libraryChanged()
    }
    func archive(client: String) {
        for i in store.folders.indices where store.folders[i].client == client { store.folders[i].archived = true }
        for i in store.projects.indices where store.projects[i].client == client && store.projects[i].folderID == nil { store.projects[i].archived = true }
        libraryChanged()
    }
}

extension ReviewState {
    var label: String { L.t("state.\(rawValue)") }
    var symbol: String {
        switch self { case .toReview: "circle.dashed"; case .reviewed: "eye.fill"; case .approved: "checkmark.seal.fill"; case .rejected: "xmark.octagon.fill" }
    }
    var color: Color {
        switch self { case .toReview: Theme.accentText; case .reviewed: Theme.dyn(0xff9f0a, 0x8a4b00); case .approved: Theme.dyn(0x30d158, 0x1a6b31); case .rejected: Theme.dyn(0xff6961, 0xb3231a) }
    }
}
