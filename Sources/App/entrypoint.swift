import Vapor
import Dispatch
import Logging

/// This extension is temporary and can be removed once Vapor gets this support.
private extension Vapor.Application {
    static let baseExecutionQueue = DispatchQueue(label: "vapor.codes.entrypoint")
    
    func runFromAsyncMainEntrypoint() async throws {
        try await withCheckedThrowingContinuation { continuation in
            Vapor.Application.baseExecutionQueue.async { [self] in
                do {
                    try self.run()
                    continuation.resume()
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}

@main
enum Entrypoint {
    static func main() async throws {
        
          let app = try await Application.make(.detect())
          do {
              try await configure(app)
              try routes(app)
              try await app.execute()
          } catch {
            // Ensure cleanup even if execute/config/routes throw
            try await app.asyncShutdown()
            throw error
          }
          try await app.asyncShutdown()
    }
}
