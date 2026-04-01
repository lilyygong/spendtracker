import Foundation

enum DateHelpers {
    static let calendar = Calendar.current

    static func startOfCurrentMonth() -> Date {
        let components = calendar.dateComponents([.year, .month], from: .now)
        return calendar.date(from: components) ?? .now
    }

    static func endOfCurrentMonth() -> Date {
        guard let start = calendar.date(from: calendar.dateComponents([.year, .month], from: .now)),
              let end = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: start)
        else { return .now }
        return calendar.endOfDay(for: end)
    }

    static func currentMonthYearString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: .now)
    }

    static func currentMonthKey() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM"
        return formatter.string(from: .now)
    }

    static func sectionDateString(from date: Date) -> String {
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
    }

    private static func endOfDay(for date: Date) -> Date {
        calendar.date(bySettingHour: 23, minute: 59, second: 59, of: date) ?? date
    }
}

extension Calendar {
    func endOfDay(for date: Date) -> Date {
        self.date(bySettingHour: 23, minute: 59, second: 59, of: date) ?? date
    }
}
