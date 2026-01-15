//
//  DbManager.swift
//  NEA checkers game
//
//  Created by Riccardo Sasso on 22/02/2025.
//
import Foundation
import GRDB


struct CbUser: Codable, FetchableRecord, MutablePersistableRecord, Equatable, Hashable {
    var id: Int64?
    var name: String
    var password: String
    
    static var databaseTableName = "users"
    
    // Update auto-incremented id upon successful insertion
    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }
}

struct CbGame: Codable, FetchableRecord, MutablePersistableRecord, Equatable, Hashable{
    var id: Int64?
    var userId: Int64 //foreign key
    var isWon: Bool
    var startDate: Date
    var endDate: Date
    
    static var databaseTableName = "games"
    // Update auto-incremented id upon successful insertion
    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }
}

struct CbMove: Codable, FetchableRecord, PersistableRecord, Equatable, Hashable{
    var gameId: Int64
    var moveId: Int64
    var move: String
    
    static var databaseTableName = "moves"
}


final class DatabaseManger {
    // this allows there to only be one instance of the db, which is then shared around.
    static let shared = DatabaseManger()
    // this is done so that the connection is always the same
    var dbQueue: DatabaseQueue?
    
    private init(){
        setUpDatabase()
    }
    
    private func setUpDatabase(){
        do {
            let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            let databaseURL = documentsURL.appendingPathComponent("database.sqlite")
            
            dbQueue = try DatabaseQueue(path: databaseURL.path)
            print(databaseURL.path)
            
            var migrator = DatabaseMigrator()
            migrator.registerMigration("CreateMyTable"){ db in
                try db.create(table: "users", ifNotExists: true) { t in
                    t.autoIncrementedPrimaryKey("id")
                    t.column("name", .text).notNull().unique()
                    t.column("password", . text).notNull()
                }
                try db.create(table: "games", ifNotExists: true) { t in
                    t.autoIncrementedPrimaryKey("id")
                    t.column("userId", .integer).notNull().references("users", onDelete: .cascade)
                    t.column("isWon", .boolean).notNull()
                    t.column("startDate", .datetime).notNull()
                    t.column("endDate", .datetime).notNull()
                }
                try db.create(table: "moves", ifNotExists: true) { t in
                    t.column("gameId", .integer).notNull().references("games", onDelete: .cascade)
                    t.column("moveId", .integer).notNull()
                    t.column("move", .text).notNull()
                    t.primaryKey(["gameId","moveId"])
                    
                }
            }
            
            try migrator.migrate(dbQueue!)
            
            //            try dbQueue?.write { db in
            //                try CbUser(id: nil, name: "Riccardo", password: "securepassword123").insert(db)
            //            }
            //            print("User successfully inserted!")
            //            let users: [CbUser]? = try dbQueue?.read { db in
            //                try CbUser.fetchAll(db)
            //            }
            //            users?.forEach { user in
            //                print(user)
            //            }
            
        } catch {
            print("Error opening database: \(error)")
        }
    }
    
    func findUserWithPw(user: String, pw: String) -> CbUser? {
        do {
            let u = try dbQueue?.read { db in
                try CbUser.fetchOne(db, sql: "SELECT * from users WHERE name = ? and password = ?", arguments: [user, pw])
            }
            return u
        }
        catch {
            print("Error opening database: \(error)")
            return nil
        }
    }
    
    // returns true if success
    func addUserWithPw(user aUser: String, pw aPw: String) -> CbUser? {
        let user = aUser.trimmingCharacters(in: .whitespaces)
        let pw = aPw.trimmingCharacters(in: .whitespaces)
        
        guard !user.isEmpty, !pw.isEmpty else { return nil }
        
        do{
            return try dbQueue?.write{ db in
                var u = CbUser(name: user, password: pw)
                try u.insert(db)
                return u
            }
        }catch{
            print("Error opening database: \(error)")
            return nil
        }
    }
    
    func fetchUsers() -> [CbUser] {
        do {
            let list = try dbQueue?.read { db in
                try CbUser.fetchAll(db)
            } ?? []
            return list
        }
        catch {
            print("Error opening database: \(error)")
            return []
        }
    }
    
    func deleteUser(userToDelete: CbUser) {
        do {
            _ = try dbQueue?.write { db in
                try userToDelete.delete(db)
            }
        } catch {
            print("Error deleting user: \(error)")
        }
    }
    
    func saveGame(user: CbUser?, startDate: Date, isWon: Bool, moves: [String]) {
        if user == nil { return }
        let playerId = user!.id
        
        guard playerId != nil else { return }
        
        do {
            try dbQueue?.write{ db in
                var g = CbGame(userId: playerId!, isWon: isWon, startDate: startDate, endDate: Date())
                try g.insert(db)
                // insert moves
                try moves.enumerated().forEach { (index, m) in
                    try CbMove(gameId: g.id!, moveId: Int64(index), move: m).insert(db)
                }
            }
        } catch {
            print("Error deleting user: \(error)")
        }
    }
    
    func fetchGamesFromUser(userId: Int64) -> [CbGame]{
        do{
            let games = try dbQueue?.read { db in
                try CbGame.fetchAll(db, sql: "SELECT * from games WHERE userId = ?", arguments: [userId])
            } ?? []
            return games
        } catch{
            print("Error opening database: \(error)")
            return []
        }
    }
    
    func fetcMovesFromGame(gameId: Int64) -> [CbMove]{
        do{
            let moves = try dbQueue?.read { db in
                try CbMove.fetchAll(db, sql: "SELECT * from moves WHERE gameId = ?", arguments: [gameId])
            } ?? []
            return moves
        }catch {
            print("Error opening database: \(error)")
            return []
        }
    }
}
