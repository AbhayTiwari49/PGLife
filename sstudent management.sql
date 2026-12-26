"""
Student Management System
--------------------------
A console-based application to manage student records using SQLite
for persistent storage.

Features:
- Add new student
- View all students
- Search student by ID or name
- Update student details
- Delete student
- Add/View grades for a student
- Calculate average grade / class performance

Run: python student_management_system.py
"""

import sqlite3
import os
from datetime import datetime

DB_NAME = "students.db"


# ------------------------- DATABASE SETUP ------------------------- #

def get_connection():
    conn = sqlite3.connect(DB_NAME)
    conn.execute("PRAGMA foreign_keys = ON")
    return conn


def initialize_db():
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        CREATE TABLE IF NOT EXISTS students (
            student_id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            age INTEGER,
            gender TEXT,
            course TEXT,
            email TEXT UNIQUE,
            enrolled_on TEXT
        )
    """)

    cursor.execute("""
        CREATE TABLE IF NOT EXISTS grades (
            grade_id INTEGER PRIMARY KEY AUTOINCREMENT,
            student_id INTEGER,
            subject TEXT NOT NULL,
            marks REAL NOT NULL,
            FOREIGN KEY (student_id) REFERENCES students (student_id)
                ON DELETE CASCADE
        )
    """)

    conn.commit()
    conn.close()


# ------------------------- STUDENT OPERATIONS ------------------------- #

def add_student():
    print("\n--- Add New Student ---")
    name = input("Enter name: ").strip()
    if not name:
        print("Name cannot be empty.")
        return

    age = input("Enter age: ").strip()
    gender = input("Enter gender (M/F/O): ").strip()
    course = input("Enter course: ").strip()
    email = input("Enter email: ").strip()

    try:
        age = int(age) if age else None
    except ValueError:
        print("Invalid age. Must be a number.")
        return

    conn = get_connection()
    cursor = conn.cursor()
    try:
        cursor.execute("""
            INSERT INTO students (name, age, gender, course, email, enrolled_on)
            VALUES (?, ?, ?, ?, ?, ?)
        """, (name, age, gender, course, email, datetime.now().strftime("%Y-%m-%d")))
        conn.commit()
        print(f"Student '{name}' added successfully with ID {cursor.lastrowid}.")
    except sqlite3.IntegrityError:
        print("Error: A student with this email already exists.")
    finally:
        conn.close()


def view_all_students():
    print("\n--- All Students ---")
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT * FROM students ORDER BY student_id")
    rows = cursor.fetchall()
    conn.close()

    if not rows:
        print("No student records found.")
        return

    print(f"{'ID':<5}{'Name':<20}{'Age':<5}{'Gender':<8}{'Course':<15}{'Email':<25}{'Enrolled On'}")
    print("-" * 90)
    for row in rows:
        print(f"{row[0]:<5}{row[1]:<20}{str(row[2]):<5}{str(row[3]):<8}{str(row[4]):<15}{str(row[5]):<25}{row[6]}")


def search_student():
    print("\n--- Search Student ---")
    print("1. Search by ID")
    print("2. Search by Name")
    choice = input("Choose an option: ").strip()

    conn = get_connection()
    cursor = conn.cursor()

    if choice == "1":
        sid = input("Enter student ID: ").strip()
        cursor.execute("SELECT * FROM students WHERE student_id = ?", (sid,))
    elif choice == "2":
        name = input("Enter name (or part of it): ").strip()
        cursor.execute("SELECT * FROM students WHERE name LIKE ?", (f"%{name}%",))
    else:
        print("Invalid choice.")
        conn.close()
        return

    rows = cursor.fetchall()
    conn.close()

    if not rows:
        print("No matching student found.")
        return

    for row in rows:
        print(f"\nID: {row[0]}\nName: {row[1]}\nAge: {row[2]}\nGender: {row[3]}"
              f"\nCourse: {row[4]}\nEmail: {row[5]}\nEnrolled On: {row[6]}")


def update_student():
    print("\n--- Update Student ---")
    sid = input("Enter student ID to update: ").strip()

    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT * FROM students WHERE student_id = ?", (sid,))
    student = cursor.fetchone()

    if not student:
        print("Student not found.")
        conn.close()
        return

    print("Leave field blank to keep current value.")
    name = input(f"Name [{student[1]}]: ").strip() or student[1]
    age_input = input(f"Age [{student[2]}]: ").strip()
    age = int(age_input) if age_input else student[2]
    gender = input(f"Gender [{student[3]}]: ").strip() or student[3]
    course = input(f"Course [{student[4]}]: ").strip() or student[4]
    email = input(f"Email [{student[5]}]: ").strip() or student[5]

    cursor.execute("""
        UPDATE students
        SET name = ?, age = ?, gender = ?, course = ?, email = ?
        WHERE student_id = ?
    """, (name, age, gender, course, email, sid))
    conn.commit()
    conn.close()
    print("Student updated successfully.")


def delete_student():
    print("\n--- Delete Student ---")
    sid = input("Enter student ID to delete: ").strip()

    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT name FROM students WHERE student_id = ?", (sid,))
    student = cursor.fetchone()

    if not student:
        print("Student not found.")
        conn.close()
        return

    confirm = input(f"Are you sure you want to delete '{student[0]}'? (y/n): ").strip().lower()
    if confirm == "y":
        cursor.execute("DELETE FROM grades WHERE student_id = ?", (sid,))
        cursor.execute("DELETE FROM students WHERE student_id = ?", (sid,))
        conn.commit()
        print("Student deleted successfully.")
    else:
        print("Deletion cancelled.")
    conn.close()


# ------------------------- GRADE OPERATIONS ------------------------- #

def add_grade():
    print("\n--- Add Grade ---")
    sid = input("Enter student ID: ").strip()

    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT name FROM students WHERE student_id = ?", (sid,))
    student = cursor.fetchone()

    if not student:
        print("Student not found.")
        conn.close()
        return

    subject = input("Enter subject: ").strip()
    marks = input("Enter marks (0-100): ").strip()

    try:
        marks = float(marks)
        if not (0 <= marks <= 100):
            raise ValueError
    except ValueError:
        print("Invalid marks. Must be a number between 0 and 100.")
        conn.close()
        return

    cursor.execute("INSERT INTO grades (student_id, subject, marks) VALUES (?, ?, ?)",
                   (sid, subject, marks))
    conn.commit()
    conn.close()
    print(f"Grade added for {student[0]} in {subject}.")


def view_grades():
    print("\n--- View Grades ---")
    sid = input("Enter student ID: ").strip()

    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT name FROM students WHERE student_id = ?", (sid,))
    student = cursor.fetchone()

    if not student:
        print("Student not found.")
        conn.close()
        return

    cursor.execute("SELECT subject, marks FROM grades WHERE student_id = ?", (sid,))
    grades = cursor.fetchall()
    conn.close()

    if not grades:
        print(f"No grades recorded for {student[0]}.")
        return

    print(f"\nGrades for {student[0]}:")
    total = 0
    for subject, marks in grades:
        print(f"  {subject:<20}: {marks}")
        total += marks
    average = total / len(grades)
    print(f"\nAverage: {average:.2f}")


def class_performance():
    print("\n--- Class Performance Overview ---")
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("""
        SELECT s.name, AVG(g.marks) as avg_marks
        FROM students s
        JOIN grades g ON s.student_id = g.student_id
        GROUP BY s.student_id
        ORDER BY avg_marks DESC
    """)
    results = cursor.fetchall()
    conn.close()

    if not results:
        print("No grade data available yet.")
        return

    print(f"{'Rank':<6}{'Name':<20}{'Average Marks'}")
    print("-" * 40)
    for i, (name, avg) in enumerate(results, start=1):
        print(f"{i:<6}{name:<20}{avg:.2f}")


# ------------------------- MAIN MENU ------------------------- #

def main_menu():
    initialize_db()
    while True:
        print("\n" + "=" * 40)
        print("     STUDENT MANAGEMENT SYSTEM")
        print("=" * 40)
        print("1. Add Student")
        print("2. View All Students")
        print("3. Search Student")
        print("4. Update Student")
        print("5. Delete Student")
        print("6. Add Grade")
        print("7. View Grades for a Student")
        print("8. Class Performance Overview")
        print("9. Exit")

        choice = input("\nEnter your choice (1-9): ").strip()

        if choice == "1":
            add_student()
        elif choice == "2":
            view_all_students()
        elif choice == "3":
            search_student()
        elif choice == "4":
            update_student()
        elif choice == "5":
            delete_student()
        elif choice == "6":
            add_grade()
        elif choice == "7":
            view_grades()
        elif choice == "8":
            class_performance()
        elif choice == "9":
            print("Goodbye!")
            break
        else:
            print("Invalid choice. Please enter a number between 1 and 9.")


if __name__ == "__main__":
    main_menu()