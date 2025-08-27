import Vapor

func routes(_ app: Application) throws {
    app.get { req async in
        "It works!"
    }

    app.get("hello") { req async -> String in
        print("app.get(hello")
        return "Hello, world!"
    }
    
    app.get("hello", "vapor") { req -> String in
        print("app.get(hello,vapor)")
        return "Hello Vapor!"
    }
    
    app.get("hello", ":name") { req -> String in
      print("app.get(hello:name")
      guard let name = req.parameters.get("name") else {
        throw Abort(.internalServerError)
      }
      return "Hello, \(name)!"
    }
    
    app.get("hello", ":name", ":comp") { req -> String in
      print("app.get(hello:name:comp")
      guard let name = req.parameters.get("name") else {
        throw Abort(.internalServerError)
      }
      return "Hello, \(name)!"
    }
    
    app.post("info") { req -> String in
      let data = try req.content.decode(InfoData.self)
      return "Hello \(data.name)!"
    }

    // Server-Sent Events route
//    app.get("eventscursor") { req async -> Response in
//        let response = Response()
//        response.headers.replaceOrAdd(name: "Content-Type", value: "text/event-stream")
//        response.headers.replaceOrAdd(name: "Cache-Control", value: "no-cache")
//        response.headers.replaceOrAdd(name: "Connection", value: "keep-alive")
//        response.headers.replaceOrAdd(name: "Access-Control-Allow-Origin", value: "*")
//        
//        let stream = response.body.stream
//        let task = Task {
//            var counter = 0
//            while !Task.isCancelled {
//                do {
//                    let event = """
//                    id: \(counter)
//                    event: update
//                    data: {"message": "Server update \(counter)", "timestamp": "\(Date())"}
//                    
//                    """
//                    try await stream.write(.init(string: event))
//                    try await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
//                    counter += 1
//                } catch {
//                    break
//                }
//            }
//        }
//        
//        req.eventLoop.onTermination { _ in
//            task.cancel()
//        }
//        
//        return response
//    }

    app.get("events") { req -> Response in
        var headers = HTTPHeaders()
        headers.replaceOrAdd(name: .contentType, value: "text/event-stream; charset=utf-8")
        headers.replaceOrAdd(name: .cacheControl, value: "no-cache")
        headers.replaceOrAdd(name: .connection, value: "keep-alive")

        let res = Response(status: .ok, headers: headers)
        res.body = .init(
          asyncStream: { writer in
            // optional: let the client know we're alive
            try await writer.writeBuffer(ByteBuffer(string: ": connected\n\n"))

            // push a “tick” every second
            var i = 0
            while true {
              i += 1
              try Task.checkCancellation()              // stop if client disconnects
              try await writer.writeBuffer(ByteBuffer(string: "event: tick\n"))
              try await writer.writeBuffer(ByteBuffer(string: "data: \(i)\n\n"))
              try await Task.sleep(nanoseconds: 1_000_000_000)
            }

            // never reached in this loop; if you exit, end the stream:
            // try await writer.write(.end)
          },
          byteBufferAllocator: req.byteBufferAllocator
        )
        return res
    }

}

struct InfoData: Content {
    let name: String
}
