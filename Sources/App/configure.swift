import Vapor

// configures your application
public func configure(_ app: Application) async throws {
    // uncomment to serve files from /Public folder
    // app.middleware.use(FileMiddleware(publicDirectory: app.directory.publicDirectory))

    let cors = CORSMiddleware.Configuration(
        allowedOrigin: CORSMiddleware.AllowOriginSetting.all, // sends Access-Control-Allow-Origin: *
        allowedMethods: [.GET, .POST, .PUT, .OPTIONS, .DELETE, .PATCH],
        allowedHeaders: [
            .accept, .authorization, .contentType, .origin, .xRequestedWith,
            .userAgent, .accessControlAllowOrigin, .cacheControl, .pragma
        ]
    )
    app.middleware.use(CORSMiddleware(configuration: cors))

    try routes(app)
}
