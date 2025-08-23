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

}

struct InfoData: Content {
    let name: String
}
