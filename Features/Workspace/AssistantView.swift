import AppKit
import SwiftUI
import AVFoundation
import Speech

/// The floating assistant (Design Spec S2): one frosted window holding a header, a reading card, a composer
/// and a footer.
///
/// Panel chrome is AppKit `NSVisualEffectView` (hudWindow), clipped to a corner radius — Liquid Glass left a
/// faint rim at every curve. Controls inside are flat. The analysis and conversation sit on a nearly opaque
/// card, which becomes fully opaque with Reduce Transparency.
struct AssistantView: View {
    let model: ScreenshotWorkspaceModel

    @FocusState private var composerFocused: Bool
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    private static let innerRadius: CGFloat = 18

    var body: some View {
        VStack(spacing: 8) {
            header
            readingCard
            composer
            footer
        }
        .padding(10)
        // Behind everything: any part of the window that is not a control or the reading card drags the window.
        .background(WindowDragHandle())
        .onExitCommand { model.requestClose() }
        .onAppear { composerFocused = true }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("bizmoid assistant")
        .accessibilityIdentifier("workspace.assistant")
    }

    // MARK: Header

    private var header: some View {
        HStack(spacing: 8) {
            Image(systemName: "camera.viewfinder")
                .font(.headline)
                .accessibilityHidden(true)
            Text("bizmoid").font(.headline)
            Text("Screenshot")
                .font(.caption.weight(.medium))
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(.quaternary, in: Capsule())
            Spacer(minLength: 0)
            Button {
                model.setPinned(!model.isPinned)
            } label: {
                Image(systemName: model.isPinned ? "pin.fill" : "pin")
                    .frame(width: 28, height: 28)
                    .contentShape(.circle)
            }
            .buttonStyle(.borderless)
            .help(model.isPinned ? "Unpin: let other windows cover the capture and assistant" : "Pin: keep the capture and assistant on top")
            .accessibilityLabel(model.isPinned ? "Unpin" : "Pin")
            .accessibilityIdentifier("workspace.pin")
            Button {
                model.requestClose()
            } label: {
                Image(systemName: "xmark")
                    .frame(width: 28, height: 28)
                    .contentShape(.circle)
            }
            .buttonStyle(.borderless)
            .help("Close (Esc)")
            .accessibilityLabel("Close")
            .accessibilityIdentifier("workspace.close")
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 2)
    }

    // MARK: Reading card

    private var readingCard: some View {
        VStack(spacing: 0) {
            contextRow
            Divider()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if model.identity.needsSetup { setupBanner }
                    else if model.identity.isMock { mockBanner }
                    if model.appearsBlank { blankNotice }
                    if !model.identity.needsSetup { analysisSection }
                    ForEach(model.messages) { message in
                        MessageView(message: message)
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Divider()
            actionRow
        }
        .background(
            Color(nsColor: .controlBackgroundColor).opacity(reduceTransparency ? 1 : 0.9),
            in: .rect(cornerRadius: Self.innerRadius)
        )
        .overlay(RoundedRectangle(cornerRadius: Self.innerRadius).strokeBorder(.separator))
        .frame(maxHeight: .infinity)
    }

    private var contextRow: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text("\(model.metadata.widthPx) × \(model.metadata.heightPx) · \(model.metadata.creationTime.formatted(date: .omitted, time: .shortened))")
                    .accessibilityIdentifier("workspace.context")
                savedLocation
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            Spacer(minLength: 0)
            Button(model.isCaptureVisible ? "Hide capture" : "Show capture") {
                model.setCaptureVisible(!model.isCaptureVisible)
            }
            .buttonStyle(.borderless)
            .font(.caption)
            .accessibilityIdentifier("workspace.toggleCapture")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    /// Where the PNG went. The full path is in the tooltip; the row shows the folder, shortened in the middle.
    @ViewBuilder
    private var savedLocation: some View {
        if let folder = model.savedFolderDisplay, let url = model.savedURL {
            Label(folder, systemImage: "folder")
                .lineLimit(1)
                .truncationMode(.middle)
                .help(url.path(percentEncoded: false))
                .accessibilityLabel("Saved in \(folder)")
                .accessibilityIdentifier("workspace.savedLocation")
        } else {
            Label("Not saved", systemImage: "exclamationmark.triangle")
                .accessibilityIdentifier("workspace.savedLocation")
        }
    }

    private var mockBanner: some View {
        Label("Mock analysis. No AI model is connected yet.", systemImage: "wand.and.stars")
            .font(.caption.weight(.medium))
            .foregroundStyle(.secondary)
            .accessibilityIdentifier("workspace.mockBanner")
    }

    private var setupBanner: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Set up a provider to analyze this screenshot.", systemImage: "sparkles")
                .font(.callout.weight(.medium))
            Text("Choose Ollama on this Mac, or add an OpenAI or Anthropic key in Settings.")
                .font(.caption)
                .foregroundStyle(.secondary)
            Button("Open Providers…") { model.openProviders() }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("workspace.setupProviders")
        }
        .accessibilityIdentifier("workspace.setupBanner")
    }

    private var blankNotice: some View {
        Label {
            Text("This capture looks blank. Protected content, or a Screen Recording permission that is not active yet, shows up this way, so nothing was analyzed.")
        } icon: {
            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
        }
        .font(.callout)
        .accessibilityIdentifier("workspace.blankNotice")
    }

    @ViewBuilder
    private var analysisSection: some View {
        switch model.analysis {
        case .idle:
            if !model.appearsBlank && !model.identity.needsSetup {
                placeholder("Preparing analysis…")
            }
        case .loading:
            HStack(spacing: 8) {
                ProgressView().controlSize(.small)
                Text("Analyzing…").foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("workspace.loading")
        case .streaming(let text):
            Text(text)
                .textSelection(.enabled)
                .accessibilityIdentifier("workspace.analysis")
        case .ready(let text):
            if text.isEmpty {
                placeholder("Nothing to show yet.")
            } else {
                Text(text)
                    .textSelection(.enabled)
                    .accessibilityIdentifier("workspace.analysis")
            }
        case .failed(let error):
            VStack(alignment: .leading, spacing: 8) {
                Label(error.errorDescription ?? "The analysis could not be completed.", systemImage: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                if let hint = error.recoverySuggestion {
                    Text(hint).font(.callout).foregroundStyle(.secondary)
                }
                Button("Retry") { model.retry() }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("workspace.retry")
            }
            .accessibilityIdentifier("workspace.error")
        }
    }

    private func placeholder(_ text: String) -> some View {
        Text(text).foregroundStyle(.secondary)
    }

    // MARK: Actions and composer

    private var actionRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !model.suggestedActions.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(model.suggestedActions) { action in
                            Button(action.kind.title) {
                                model.perform(action)
                            }
                            .buttonStyle(.bordered)
                            .disabled(action.kind.needsModel
                                      ? model.identity.needsSetup || model.canStop
                                      : model.isCopyingText)
                            .help(action.kind.needsModel
                                  ? "Sends a follow-up to the active provider."
                                  : "Runs on this Mac. Nothing is sent.")
                            .accessibilityIdentifier("workspace.action.\(action.kind.rawValue)")
                        }
                    }
                }
                .accessibilityIdentifier("workspace.suggestedActions")
            } else {
                Button {
                    Task { await model.copyText() }
                } label: {
                    Label("Copy Text", systemImage: "doc.on.clipboard")
                }
                .buttonStyle(.bordered)
                .disabled(model.isCopyingText)
                .help("Copy the text in the capture. Runs on this Mac.")
                .accessibilityIdentifier("workspace.copyText")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    private var composer: some View {
        HStack(alignment: .center, spacing: 8) {
            if !model.annotations.annotations.isEmpty {
                Image(systemName: "pencil.and.outline")
                    .foregroundStyle(.secondary)
                    .help("Marks on the capture will be described to the provider with this message.")
                    .accessibilityLabel("Annotations attached")
                    .accessibilityIdentifier("workspace.annotationBadge")
            }
            TextField("Ask about this screenshot", text: Binding(get: { model.draft }, set: { model.draft = $0 }), axis: .vertical)
                .textFieldStyle(.plain)
                .focusEffectDisabled()
                .lineLimit(1...5)
                .focused($composerFocused)
                .onKeyPress(.return, phases: .down) { press in
                    // Return sends. Shift+Return adds a line here rather than in the text view, which would select all.
                    if press.modifiers.contains(.shift) {
                        model.insertLineBreak()
                    } else {
                        model.send()
                    }
                    return .handled
                }
                .accessibilityLabel("Message")
                .accessibilityIdentifier("workspace.composer")
            VoiceDictationButton(draft: Binding(get: { model.draft }, set: { model.draft = $0 }))
            if model.canStop {
                Button {
                    model.stop()
                } label: {
                    Image(systemName: "stop.fill")
                        .frame(width: 28, height: 28)
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.circle)
                .help("Stop")
                .accessibilityLabel("Stop")
                .accessibilityIdentifier("workspace.stop")
            } else {
                Button {
                    model.send()
                } label: {
                    Image(systemName: "arrow.up")
                        .frame(width: 28, height: 28)
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.circle)
                .disabled(!model.canSend)
                .keyboardShortcut(.return, modifiers: .command)
                .help("Send (Return)")
                .accessibilityLabel("Send")
                .accessibilityIdentifier("workspace.send")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.quaternary, in: .rect(cornerRadius: Self.innerRadius))
    }

    // MARK: Footer

    private var footer: some View {
        HStack(spacing: 8) {
            Button {
                model.openProviders()
            } label: {
                HStack(spacing: 4) {
                    Text("\(model.identity.name) · \(model.identity.detail)")
                    Image(systemName: "chevron.right").font(.caption2)
                }
            }
            .buttonStyle(.plain)
            .font(.caption)
            .help("Open Settings > Providers")
            .accessibilityLabel("\(model.identity.name), \(model.identity.detail). Open provider settings.")
            .accessibilityIdentifier("workspace.provider")
            Spacer(minLength: 0)
            localityBadge
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
    }

    private var localityBadge: some View {
        let isLocal = model.identity.locality == .local
        return HStack(spacing: 4) {
            Circle().fill(isLocal ? Color.green : Color.secondary).frame(width: 7, height: 7)
            Text(isLocal ? "Local" : "Cloud").font(.caption)
        }
        .help(isLocal ? "Nothing leaves this Mac." : "This capture is sent to a cloud provider.")
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("workspace.locality")
    }
}

/// One message in the follow-up conversation.
private struct MessageView: View {
    let message: ScreenshotWorkspaceModel.Message

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(message.role == .user ? "You" : "Assistant")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            switch message.status {
            case .streaming where message.text.isEmpty:
                ProgressView().controlSize(.small)
            case .failed(let error):
                if !message.text.isEmpty { Text(message.text).textSelection(.enabled) }
                Label(error.errorDescription ?? "The reply could not be completed.", systemImage: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
            default:
                Text(message.text).textSelection(.enabled)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// A transparent AppKit view that moves the window when it is dragged.
///
/// SwiftUI's own window-drag gesture only reacts where a view draws something, and the header and footer draw
/// nothing behind their text. This view sits behind the whole assistant, so every empty part of it drags the
/// window, while buttons, the text field and the reading card keep their own clicks.
private struct WindowDragHandle: NSViewRepresentable {
    func makeNSView(context: Context) -> DragView { DragView() }
    func updateNSView(_ view: DragView, context: Context) {}

    final class DragView: NSView {
        override var mouseDownCanMoveWindow: Bool { true }
        override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
        override func mouseDown(with event: NSEvent) {
            window?.performDrag(with: event)
        }
    }
}


/// Serializes audio delivery with ending the recognition request.
private final class DictationAudioSink: @unchecked Sendable {
    private let lock = NSLock()
    private let request: SFSpeechAudioBufferRecognitionRequest
    private var ended = false

    init(request: SFSpeechAudioBufferRecognitionRequest) { self.request = request }

    func append(_ buffer: AVReadOnlyAudioPCMBuffer) {
        lock.lock()
        defer { lock.unlock() }
        if !ended { request.append(AVAudioPCMBuffer(copying: buffer)) }
    }

    func end() {
        lock.lock()
        defer { lock.unlock() }
        if !ended { ended = true; request.endAudio() }
    }
}

/// Dictation is kept on this Mac and never sends a message automatically.
@MainActor
@Observable
final class VoiceDictation {
    private(set) var isListening = false
    private(set) var isPreparing = false
    var errorMessage: String?
    private var engine: AVAudioEngine?
    private var audioSink: DictationAudioSink?
    private var task: SFSpeechRecognitionTask?
    private var latestText = ""
    private var sessionID = UUID()
    private var onComplete: ((String) -> Void)?

    func start(onComplete: @escaping (String) -> Void) async {
        guard !isListening, !isPreparing else { return }
        isPreparing = true
        let id = UUID()
        sessionID = id
        defer { if sessionID == id { isPreparing = false } }
        let speechStatus = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0) }
        }
        guard sessionID == id else { return }
        guard speechStatus == .authorized else {
            errorMessage = "Allow Speech Recognition for bizmoid in System Settings to use dictation."
            return
        }
        let microphoneGranted = await AVCaptureDevice.requestAccess(for: .audio)
        guard sessionID == id else { return }
        guard microphoneGranted else {
            errorMessage = "Allow Microphone access for bizmoid in System Settings to use dictation."
            return
        }
        guard let recognizer = SFSpeechRecognizer(), recognizer.isAvailable, recognizer.supportsOnDeviceRecognition else {
            errorMessage = "On-device speech recognition is unavailable for the current language."
            return
        }
        let audioEngine = AVAudioEngine()
        let recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        recognitionRequest.requiresOnDeviceRecognition = true
        recognitionRequest.shouldReportPartialResults = true
        let input = audioEngine.inputNode
        let format = input.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else {
            errorMessage = "No microphone is available for dictation."
            return
        }
        self.onComplete = onComplete
        latestText = ""
        let sink = DictationAudioSink(request: recognitionRequest)
        audioSink = sink
        engine = audioEngine
        do {
            try input.installAudioTap(onBus: 0, bufferSize: AVAudioFrameCount(format.sampleRate * 0.1), format: format) { buffer, _ in
                sink.append(buffer)
            }
        } catch {
            engine = nil
            audioSink = nil
            self.onComplete = nil
            errorMessage = "Could not start the microphone. Please try again."
            return
        }
        task = recognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            let text = result?.bestTranscription.formattedString
            let isFinal = result?.isFinal == true
            let failed = error != nil
            Task { @MainActor [weak self] in
                guard let self, self.sessionID == id else { return }
                if let text { self.latestText = text }
                if isFinal || failed {
                    let hadText = !self.latestText.isEmpty
                    self.finish()
                    if failed && !hadText {
                        self.errorMessage = "Dictation stopped before speech could be recognized. Please try again."
                    }
                }
            }
        }
        do {
            audioEngine.prepare()
            try audioEngine.start()
            isListening = true
        } catch {
            stop(discard: true)
            errorMessage = "Could not start the microphone. Please try again."
        }
    }

    func stop(discard: Bool = false) {
        guard !discard, isListening else {
            finish(discard: discard)
            return
        }
        // Stop capturing immediately, but allow the recognizer to deliver its final words.
        engine?.stop()
        engine?.inputNode.removeTap(onBus: 0)
        engine = nil
        audioSink?.end()
        isListening = false
        isPreparing = true
        let id = sessionID
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(2))
            guard let self, self.sessionID == id else { return }
            self.finish()
        }
    }

    private func finish(discard: Bool = false) {
        sessionID = UUID()
        isPreparing = false
        engine?.stop()
        engine?.inputNode.removeTap(onBus: 0)
        audioSink?.end()
        task?.cancel()
        engine = nil
        audioSink = nil
        task = nil
        isListening = false
        let text = latestText.trimmingCharacters(in: .whitespacesAndNewlines)
        let completion = onComplete
        onComplete = nil
        latestText = ""
        if !discard && !text.isEmpty { completion?(text) }
    }

}

struct VoiceDictationButton: View {
    @Binding var draft: String
    @State private var dictation = VoiceDictation()

    var body: some View {
        Button {
            if dictation.isListening || dictation.isPreparing {
                dictation.stop()
            } else {
                Task {
                    await dictation.start { text in
                        if !draft.isEmpty && !draft.last!.isWhitespace { draft += " " }
                        draft += text
                    }
                }
            }
        } label: {
            Image(systemName: dictation.isListening ? "stop.circle.fill" : "mic")
                .foregroundStyle(dictation.isListening ? .red : .secondary)
                .frame(width: 28, height: 28)
        }
        .buttonStyle(.plain)
        .help(dictation.isListening ? "Stop dictation" : "Dictate a message")
        .accessibilityLabel(dictation.isListening ? "Stop dictation" : "Dictate a message")
        .accessibilityIdentifier("workspace.dictation")
        .alert("Dictation unavailable", isPresented: Binding(
            get: { dictation.errorMessage != nil },
            set: { if !$0 { dictation.errorMessage = nil } }
        )) {
            Button("OK") { dictation.errorMessage = nil }
        } message: {
            Text(dictation.errorMessage ?? "")
        }
        .onDisappear { dictation.stop(discard: true) }
    }
}
