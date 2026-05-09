import SwiftUI

struct LeaderboardView: View {
    @StateObject private var ck = CloudKitManager()

    var body: some View {
        NavigationStack {
            ZStack {
                ScreamBackdrop()

                if ck.isLoading {
                    ProgressView()
                        .tint(ScreamTheme.hot)
                } else if ck.scores.isEmpty {
                    GlassPanel {
                        Text("まだ記録がありません\n最初の叫び手になれ")
                            .foregroundColor(ScreamTheme.ink)
                            .multilineTextAlignment(.center)
                            .font(.headline)
                    }
                } else {
                    List {
                        ForEach(Array(ck.scores.enumerated()), id: \.element.id) { idx, score in
                            HStack(spacing: 12) {
                                // 順位
                                Text(rankText(idx + 1))
                                    .font(.title2.bold())
                                    .foregroundColor(rankColor(idx + 1))
                                    .frame(width: 44)

                                Text(score.flagEmoji)
                                    .font(.title2)

                                Text(score.name)
                                    .foregroundColor(ScreamTheme.ink)
                                    .font(.body.bold())

                                Spacer()

                                Text(String(format: "%.1f dB", score.score))
                                    .foregroundColor(ScreamTheme.hot)
                                    .font(.headline.bold())
                            }
                            .padding(.vertical, 8)
                            .listRowBackground(Color.black.opacity(0.35))
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("世界ランキング")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .onAppear { ck.fetchTopScores() }
            .refreshable { ck.fetchTopScores() }
        }
    }

    func rankText(_ rank: Int) -> String {
        switch rank {
        case 1: return "1"
        case 2: return "2"
        case 3: return "3"
        default: return "#\(rank)"
        }
    }

    func rankColor(_ rank: Int) -> Color {
        switch rank {
        case 1: return ScreamTheme.hot
        case 2: return ScreamTheme.cyan
        case 3: return ScreamTheme.magenta
        default: return ScreamTheme.ink
        }
    }
}
