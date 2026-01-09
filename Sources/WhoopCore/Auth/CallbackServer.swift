import Foundation

/// Simple HTTP server for OAuth callback
public actor CallbackServer {
    private let port: Int

    public init(port: Int) {
        self.port = port
    }

    /// Wait for OAuth callback and return code + state
    public func waitForCallback() async throws -> (code: String, state: String) {
        let serverSocket = socket(AF_INET, SOCK_STREAM, 0)
        guard serverSocket >= 0 else {
            throw WhoopError.serverError("Failed to create socket")
        }
        
        defer { close(serverSocket) }
        
        var opt: Int32 = 1
        setsockopt(serverSocket, SOL_SOCKET, SO_REUSEADDR, &opt, socklen_t(MemoryLayout<Int32>.size))
        
        var addr = sockaddr_in()
        addr.sin_family = sa_family_t(AF_INET)
        addr.sin_port = in_port_t(port).bigEndian
        addr.sin_addr.s_addr = INADDR_ANY.bigEndian
        
        let bindResult = withUnsafePointer(to: &addr) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                bind(serverSocket, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        
        guard bindResult >= 0 else {
            throw WhoopError.serverError("Failed to bind to port \(port)")
        }
        
        guard listen(serverSocket, 1) >= 0 else {
            throw WhoopError.serverError("Failed to listen")
        }
        
        // Accept connection
        var clientAddr = sockaddr_in()
        var clientAddrLen = socklen_t(MemoryLayout<sockaddr_in>.size)
        
        let clientSocket = withUnsafeMutablePointer(to: &clientAddr) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                accept(serverSocket, $0, &clientAddrLen)
            }
        }
        
        guard clientSocket >= 0 else {
            throw WhoopError.serverError("Failed to accept connection")
        }
        
        defer { close(clientSocket) }
        
        // Read request
        var buffer = [UInt8](repeating: 0, count: 4096)
        let bytesRead = read(clientSocket, &buffer, buffer.count - 1)
        
        guard bytesRead > 0 else {
            throw WhoopError.serverError("Failed to read request")
        }
        
        // Truncate at null terminator or bytesRead
        let endIndex = buffer.prefix(bytesRead).firstIndex(of: 0) ?? bytesRead
        let request = String(decoding: buffer[..<endIndex], as: UTF8.self)
        
        // Parse request
        guard let (code, state) = parseCallback(request) else {
            // Send error response
            let errorHTML = """
                <!DOCTYPE html>
                <html>
                <head>
                    <meta charset="utf-8">
                    <meta name="viewport" content="width=device-width, initial-scale=1">
                    <title>WhoopKit - Error</title>
                    <style>
                        * { margin: 0; padding: 0; box-sizing: border-box; }
                        body {
                            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
                            min-height: 100vh;
                            display: flex;
                            align-items: center;
                            justify-content: center;
                            background: linear-gradient(135deg, #1a1a2e 0%, #16213e 100%);
                            color: #fff;
                        }
                        .container {
                            text-align: center;
                            padding: 3rem;
                            background: rgba(255,255,255,0.05);
                            border-radius: 20px;
                            backdrop-filter: blur(10px);
                            border: 1px solid rgba(255,255,255,0.1);
                            max-width: 400px;
                        }
                        .icon {
                            width: 80px;
                            height: 80px;
                            background: linear-gradient(135deg, #e74c3c 0%, #c0392b 100%);
                            border-radius: 50%;
                            display: flex;
                            align-items: center;
                            justify-content: center;
                            margin: 0 auto 1.5rem;
                            font-size: 40px;
                            box-shadow: 0 10px 30px rgba(231,76,60,0.3);
                        }
                        h1 { font-size: 1.8rem; margin-bottom: 0.5rem; }
                        p { color: rgba(255,255,255,0.7); font-size: 1rem; }
                    </style>
                </head>
                <body>
                    <div class="container">
                        <div class="icon">✕</div>
                        <h1>Authentication Failed</h1>
                        <p>Invalid callback received. Please try again.</p>
                    </div>
                </body>
                </html>
                """
            let errorResponse = "HTTP/1.1 400 Bad Request\r\nContent-Type: text/html; charset=utf-8\r\nConnection: close\r\n\r\n\(errorHTML)"
            _ = errorResponse.withCString { write(clientSocket, $0, strlen($0)) }
            throw WhoopError.invalidCallback
        }
        
        // Send success response
        let successHTML = """
            <!DOCTYPE html>
            <html>
            <head>
                <meta charset="utf-8">
                <meta name="viewport" content="width=device-width, initial-scale=1">
                <title>WhoopKit - Authenticated</title>
                <style>
                    * { margin: 0; padding: 0; box-sizing: border-box; }
                    body {
                        font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
                        min-height: 100vh;
                        display: flex;
                        align-items: center;
                        justify-content: center;
                        background: linear-gradient(135deg, #1a1a2e 0%, #16213e 100%);
                        color: #fff;
                    }
                    .container {
                        text-align: center;
                        padding: 3rem;
                        background: rgba(255,255,255,0.05);
                        border-radius: 20px;
                        backdrop-filter: blur(10px);
                        border: 1px solid rgba(255,255,255,0.1);
                        max-width: 400px;
                    }
                    .checkmark {
                        width: 80px;
                        height: 80px;
                        background: linear-gradient(135deg, #00b894 0%, #00cec9 100%);
                        border-radius: 50%;
                        display: flex;
                        align-items: center;
                        justify-content: center;
                        margin: 0 auto 1.5rem;
                        font-size: 40px;
                        box-shadow: 0 10px 30px rgba(0,206,201,0.3);
                    }
                    h1 {
                        font-size: 1.8rem;
                        margin-bottom: 0.5rem;
                        font-weight: 600;
                    }
                    p {
                        color: rgba(255,255,255,0.7);
                        font-size: 1rem;
                        margin-bottom: 1.5rem;
                    }
                    .brand {
                        display: flex;
                        align-items: center;
                        justify-content: center;
                        gap: 0.5rem;
                        color: rgba(255,255,255,0.5);
                        font-size: 0.85rem;
                    }
                    .brand span { font-size: 1.2rem; }
                </style>
            </head>
            <body>
                <div class="container">
                    <div class="checkmark">✓</div>
                    <h1>Authentication Successful</h1>
                    <p>You can close this window and return to the terminal.</p>
                    <div class="brand">
                        <span>💪</span> WhoopKit
                    </div>
                </div>
                <script>setTimeout(() => window.close(), 3000);</script>
            </body>
            </html>
            """
        let successResponse = "HTTP/1.1 200 OK\r\nContent-Type: text/html; charset=utf-8\r\nConnection: close\r\n\r\n\(successHTML)"
        _ = successResponse.withCString { write(clientSocket, $0, strlen($0)) }
        
        return (code, state)
    }
    
    private func parseCallback(_ request: String) -> (code: String, state: String)? {
        // Parse GET request line
        guard let firstLine = request.split(separator: "\r\n").first,
              firstLine.hasPrefix("GET") else { return nil }
        
        let parts = firstLine.split(separator: " ")
        guard parts.count >= 2 else { return nil }
        
        let urlString = String(parts[1])
        guard let components = URLComponents(string: urlString) else { return nil }
        
        let queryItems = components.queryItems ?? []
        let code = queryItems.first { $0.name == "code" }?.value
        let state = queryItems.first { $0.name == "state" }?.value
        
        guard let code, let state else { return nil }
        return (code, state)
    }
}
