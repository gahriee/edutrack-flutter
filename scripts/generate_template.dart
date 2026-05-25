import 'dart:io';
import 'package:excel/excel.dart';

void main() {
  var excel = Excel.createExcel();
  
  // Create Classes sheet
  Sheet classesSheet = excel['Classes'];
  classesSheet.appendRow([TextCellValue('Name'), TextCellValue('Subject'), TextCellValue('Color (Hex)')]);
  classesSheet.appendRow([TextCellValue('CS101'), TextCellValue('Computer Science'), TextCellValue('#FF0000')]);
  classesSheet.appendRow([TextCellValue('MATH101'), TextCellValue('Mathematics'), TextCellValue('#00FF00')]);
  
  // Create Sections sheet
  Sheet sectionsSheet = excel['Sections'];
  sectionsSheet.appendRow([TextCellValue('Name'), TextCellValue('Class Name')]);
  sectionsSheet.appendRow([TextCellValue('Section A'), TextCellValue('CS101')]);
  sectionsSheet.appendRow([TextCellValue('Section B'), TextCellValue('CS101')]);
  
  // Create Students sheet
  Sheet studentsSheet = excel['Students'];
  studentsSheet.appendRow([TextCellValue('First Name'), TextCellValue('Last Name'), TextCellValue('Student ID'), TextCellValue('Email'), TextCellValue('Section Name')]);
  studentsSheet.appendRow([TextCellValue('John'), TextCellValue('Doe'), TextCellValue('S001'), TextCellValue('john@example.com'), TextCellValue('Section A')]);
  studentsSheet.appendRow([TextCellValue('Jane'), TextCellValue('Smith'), TextCellValue('S002'), TextCellValue('jane@example.com'), TextCellValue('Section A')]);
  
  // Remove default sheet
  if (excel.tables.containsKey('Sheet1')) {
    excel.delete('Sheet1');
  }

  // Save the file
  var fileBytes = excel.save();
  if (fileBytes != null) {
    File('assets/template.xlsx')
      ..createSync(recursive: true)
      ..writeAsBytesSync(fileBytes);
    print('Template saved to assets/template.xlsx');
  }
}
