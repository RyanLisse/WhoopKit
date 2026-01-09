import Foundation

/// Simple .env file loader
public enum DotEnv {
    
    /// Load .env file from current directory or specified path
    /// Sets environment variables for the current process
    @discardableResult
    public static func load(path: String? = nil) -> Bool {
        let filePath = path ?? FileManager.default.currentDirectoryPath + "/.env"
        
        guard let contents = try? String(contentsOfFile: filePath, encoding: .utf8) else {
            return false
        }
        
        for line in contents.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            
            // Skip empty lines and comments
            guard !trimmed.isEmpty, !trimmed.hasPrefix("#") else { continue }
            
            // Parse KEY=VALUE
            let parts = trimmed.split(separator: "=", maxSplits: 1)
            guard parts.count == 2 else { continue }
            
            let key = String(parts[0]).trimmingCharacters(in: .whitespaces)
            var value = String(parts[1]).trimmingCharacters(in: .whitespaces)
            
            // Remove surrounding quotes if present
            if (value.hasPrefix("\"") && value.hasSuffix("\"")) ||
               (value.hasPrefix("'") && value.hasSuffix("'")) {
                value = String(value.dropFirst().dropLast())
            }
            
            setenv(key, value, 1)
        }
        
        return true
    }
}
