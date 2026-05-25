import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:csv/csv.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:excel/excel.dart';
import '../models/models.dart';

class AttendanceRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  AttendanceRepository({FirebaseAuth? auth, FirebaseFirestore? db})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  // --- Section 1: Authentication ---

  Future<Professor> register(String name, String email, String password) async {
    final userCredential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = userCredential.user!.uid;

    final professor = Professor(id: uid, name: name, email: email);
    await _db.collection('professors').doc(uid).set(professor.toJson());
    
    return professor;
  }

  Future<Professor> login(String email, String password) async {
    final userCredential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = userCredential.user!.uid;
    
    final doc = await _db.collection('professors').doc(uid).get();
    if (!doc.exists) {
      throw Exception('Professor profile not found');
    }
    
    return Professor.fromJson({...doc.data()!, 'id': doc.id});
  }

  Future<Professor> signInWithGoogle() async {
    await GoogleSignIn.instance.initialize();
    final googleUser = await GoogleSignIn.instance.authenticate();

    final googleAuth = googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    final userCredential = await _auth.signInWithCredential(credential);
    final uid = userCredential.user!.uid;

    final doc = await _db.collection('professors').doc(uid).get();
    if (!doc.exists) {
      // First time signing in with this Google account, create professor doc
      final professor = Professor(
        id: uid,
        name: userCredential.user!.displayName ?? 'Google User',
        email: userCredential.user!.email ?? '',
      );
      await _db.collection('professors').doc(uid).set(professor.toJson());
      return professor;
    }

    return Professor.fromJson({...doc.data()!, 'id': doc.id});
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Stream<User?> authStateChanges() {
    return _auth.authStateChanges();
  }

  Future<Professor?> currentProfessor() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    
    final doc = await _db.collection('professors').doc(user.uid).get();
    if (!doc.exists) return null;
    
    return Professor.fromJson({...doc.data()!, 'id': doc.id});
  }

  // --- Helper: Chunked Batch Writes ---
  
  Future<void> _commitBatch(List<DocumentReference> deletions) async {
    const chunkSize = 500;
    for (var i = 0; i < deletions.length; i += chunkSize) {
      final chunk = deletions.sublist(i, min(i + chunkSize, deletions.length));
      final b = _db.batch();
      for (final ref in chunk) {
        b.delete(ref);
      }
      await b.commit();
    }
  }

  // --- Section 2: CRUD Operations ---

  Future<SchoolClass> addClass(String name, String subject, String colorHex) async {
    final professorId = _auth.currentUser!.uid;
    final docRef = _db.collection('classes').doc();
    
    final schoolClass = SchoolClass(
      id: docRef.id,
      name: name,
      subject: subject,
      professorId: professorId,
      colorHex: colorHex,
    );
    
    await docRef.set(schoolClass.toJson());
    return schoolClass;
  }

  Future<void> updateClass(String classId, String name, String subject, String colorHex) async {
    await _db.collection('classes').doc(classId).update({
      'name': name,
      'subject': subject,
      'colorHex': colorHex,
    });
  }

  Future<void> deleteClass(String classId) async {
    final deletions = <DocumentReference>[];
    
    final sections = await _db.collection('sections').where('classId', isEqualTo: classId).get();
    
    for (final section in sections.docs) {
      final records = await _db.collection('attendance_records').where('sectionId', isEqualTo: section.id).get();
      for (final r in records.docs) {
        deletions.add(r.reference);
      }
      deletions.add(section.reference);
    }
    
    deletions.add(_db.collection('classes').doc(classId));
    
    await _commitBatch(deletions);
  }

  Future<Section> addSection(String name, String classId) async {
    final docRef = _db.collection('sections').doc();
    
    final section = Section(
      id: docRef.id,
      name: name,
      classId: classId,
      studentIds: const [],
    );
    
    await docRef.set(section.toJson());
    return section;
  }

  Future<void> deleteSection(String sectionId) async {
    final deletions = <DocumentReference>[];
    
    final records = await _db.collection('attendance_records').where('sectionId', isEqualTo: sectionId).get();
    for (final r in records.docs) {
      deletions.add(r.reference);
    }
    
    deletions.add(_db.collection('sections').doc(sectionId));
    
    await _commitBatch(deletions);
  }

  Future<Student> createStudent(String firstName, String lastName, String studentNumber, String email) async {
    final professorId = _auth.currentUser!.uid;
    final docRef = _db.collection('students').doc();
    
    final student = Student(
      id: docRef.id,
      firstName: firstName,
      lastName: lastName,
      studentNumber: studentNumber,
      email: email,
      professorId: professorId,
    );
    
    await docRef.set(student.toJson());
    return student;
  }

  Future<void> updateStudent(String studentId, String firstName, String lastName, String studentNumber, String email) async {
    await _db.collection('students').doc(studentId).update({
      'firstName': firstName,
      'lastName': lastName,
      'studentNumber': studentNumber,
      'email': email,
    });
  }

  Future<void> deleteStudent(String studentId) async {
    final deletions = <DocumentReference>[];
    
    // Find all sections this student is in and remove them
    final sections = await _db.collection('sections').where('studentIds', arrayContains: studentId).get();
    for (final section in sections.docs) {
      // We can't batch arrayRemove easily without a transaction or updating each, but we can do a normal update here
      await section.reference.update({
        'studentIds': FieldValue.arrayRemove([studentId]),
      });
    }

    // Delete attendance records for this student
    final records = await _db.collection('attendance_records').where('studentId', isEqualTo: studentId).get();
    for (final r in records.docs) {
      deletions.add(r.reference);
    }
    
    deletions.add(_db.collection('students').doc(studentId));
    await _commitBatch(deletions);
  }

  Future<void> addStudentToSection(String studentId, String sectionId) async {
    await _db.collection('sections').doc(sectionId).update({
      'studentIds': FieldValue.arrayUnion([studentId]),
    });
  }

  Future<void> removeStudentFromSection(String studentId, String sectionId) async {
    await _db.collection('sections').doc(sectionId).update({
      'studentIds': FieldValue.arrayRemove([studentId]),
    });
    
    final deletions = <DocumentReference>[];
    final records = await _db.collection('attendance_records')
      .where('sectionId', isEqualTo: sectionId)
      .where('studentId', isEqualTo: studentId)
      .get();
      
    for (final r in records.docs) {
      deletions.add(r.reference);
    }
    
    await _commitBatch(deletions);
  }

  Future<void> updateRecord(String sectionId, DateTime date, String studentId, AttendanceStatus status) async {
    // Normalize date to midnight
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final dateStr = DateFormat('yyyyMMdd').format(normalizedDate);
    final recordId = '${sectionId}_${studentId}_$dateStr';
    
    final record = AttendanceRecord(
      id: recordId,
      sectionId: sectionId,
      studentId: studentId,
      date: normalizedDate,
      status: status,
    );
    
    await _db.collection('attendance_records').doc(recordId).set(
      record.toJson(),
      SetOptions(merge: true),
    );
  }

  // --- Section 3: Data Import/Export ---

  Future<List<Student>> importStudentsCSV(String csvString) async {
    final professorId = _auth.currentUser!.uid;
    final List<List<dynamic>> rowsAsListOfValues = csv.decode(csvString);
    
    if (rowsAsListOfValues.isEmpty) return [];
    
    // Assume first row is header, skip it
    final dataRows = rowsAsListOfValues.sublist(1);
    
    final students = <Student>[];
    final batch = _db.batch();
    
    for (final row in dataRows) {
      if (row.length < 4) continue;
      
      final docRef = _db.collection('students').doc();
      final student = Student(
        id: docRef.id,
        firstName: row[0].toString(),
        lastName: row[1].toString(),
        studentNumber: row[2].toString(),
        email: row[3].toString(),
        professorId: professorId,
      );
      
      students.add(student);
      batch.set(docRef, student.toJson());
    }
    
    await batch.commit();
    return students;
  }

  Future<void> importExcelData(List<int> bytes) async {
    final professorId = _auth.currentUser!.uid;
    final excel = Excel.decodeBytes(bytes);
    
    // Process Classes
    final classesMap = <String, String>{}; // Name -> ID
    final classSheet = excel.tables['Classes'];
    if (classSheet != null) {
      final batch = _db.batch();
      for (var row in classSheet.rows.skip(1)) {
        if (row.isEmpty || row[0]?.value == null) continue;
        
        final name = row[0]?.value.toString() ?? '';
        final subject = row.length > 1 ? row[1]?.value?.toString() ?? '' : '';
        final colorHex = row.length > 2 ? row[2]?.value?.toString() ?? '#4285F4' : '#4285F4';
        
        final existing = await _db.collection('classes')
            .where('professorId', isEqualTo: professorId)
            .where('name', isEqualTo: name)
            .get();
            
        if (existing.docs.isEmpty) {
          final docRef = _db.collection('classes').doc();
          final schoolClass = SchoolClass(
            id: docRef.id,
            name: name,
            subject: subject,
            professorId: professorId,
            colorHex: colorHex,
          );
          batch.set(docRef, schoolClass.toJson());
          classesMap[name] = docRef.id;
        } else {
          classesMap[name] = existing.docs.first.id;
        }
      }
      await batch.commit();
    }
    
    // Process Sections
    final sectionsMap = <String, String>{}; // Name -> ID
    final sectionSheet = excel.tables['Sections'];
    if (sectionSheet != null) {
      final batch = _db.batch();
      for (var row in sectionSheet.rows.skip(1)) {
        if (row.isEmpty || row[0]?.value == null) continue;
        
        final name = row[0]?.value.toString() ?? '';
        final className = row.length > 1 ? row[1]?.value?.toString() ?? '' : '';
        
        if (className.isNotEmpty) {
          String? classId = classesMap[className];
          
          if (classId == null) {
            final existingClass = await _db.collection('classes')
                .where('professorId', isEqualTo: professorId)
                .where('name', isEqualTo: className)
                .get();
            if (existingClass.docs.isNotEmpty) {
              classId = existingClass.docs.first.id;
              classesMap[className] = classId;
            }
          }
          
          if (classId != null) {
            final existing = await _db.collection('sections')
                .where('classId', isEqualTo: classId)
                .where('name', isEqualTo: name)
                .get();
                
            if (existing.docs.isEmpty) {
              final docRef = _db.collection('sections').doc();
              final section = Section(
                id: docRef.id,
                name: name,
                classId: classId,
                studentIds: const [],
              );
              batch.set(docRef, section.toJson());
              sectionsMap[name] = docRef.id;
            } else {
              sectionsMap[name] = existing.docs.first.id;
            }
          }
        }
      }
      await batch.commit();
    }
    
    // Process Students
    final studentSheet = excel.tables['Students'];
    if (studentSheet != null) {
      final batch = _db.batch();
      final sectionUpdates = <String, List<String>>{}; 
      
      for (var row in studentSheet.rows.skip(1)) {
        if (row.isEmpty || row[0]?.value == null) continue;
        
        final firstName = row[0]?.value.toString() ?? '';
        final lastName = row.length > 1 ? row[1]?.value?.toString() ?? '' : '';
        final studentNumber = row.length > 2 ? row[2]?.value?.toString() ?? '' : '';
        final email = row.length > 3 ? row[3]?.value?.toString() ?? '' : '';
        final sectionName = row.length > 4 ? row[4]?.value?.toString() ?? '' : '';
        
        final existing = await _db.collection('students')
            .where('professorId', isEqualTo: professorId)
            .where('studentNumber', isEqualTo: studentNumber)
            .get();
            
        String studentId;
        if (existing.docs.isEmpty) {
          final docRef = _db.collection('students').doc();
          studentId = docRef.id;
          final student = Student(
            id: studentId,
            firstName: firstName,
            lastName: lastName,
            studentNumber: studentNumber,
            email: email,
            professorId: professorId,
          );
          batch.set(docRef, student.toJson());
        } else {
          studentId = existing.docs.first.id;
        }
        
        if (sectionName.isNotEmpty) {
          String? sectionId = sectionsMap[sectionName];
          
          if (sectionId == null) {
            // Find class by professor to then find section. This is a bit complex. 
            // We can query sections by name directly, assuming section names are unique enough 
            // for the user across their classes.
            final existingSectionQuery = await _db.collection('sections')
                .where('name', isEqualTo: sectionName)
                .get();
                
            // We must ensure the section belongs to a class of this professor
            for (final secDoc in existingSectionQuery.docs) {
               final classDoc = await _db.collection('classes').doc(secDoc.data()['classId']).get();
               if (classDoc.exists && classDoc.data()!['professorId'] == professorId) {
                 sectionId = secDoc.id;
                 sectionsMap[sectionName] = sectionId;
                 break;
               }
            }
          }
          
          if (sectionId != null) {
            sectionUpdates.putIfAbsent(sectionId, () => []).add(studentId);
          }
        }
      }
      await batch.commit();
      
      for (final entry in sectionUpdates.entries) {
        await _db.collection('sections').doc(entry.key).update({
          'studentIds': FieldValue.arrayUnion(entry.value),
        });
      }
    }
  }

  Future<String> exportAttendanceCSV(String sectionId, DateTime date) async {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    
    // Fetch records
    final recordsQuery = await _db.collection('attendance_records')
      .where('sectionId', isEqualTo: sectionId)
      .where('date', isEqualTo: Timestamp.fromDate(normalizedDate))
      .get();
      
    final records = recordsQuery.docs.map((d) => AttendanceRecord.fromJson({...d.data(), 'id': d.id})).toList();
    
    // Build CSV header
    final csvData = <List<String>>[
      ['Student Number', 'First Name', 'Last Name', 'Status'],
    ];
    
    // Fetch students based on record.studentId
    for (final record in records) {
      final studentDoc = await _db.collection('students').doc(record.studentId).get();
      if (studentDoc.exists) {
        final student = Student.fromJson({...studentDoc.data()!, 'id': studentDoc.id});
        csvData.add([
          student.studentNumber,
          student.firstName,
          student.lastName,
          record.status.label,
        ]);
      }
    }
    return csv.encode(csvData);
  }

  // --- Section 4: Real-time Streams ---

  Stream<List<SchoolClass>> classesStream(String professorId) {
    return _db.collection('classes')
      .where('professorId', isEqualTo: professorId)
      .snapshots()
      .map((snap) => snap.docs.map((d) => SchoolClass.fromJson({...d.data(), 'id': d.id})).toList());
  }

  Stream<List<Section>> sectionsStream(String classId) {
    return _db.collection('sections')
      .where('classId', isEqualTo: classId)
      .snapshots()
      .map((snap) => snap.docs.map((d) => Section.fromJson({...d.data(), 'id': d.id})).toList());
  }

  Stream<List<Student>> studentsStream(String professorId) {
    return _db.collection('students')
      .where('professorId', isEqualTo: professorId)
      .snapshots()
      .map((snap) => snap.docs.map((d) => Student.fromJson({...d.data(), 'id': d.id})).toList());
  }

  // Note: Requires Firestore composite index on `attendance_records` (sectionId, date)
  Stream<AttendanceSession> attendanceStream(String sectionId, DateTime date) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final dateStr = DateFormat('yyyyMMdd').format(normalizedDate);
    final sessionId = '${sectionId}_$dateStr';

    return _db.collection('attendance_records')
      .where('sectionId', isEqualTo: sectionId)
      .where('date', isEqualTo: Timestamp.fromDate(normalizedDate))
      .snapshots()
      .map((snap) {
        final records = snap.docs.map((d) => AttendanceRecord.fromJson({...d.data(), 'id': d.id})).toList();
        return AttendanceSession(
          id: sessionId,
          sectionId: sectionId,
          date: normalizedDate,
          records: records,
        );
      });
  }
}
