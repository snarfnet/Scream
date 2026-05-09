import CloudKit
import Combine

struct ScreamScore: Identifiable {
    let id: CKRecord.ID
    let name: String
    let score: Float
    let countryCode: String
    let date: Date

    var flagEmoji: String {
        countryCode.unicodeScalars.compactMap {
            UnicodeScalar(127397 + $0.value).map { String($0) }
        }.joined()
    }
}

class CloudKitManager: ObservableObject {
    @Published var scores: [ScreamScore] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let container = CKContainer.default()
    private var db: CKDatabase { container.publicCloudDatabase }
    private let recordType = "ScreamScore"

    func fetchTopScores() {
        isLoading = true
        let pred = NSPredicate(value: true)
        let sort = NSSortDescriptor(key: "score", ascending: false)
        let query = CKQuery(recordType: recordType, predicate: pred)
        query.sortDescriptors = [sort]

        let op = CKQueryOperation(query: query)
        op.resultsLimit = 100
        var fetched: [ScreamScore] = []

        op.recordMatchedBlock = { _, result in
            if case .success(let record) = result {
                if let s = self.toScore(record) { fetched.append(s) }
            }
        }
        op.queryResultBlock = { [weak self] _ in
            DispatchQueue.main.async {
                self?.scores = fetched
                self?.isLoading = false
            }
        }
        db.add(op)
    }

    func submitScore(name: String, score: Float, completion: @escaping (Bool) -> Void) {
        let countryCode = Locale.current.region?.identifier ?? "JP"
        let record = CKRecord(recordType: recordType)
        record["name"] = name as CKRecordValue
        record["score"] = score as CKRecordValue
        record["countryCode"] = countryCode as CKRecordValue
        record["date"] = Date() as CKRecordValue

        db.save(record) { [weak self] _, error in
            DispatchQueue.main.async {
                if let error {
                    self?.errorMessage = error.localizedDescription
                    completion(false)
                } else {
                    self?.fetchTopScores()
                    completion(true)
                }
            }
        }
    }

    private func toScore(_ record: CKRecord) -> ScreamScore? {
        guard
            let name = record["name"] as? String,
            let score = record["score"] as? Float,
            let country = record["countryCode"] as? String,
            let date = record["date"] as? Date
        else { return nil }
        return ScreamScore(id: record.recordID, name: name, score: score, countryCode: country, date: date)
    }
}
