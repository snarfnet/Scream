import AVFoundation
import Combine

class AudioManager: ObservableObject {
    @Published var currentDB: Float = 0
    @Published var peakDB: Float = 0
    @Published var isRecording = false

    private var audioEngine = AVAudioEngine()
    private var timer: Timer?
    private var tapInstalled = false

    func startMeasuring() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.record, mode: .measurement, options: [])
        try? session.setActive(true)

        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)

        tapInstalled = true
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            guard let self else { return }
            let db = self.calculateDB(buffer: buffer)
            DispatchQueue.main.async {
                self.currentDB = max(0, db)
                if db > self.peakDB { self.peakDB = db }
            }
        }

        try? audioEngine.start()
        isRecording = true
    }

    func stopMeasuring() {
        guard tapInstalled else { return }
        tapInstalled = false
        audioEngine.inputNode.removeTap(onBus: 0)
        audioEngine.stop()
        try? AVAudioSession.sharedInstance().setActive(false)
        isRecording = false
    }

    func resetPeak() {
        peakDB = 0
        currentDB = 0
    }

    private func calculateDB(buffer: AVAudioPCMBuffer) -> Float {
        guard let data = buffer.floatChannelData else { return 0 }
        let frameCount = Int(buffer.frameLength)
        var sum: Float = 0
        for i in 0..<frameCount {
            let sample = data[0][i]
            sum += sample * sample
        }
        let rms = sqrt(sum / Float(frameCount))
        guard rms > 0 else { return 0 }
        let db = 20 * log10(rms) + 120  // 0〜120dBスケール
        return max(0, min(db, 150))
    }
}
