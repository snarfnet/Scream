import SwiftUI
import AVFoundation
import AVKit

// MARK: - Looping Video Background
struct LoopingVideoPlayer: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .black

        let player = AVPlayer(url: url)
        player.isMuted = true
        player.actionAtItemEnd = .none

        let layer = AVPlayerLayer(player: player)
        layer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(layer)

        player.play()

        NotificationCenter.default.addObserver(
            context.coordinator,
            selector: #selector(Coordinator.loop),
            name: .AVPlayerItemDidPlayToEndTime,
            object: player.currentItem
        )
        context.coordinator.player = player
        context.coordinator.layer = layer
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.layer?.frame = uiView.bounds
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    class Coordinator: NSObject {
        var player: AVPlayer?
        var layer: AVPlayerLayer?
        @objc func loop() { player?.seek(to: .zero); player?.play() }
    }
}

enum GameState { case idle, countdown, measuring, result }

struct ContentView: View {
    @StateObject private var audio = AudioManager()
    @StateObject private var ck = CloudKitManager()
    @State private var gameState: GameState = .idle
    @State private var countdown = 3
    @State private var countdownTimer: Timer?
    @State private var measureTimer: Timer?
    @State private var showLeaderboard = false
    @State private var showNameInput = false
    @State private var playerName = ""
    @State private var submitted = false
    @State private var shakeOffset: CGFloat = 0

    let measureDuration = 3  // 計測秒数

    var body: some View {
        NavigationStack {
            ZStack {
                ScreamBackdrop()

                ScreamTheme.ember.opacity(gameState == .measuring ? 0.22 : 0)
                    .ignoresSafeArea()
                    .animation(.easeInOut(duration: 0.3), value: gameState)

                VStack(spacing: 32) {
                    header

                    meterSection

                    switch gameState {
                    case .idle:    idleSection
                    case .countdown: countdownSection
                    case .measuring: measuringSection
                    case .result:  resultSection
                    }

                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Scream!!!")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showLeaderboard = true
                    } label: {
                        Image(systemName: "trophy.fill")
                            .foregroundColor(ScreamTheme.hot)
                    }
                }
            }
            .sheet(isPresented: $showLeaderboard) {
                LeaderboardView()
            }
            .sheet(isPresented: $showNameInput) {
                nameInputSheet
            }
        }
        .preferredColorScheme(.dark)
        .onDisappear { stopAll() }
    }

    var header: some View {
        VStack(spacing: 8) {
            Text("SCREAM BATTLE")
                .font(.system(size: 13, weight: .black, design: .monospaced))
                .foregroundStyle(ScreamTheme.cyan)
                .tracking(2)
            Text("スマホに叫べ")
                .font(.system(size: 46, weight: .black, design: .rounded))
                .foregroundStyle(ScreamTheme.ink)
                .shadow(color: ScreamTheme.ember, radius: 18)
            Text("3秒でピーク音量を叩き出す")
                .font(.headline.weight(.semibold))
                .foregroundStyle(ScreamTheme.muted)
        }
        .padding(.top, 32)
    }

    // MARK: - Meter
    var meterSection: some View {
        GlassPanel {
            VStack(spacing: 12) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(String(format: "%.1f", gameState == .result ? audio.peakDB : audio.currentDB))
                        .font(.system(size: 82, weight: .black, design: .rounded))
                        .foregroundColor(dbColor(gameState == .result ? audio.peakDB : audio.currentDB))
                        .offset(x: shakeOffset)
                        .animation(.spring(response: 0.1), value: shakeOffset)
                        .contentTransition(.numericText())

                    Text("dB")
                        .font(.title.bold())
                        .foregroundStyle(ScreamTheme.ink.opacity(0.82))
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white.opacity(0.12))
                        RoundedRectangle(cornerRadius: 12)
                            .fill(ScreamTheme.blastGradient)
                            .frame(width: geo.size.width * CGFloat(min(audio.currentDB / 130, 1)))
                            .shadow(color: ScreamTheme.ember, radius: 14)
                            .animation(.easeOut(duration: 0.08), value: audio.currentDB)
                    }
                }
                .frame(height: 24)

                HStack {
                    Text("SOFT")
                    Spacer()
                    Text("MAX BLAST")
                }
                .font(.system(size: 11, weight: .black, design: .monospaced))
                .foregroundStyle(ScreamTheme.muted)
            }
        }
    }

    // MARK: - States
    var idleSection: some View {
        GlassPanel {
            VStack(spacing: 18) {
                Text("声だけで世界ランキングへ")
                    .font(.title3.bold())
                    .foregroundStyle(ScreamTheme.ink)
                    .multilineTextAlignment(.center)
                Text("スマホに向かって思い切り叫ぶだけ。ピーク音量で勝負。")
                    .font(.subheadline)
                    .foregroundStyle(ScreamTheme.muted)
                    .multilineTextAlignment(.center)

                Button(action: startCountdown) {
                    Text("計測スタート")
                        .font(.title2.bold())
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(ScreamTheme.blastGradient)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: ScreamTheme.magenta.opacity(0.5), radius: 18, y: 8)
                }
            }
        }
    }

    var countdownSection: some View {
        GlassPanel {
            Text("\(countdown)")
                .font(.system(size: 124, weight: .black, design: .rounded))
                .foregroundStyle(ScreamTheme.blastGradient)
                .transition(.scale.combined(with: .opacity))
                .id(countdown)
        }
    }

    var measuringSection: some View {
        GlassPanel {
            VStack(spacing: 16) {
                Text("今だ、叫べ")
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .foregroundColor(ScreamTheme.ember)
                    .scaleEffect(1.0 + CGFloat(audio.currentDB) / 500)
                    .animation(.easeOut(duration: 0.1), value: audio.currentDB)

                Text("PEAK \(String(format: "%.1f", audio.peakDB)) dB")
                    .font(.system(.headline, design: .monospaced).weight(.black))
                    .foregroundColor(ScreamTheme.hot)
            }
        }
    }

    var resultSection: some View {
        GlassPanel {
            VStack(spacing: 18) {
                Text("ピーク音圧")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(ScreamTheme.muted)
                Text(String(format: "%.1f dB", audio.peakDB))
                    .font(.system(size: 58, weight: .black, design: .rounded))
                    .foregroundColor(dbColor(audio.peakDB))

                resultComment

                if !submitted {
                    Button {
                        showNameInput = true
                    } label: {
                        Label("ランキングに登録", systemImage: "trophy.fill")
                            .font(.title3.bold())
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(ScreamTheme.hot)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                } else {
                    Text("登録完了")
                        .foregroundColor(ScreamTheme.cyan)
                        .font(.title3.bold())
                }

                Button(action: reset) {
                    Text("もう一度")
                        .font(.body.bold())
                        .foregroundColor(ScreamTheme.ink)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.22), lineWidth: 1))
                }
            }
        }
    }

    var resultComment: some View {
        let comment: String
        let db = audio.peakDB
        if db >= 110 { comment = "怪物級の叫び" }
        else if db >= 100 { comment = "超絶パワー" }
        else if db >= 90 { comment = "かなり叫べてる" }
        else if db >= 80 { comment = "いい叫び" }
        else { comment = "もっと叫べる" }
        return Text(comment)
            .font(.title2.bold())
            .foregroundColor(ScreamTheme.ink)
    }

    // MARK: - Name Input
    var nameInputSheet: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("ランキングに登録")
                    .font(.title2.bold())

                TextField("あなたの名前（ニックネーム）", text: $playerName)
                    .textFieldStyle(.roundedBorder)
                    .font(.title3)

                Button {
                    let name = playerName.isEmpty ? "名無し" : playerName
                    ck.submitScore(name: name, score: audio.peakDB) { success in
                        if success {
                            submitted = true
                            showNameInput = false
                        }
                    }
                } label: {
                    Text("登録する")
                        .font(.title3.bold())
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(ScreamTheme.hot)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .disabled(playerName.trimmingCharacters(in: .whitespaces).isEmpty)

                Spacer()
            }
            .padding(24)
            .background(ScreamTheme.void)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("キャンセル") { showNameInput = false }
                }
            }
        }
        .presentationDetents([.medium])
    }

    // MARK: - Logic
    func startCountdown() {
        audio.resetPeak()
        gameState = .countdown
        countdown = 3
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { t in
            if countdown > 1 {
                countdown -= 1
            } else {
                t.invalidate()
                startMeasuring()
            }
        }
    }

    func startMeasuring() {
        gameState = .measuring
        AVAudioApplication.requestRecordPermission { granted in
            guard granted else { return }
            DispatchQueue.main.async {
                self.audio.startMeasuring()
                self.measureTimer = Timer.scheduledTimer(withTimeInterval: Double(self.measureDuration), repeats: false) { _ in
                    self.finishMeasuring()
                }
            }
        }
    }

    func finishMeasuring() {
        audio.stopMeasuring()
        gameState = .result
        submitted = false
        // 振動フィードバック
        let feedback = UINotificationFeedbackGenerator()
        feedback.notificationOccurred(.success)
    }

    func reset() {
        audio.resetPeak()
        gameState = .idle
        submitted = false
    }

    func stopAll() {
        countdownTimer?.invalidate()
        measureTimer?.invalidate()
        audio.stopMeasuring()
    }

    func dbColor(_ db: Float) -> Color {
        if db >= 100 { return .red }
        if db >= 85 { return .orange }
        if db >= 70 { return .yellow }
        return .green
    }
}

#Preview {
    ContentView()
}
