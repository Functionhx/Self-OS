import Foundation

protocol HabitRepository {
    func activeHabits() -> [Habit]
    func addHabit(name: String, icon: String) throws
    func updateHabit(_ habit: Habit, name: String, icon: String) throws
    func archive(_ habit: Habit) throws
    func checkIns(on date: Date) -> [HabitCheckIn]
    func toggleCheckIn(habit: Habit, on date: Date) throws
}
