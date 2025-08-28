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
    app.get("events") { request -> Response in
        var headers = HTTPHeaders()
        headers.replaceOrAdd(name: .contentType, value: "text/event-stream; charset=utf-8")
        headers.replaceOrAdd(name: .cacheControl, value: "no-cache")
        headers.replaceOrAdd(name: .connection, value: "keep-alive")
        //        headers.replaceOrAdd(name: "Access-Control-Allow-Origin", value: "*")

        let response = Response(status: .ok, headers: headers)
        response.body = .init(
            asyncStream: { writer in
                do {
                    print("New connection")
                    // Optional: Confirm to client a connection has been received
                    try await writer.writeBuffer(ByteBuffer(string: ": connected\n\n"))

                    // Push a 'tick' periodically
                    var i = 0
                    while true {
                      i += 1
                      try Task.checkCancellation()              // Stop if current Task is cancelled (i.e. if client disconnects)
                      try await writer.writeBuffer(ByteBuffer(string: "event: tick\n"))
                      try await writer.writeBuffer(ByteBuffer(string: "data: \(i)\n\n"))
                      try await Task.sleep(nanoseconds: 1_000_000_000)     // 1 sec
                    }
                } catch {
                    print("A write threw error or Task was cancelled")
                }
                
                // When code reaches this far, end the stream. This step is mandatory, as a a stream has to be ended before it gets deallocated
                 try? await writer.write(.end)
          },
          byteBufferAllocator: request.byteBufferAllocator
        )
        return response
    }
}

struct InfoData: Content {
    let name: String
}
