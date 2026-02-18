// Utilities/CSVDocument.swift
// HabitGrid – FileDocument wrapper for CSV export via .fileExporter

import SwiftUI
import UniformTypeIdentifiers

// MARK: - CSVDocument

/// A `FileDocument` that wraps a plain-text CSV string so it can be
/// exported via SwiftUI's `.fileExporter` modifier or shared via a
/// UIActivityViewController share sheet.
struct CSVDocument: FileDocument {

    static var readableContentTypes: [UTType] { [.commaSeparatedText] }

    let csvString: String
    let filename: String

    init(csvString: String, filename: String = "HabitGrid.csv") {
        self.csvString = csvString
        self.filename  = filename
    }

    init(configuration: ReadConfiguration) throws {
        if let data = configuration.file.regularFileContents,
           let str  = String(data: data, encoding: .utf8) {
            csvString = str
        } else {
            csvString = ""
        }
        filename = "HabitGrid.csv"
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let data = Data(csvString.utf8)
        return FileWrapper(regularFileWithContents: data)
    }
}