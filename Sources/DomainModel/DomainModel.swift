struct DomainModel {
    var text = "Hello, World!"
        // Leave this here; this value is also tested in the tests,
        // and serves to make sure that everything is working correctly
        // in the testing harness and framework.
}

////////////////////////////////////
// Money
//
public struct Money {
    let amount: Int
    let currency: String
  
    // "USD", "GBP", "CAN", "EUR"
    static let rates: [String: Double] = [
        "USD": 1.0,
        "GBP": 0.5,
        "EUR": 1.5,
        "CAN": 1.25
    ]
    
    func convert(_ newCurrency: String) -> Money {
        let fromRate = Money.rates[currency]!
        let toRate = Money.rates[newCurrency]!
        
        // normalize through USD
        let usd = Double(amount) / fromRate
        let newAmount = usd * toRate
        
        return Money(amount: Int(newAmount.rounded()), currency: newCurrency)
    }
    
    func add(_ other: Money) -> Money {
        let convertedSelf = self.convert(other.currency)
        return Money(amount: convertedSelf.amount + other.amount, currency: other.currency)
    }
    
    func subtract(_ other: Money) -> Money {
        let convertedSelf = self.convert(other.currency)
        return Money(amount: convertedSelf.amount - other.amount, currency: other.currency)
    }
    
}

////////////////////////////////////
// Job
//
public class Job {
    var title: String
    var type: JobType
    public enum JobType {
        case Hourly(Double)
        case Salary(UInt)
    }
    
    init(title: String, type: JobType) {
        self.title = title
        self.type = type
    }
    
    public func calculateIncome(_ hours: Int) -> Int {
        switch type {
        case .Salary(let yearly):
            return Int(yearly)
        case .Hourly(let rate):
            return Int(rate * Double(hours))
        }
    }
    
    public func raise(byAmount amount: Double) {
        switch type {
        case .Hourly(let rate):
            type = .Hourly(rate + amount)
        case .Salary(let yearly):
            type = .Salary(yearly + UInt(amount))
        }
    }
    
    public func raise(byPercent percent: Double) {
        switch type {
        case .Hourly(let rate):
            type = .Hourly(rate * (1 + percent))
        case .Salary(let yearly):
            let newSalary = Double(yearly) * (1 + percent)
            type = .Salary(UInt(newSalary))
        }
    }
}

////////////////////////////////////
// Person
//
public class Person {
    var firstName: String
    var lastName: String
    var age: Int
    private var _job: Job? = nil
    private var _spouse: Person? = nil
    
    var job: Job? {
        get { _job }
        set {
            if age >= 16 {
                _job = newValue
            } else {
                _job = nil
            }
        }
    }
    var spouse: Person? {
        get { _spouse }
        set {
            if age >= 18 {
                _spouse = newValue
            } else {
                _spouse = nil
            }
        }
    }
    
    public init(firstName: String, lastName: String, age: Int) {
        self.firstName = firstName
        self.lastName = lastName
        self.age = age
    }
    
    public func toString() -> String {
        let jobStr = job == nil ? "nil" : {
            switch job!.type {
            case .Hourly(let r): return "Hourly(\(r))"
            case .Salary(let s): return "Salary(\(s))"
            }
        }()
        
        let spouseStr = spouse?.firstName ?? "nil"
        
        return "[Person: firstName:\(firstName) lastName:\(lastName) age:\(age) job:\(jobStr) spouse:\(spouseStr)]"
    }

}

////////////////////////////////////
// Family
//
public class Family {
    private var members: [Person] = []
    public init(spouse1: Person, spouse2: Person) {
        spouse1.spouse = spouse2
        spouse2.spouse = spouse1
        
        members.append(spouse1)
        members.append(spouse2)
    }
    @discardableResult
    public func haveChild(_ child: Person) -> Person {
        members.append(child)
        return child
    }
    
    public func householdIncome() -> Int {
        var total = 0
        
        for member in members {
            if let job = member.job {
                total += job.calculateIncome(2000)
            }
        }
        
        return total
    }
    
}
