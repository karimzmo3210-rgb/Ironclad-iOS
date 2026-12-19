import SwiftUI
import FamilyControls
import ManagedSettings

struct CapabilityProbeView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var authorization: AuthorizationStatus = .notDetermined
    @State private var requesting = false
    @State private var selection = FamilyActivitySelection()
    @State private var showingPicker = false
    @State private var domains: [String] = []
    @State private var domainInput = ""
    @State private var message: String?
    @State private var confirmApply = false
    @AppStorage("probe.settingsRequested") private var settingsRequested = false

    private let store = ManagedSettingsStore(named: .init("ironclad-capability-probe"))
    private let accent = Color(red: 0.69, green: 0.87, blue: 0.33)
    private let surface = Color(red: 0.105, green: 0.12, blue: 0.135)

    private var approved: Bool { authorization == .approved }
    private var appCount: Int { selection.applicationTokens.count }
    private var webCount: Int { selection.webDomainTokens.count + domains.count }
    private var selectedAnything: Bool { appCount + webCount > 0 }
    private var hasCategories: Bool { !selection.categoryTokens.isEmpty }
    private var authorizationLabel: String {
        switch authorization {
        case .approved: return "Allowed"
        case .denied: return "Denied"
        case .notDetermined: return "Not requested"
        @unknown default: return "Check Settings"
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(alignment: .center) {
                    Image(systemName: "shield.lefthalf.filled")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundStyle(accent)
                    Text("IRONCLAD")
                        .font(.system(size: 22, weight: .heavy, design: .monospaced))
                    Spacer()
                    Text("v0.1")
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text("Protect your attention.")
                        .font(.system(size: 34, weight: .bold))
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Verify that iOS can enforce restrictions on this device before starting a real lockdown.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                card {
                    HStack {
                        Label("Screen Time permission", systemImage: "lock")
                            .font(.headline)
                        Spacer()
                        Text(authorizationLabel)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(approved ? accent : Color.secondary)
                    }
                    if !approved {
                        primaryButton(requesting ? "Requesting…" : "Grant access", icon: "arrow.right") {
                            Task { await authorize() }
                        }
                        .disabled(requesting)
                    } else {
                        Text("iOS has granted individual authorization. It can still be revoked in Settings.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                card {
                    HStack {
                        Label("Distractions", systemImage: "app.badge")
                            .font(.headline)
                        Spacer()
                        Text("\(appCount) apps")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(accent)
                    }
                    Button {
                        showingPicker = true
                    } label: {
                        HStack {
                            Text("Choose individual apps")
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .font(.subheadline.weight(.medium))
                        .padding(14)
                        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    .disabled(!approved || settingsRequested)
                    Text("Choose individual apps only. Category selections are not applied.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    if hasCategories {
                        Text("Deselect any selected categories before testing.")
                            .font(.footnote)
                            .foregroundStyle(.orange)
                    }
                    if !selection.applicationTokens.isEmpty {
                        ForEach(Array(selection.applicationTokens), id: \.self) { token in
                            Label(token)
                                .font(.subheadline)
                        }
                    }
                    if !selection.webDomainTokens.isEmpty {
                        Text("\(selection.webDomainTokens.count) websites selected in Apple's picker")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                card {
                    Label("Blocked websites", systemImage: "globe")
                        .font(.headline)
                    HStack {
                        TextField("example.com", text: $domainInput)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .keyboardType(.URL)
                            .submitLabel(.done)
                            .onSubmit(addDomain)
                            .padding(12)
                            .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 10))
                            .disabled(settingsRequested)
                        Button(action: addDomain) {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 27))
                                .foregroundStyle(accent)
                        }
                        .accessibilityLabel("Add domain")
                        .disabled(settingsRequested)
                    }
                    ForEach(domains, id: \.self) { domain in
                        HStack {
                            Text(domain)
                            Spacer()
                            Button(role: .destructive) {
                                domains.removeAll { $0 == domain }
                            } label: { Image(systemName: "minus.circle") }
                                .accessibilityLabel("Remove \(domain)")
                                .disabled(settingsRequested)
                        }
                        .font(.subheadline)
                    }
                    Text("Add domains, not URLs. Test your actual browser; this is not a VPN or universal web filter.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                card {
                    HStack {
                        Label("Blocking test", systemImage: "checkmark.shield")
                            .font(.headline)
                        Spacer()
                        Text(settingsRequested ? "REQUESTED" : "READY")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(settingsRequested ? accent : .secondary)
                    }
                    Text(settingsRequested
                         ? "The restrictions were requested. Leave Ironclad and try opening your chosen app and website. Only an on-device test confirms enforcement."
                         : "Try a nonessential app and site. This prototype has a manual reset and deliberately cannot begin a permanent lockdown.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    primaryButton("Apply test restrictions", icon: "lock.fill") {
                        confirmApply = true
                    }
                    .disabled(!approved || !selectedAnything || hasCategories || settingsRequested)
                    Button {
                        clearRestrictions()
                    } label: {
                        Label("Clear all Ironclad test restrictions", systemImage: "arrow.uturn.backward")
                            .font(.subheadline.weight(.medium))
                            .frame(maxWidth: .infinity)
                            .padding(12)
                    }
                    .buttonStyle(.bordered)
                    .tint(.white)
                }
                if let message {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(surface, in: RoundedRectangle(cornerRadius: 12))
                        .accessibilityAddTraits(.updatesFrequently)
                }
            }
            .padding(20)
        }
        .background(Color(red: 0.055, green: 0.066, blue: 0.08).ignoresSafeArea())
        .tint(accent)
        .onAppear(perform: refreshAuthorization)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { refreshAuthorization() }
        }
        .familyActivityPicker(isPresented: $showingPicker, selection: $selection)
        .confirmationDialog("Apply reversible test restrictions?", isPresented: $confirmApply, titleVisibility: .visible) {
            Button("Apply test") { applyRestrictions() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Only choose nonessential apps and websites. Reopen Ironclad to clear the test.")
        }
    }

    private func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14, content: content)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(surface, in: RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(.white.opacity(0.07)))
    }

    private func primaryButton(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                Spacer()
                Image(systemName: icon)
            }
            .font(.subheadline.weight(.bold))
            .padding(14)
            .foregroundStyle(.black)
            .background(accent, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    @MainActor private func authorize() async {
        requesting = true
        defer { requesting = false; refreshAuthorization() }
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            message = "Authorization request completed. Confirm the permission status above."
        } catch {
            message = "Authorization failed: \(error.localizedDescription). Verify the signed Family Controls capability."
        }
    }

    private func refreshAuthorization() {
        authorization = AuthorizationCenter.shared.authorizationStatus
    }

    private func addDomain() {
        guard !settingsRequested else { return }
        guard let normalized = DomainRules.normalized(domainInput) else {
            message = "Enter a valid domain such as instagram.com, without https:// or a path."
            return
        }
        guard !domains.contains(normalized) else {
            message = "That domain is already on the list."
            return
        }
        guard domains.count < DomainRules.maximumCount else {
            message = "This test accepts at most \(DomainRules.maximumCount) manually entered domains."
            return
        }
        domains.append(normalized)
        domainInput = ""
        message = nil
    }

    private func applyRestrictions() {
        refreshAuthorization()
        guard approved, selectedAnything, !hasCategories, !settingsRequested else { return }
        // This store belongs to Ironclad only; never change other Screen Time stores.
        store.shield.applications = selection.applicationTokens.isEmpty ? nil : selection.applicationTokens
        store.shield.webDomains = selection.webDomainTokens.isEmpty ? nil : selection.webDomainTokens
        let webDomains = Set(domains.map { WebDomain(domain: $0) })
        store.webContent.blockedByFilter = webDomains.isEmpty ? nil : .specific(webDomains)
        settingsRequested = true
        message = "Settings submitted to iOS. Verify by opening your selected distractions."
    }

    private func clearRestrictions() {
        store.clearAllSettings()
        settingsRequested = false
        message = "Ironclad's test settings were cleared. Reopen the selected app and site to verify."
    }
}
