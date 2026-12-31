// LAB 16 - Part 8: MongoDB implementation (UAMS). All data is fictional.
// VS Code: select ONE block (including its use('uams') line), then run
// "MongoDB: Run Selected Lines From Playground". Run blocks in order.

// ---------- 0. Reset (makes the script repeatable) ----------
use('uams');
db.students.drop();
db.sections.drop();
db.activity.drop();

// ---------- 1. insertOne (with nested object and array) ----------
use('uams');
db.students.insertOne({
  _id: 'S001',
  name: 'Ali Raza',
  program: { code: 'BSCS', name: 'BS Computer Science', department: 'Computer Science' },
  semester: 5,
  contact: { email: 'ali.raza@example.edu', city: 'Lahore' },
  courses: ['CS301', 'CS302']
});

// ---------- 2. insertMany ----------
use('uams');
db.students.insertMany([
  { _id: 'S002', name: 'Sara Khan', program: { code: 'BSCS', name: 'BS Computer Science', department: 'Computer Science' },
    semester: 5, contact: { email: 'sara.khan@example.edu', city: 'Islamabad' }, courses: ['CS301', 'CS303'] },
  { _id: 'S003', name: 'Hamza Ahmed', program: { code: 'BSSE', name: 'BS Software Engineering', department: 'Software Engineering' },
    semester: 3, contact: { email: 'hamza.ahmed@example.edu', city: 'Karachi' }, courses: ['SE201', 'CS302'] },
  { _id: 'S999', name: 'Test Student', program: { code: 'TEST', name: 'Test', department: 'Test' },
    semester: 1, contact: { email: 'test@example.edu', city: 'Multan' }, courses: [] }
]);

use('uams');
db.sections.insertMany([
  { _id: 'SEC01', course: { code: 'CS301', title: 'Advanced DBMS' }, instructor: 'Dr. Nadia', semester: 'Fall 2026',
    schedule: { day: 'Monday', room: 'B-12' }, students: ['S001', 'S002'] },
  { _id: 'SEC02', course: { code: 'CS302', title: 'Operating Systems' }, instructor: 'Mr. Bilal', semester: 'Fall 2026',
    schedule: { day: 'Tuesday', room: 'A-04' }, students: ['S001', 'S003'] }
]);

use('uams');
db.activity.insertMany([
  { studentId: 'S001', type: 'login', minutes: 30, at: new Date('2026-12-01') },
  { studentId: 'S001', type: 'quiz', minutes: 20, at: new Date('2026-12-02') },
  { studentId: 'S002', type: 'login', minutes: 45, at: new Date('2026-12-02') },
  { studentId: 'S003', type: 'video', minutes: 60, at: new Date('2026-12-03') }
]);

// ---------- 3. find: filter + projection ----------
use('uams');
db.students.find({ semester: 5 }, { _id: 0, name: 1, 'program.code': 1 });

// ---------- 4. Nested object query ----------
use('uams');
db.students.find({ 'contact.city': 'Islamabad' }, { name: 1, contact: 1 });

// ---------- 5. Array query ----------
use('uams');
db.students.find({ courses: 'CS302' }, { name: 1, courses: 1 });

// ---------- 6. update, then verify ----------
use('uams');
db.students.updateOne({ _id: 'S001' }, { $set: { semester: 6 } });

use('uams');
db.students.findOne({ _id: 'S001' });

// ---------- 7. delete, then verify (result should be 0) ----------
use('uams');
db.students.deleteOne({ _id: 'S999' });

use('uams');
db.students.countDocuments({ _id: 'S999' });

// ---------- 8. Aggregation: activity summary per student ----------
use('uams');
db.activity.aggregate([
  { $group: { _id: '$studentId', totalActivities: { $sum: 1 }, totalMinutes: { $sum: '$minutes' } } },
  { $sort: { totalMinutes: -1 } }
]);

// ---------- 9. explain BEFORE index (expect COLLSCAN) ----------
use('uams');
db.activity.find({ studentId: 'S001' }).sort({ at: -1 }).explain('executionStats');

// ---------- 10. Create index ----------
use('uams');
db.activity.createIndex({ studentId: 1, at: -1 });

// ---------- 11. explain AFTER index (expect IXSCAN) ----------
use('uams');
db.activity.find({ studentId: 'S001' }).sort({ at: -1 }).explain('executionStats');

/*
REPORT NOTE - why this document structure?
A student's program, contact and course codes are usually read together, so they
are embedded in one document and need no joins. In SQL Server the same data is
split into Student, Program, Department and Enrollment tables linked by foreign
keys. The trade-off: embedded program details are duplicated and MongoDB does not
enforce foreign keys, so SQL Server stays the source of truth. Activity is kept in
its own collection because it grows without limit.
*/
