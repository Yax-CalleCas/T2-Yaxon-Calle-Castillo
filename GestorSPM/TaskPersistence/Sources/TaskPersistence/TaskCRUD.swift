import CoreData

public enum TaskCRUD {

    @discardableResult
    public static func create(name: String, context: NSManagedObjectContext) throws -> NSManagedObject {
        let object = NSEntityDescription.insertNewObject(forEntityName: "Task", into: context)
        object.setValue(name, forKey: "name")
        try context.save()
        return object
    }

    public static func read(context: NSManagedObjectContext) throws -> [NSManagedObject] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "Task")
        return try context.fetch(request)
    }

    public static func update(object: NSManagedObject, name: String, context: NSManagedObjectContext) throws {
        object.setValue(name, forKey: "name")
        try context.save()
    }

    public static func delete(object: NSManagedObject, context: NSManagedObjectContext) throws {
        context.delete(object)
        try context.save()
    }
}
