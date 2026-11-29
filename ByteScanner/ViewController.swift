import UIKit
import UniformTypeIdentifiers

class ViewController: UIViewController, UIDocumentPickerDelegate {
    
    let textView = UITextView()
    let btn = UIButton(type: .system)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        
        textView.frame = CGRect(x: 20, y: 100, width: view.bounds.width - 40, height: view.bounds.height - 150)
        textView.backgroundColor = .black
        textView.textColor = .green
        textView.font = UIFont.monospacedSystemFont(ofSize: 12, weight: .regular)
        textView.isEditable = false
        view.addSubview(textView)
        
        btn.setTitle("CHỌN FILE", for: .normal)
        btn.frame = CGRect(x: 20, y: 50, width: 100, height: 40)
        btn.addTarget(self, action: #selector(pickFile), for: .touchUpInside)
        view.addSubview(btn)
    }
    
    @objc func pickFile() {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.data])
        picker.delegate = self
        present(picker, animated: true)
    }
    
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let url = urls.first else { return }
        let access = url.startAccessingSecurityScopedResource()
        defer { url.stopAccessingSecurityScopedResource() }
        
        if access {
            do {
                let fileData = try Data(contentsOf: url)
                textView.text = "File: \(url.lastPathComponent)\nKích thước: \(fileData.count) bytes\n"
                scanBytes(data: fileData)
            } catch {
                textView.text = "Lỗi đọc file: \(error.localizedDescription)"
            }
        }
    }
    
    func scanBytes(data: Data) {
        let targetString = "bone_Head" // Tên xương mày muốn tìm
        guard let targetData = targetString.data(using: .utf8) else { return }
        
        textView.text += "\n--- BẮT ĐẦU QUÉT: \(targetString) ---\n"
        let targetLength = targetData.count
        let fileLength = data.count
        var foundCount = 0
        
        for i in 0...(fileLength - targetLength) {
            let subData = data.subdata(in: i..<(i + targetLength))
            if subData == targetData {
                let hexOffset = String(format: "0x%08X", i)
                textView.text += "Tìm thấy tại Offset: \(hexOffset)\n"
                foundCount += 1
            }
        }
        if foundCount == 0 { textView.text += "Không tìm thấy.\n" }
    }
}
