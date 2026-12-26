import 'dart:math';
import 'dart:ui';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../models/timetable_ocr_models.dart';

class TimetableOcrParser {
  /// Known abbreviation mapping to clean course titles
  static const Map<String, String> abbreviationMap = {
    'DBMS': 'Database Management Systems (DBMS)',
    'DSA': 'Data Structures & Algorithms (DSA)',
    'OS': 'Operating Systems (OS)',
    'CN': 'Computer Networks (CN)',
    'WT': 'Web Technologies (WT)',
    'SE': 'Software Engineering (SE)',
    'AI': 'Artificial Intelligence (AI)',
    'ML': 'Machine Learning (ML)',
    'AIML': 'AI & Machine Learning (AIML)',
    'DAA': 'Design & Analysis of Algorithms (DAA)',
    'COA': 'Computer Organization & Architecture (COA)',
    'TOC': 'Theory of Computation (TOC)',
    'FLAT': 'Formal Languages & Automata Theory (FLAT)',
    'CD': 'Compiler Design (CD)',
    'OOP': 'Object Oriented Programming (OOP)',
    'OOPS': 'Object Oriented Programming (OOPS)',
    'MATH': 'Engineering Mathematics',
    'MATHS': 'Engineering Mathematics',
    'M3': 'Engineering Mathematics III',
    'M4': 'Engineering Mathematics IV',
    'CS': 'Cyber Security (CS)',
    'IOT': 'Internet of Things (IOT)',
    'CC': 'Cloud Computing (CC)',
    'CG': 'Computer Graphics (CG)',
  };

  /// Keywords indicating break/recess/non-class periods to skip
  static const Set<String> breakKeywords = {
    'LUNCH',
    'RECESS',
    'BREAK',
    'TEA',
    'TEA BREAK',
    'INTERVAL',
    'SPORTS',
    'GAMES',
    'FREE',
    'ASSEMBLY',
    'LIBRARY',
    'MENTORING',
    'NSS',
    'COUNSELLING',
    'OFF',
    'NIL',
    'NA',
    '---',
  };

  /// On-device OCR entry point using Google ML Kit.
  static Future<TimetableParseResult> parseImageFile(String imagePath) async {
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final RecognizedText recognized = await textRecognizer.processImage(inputImage);

      final List<OcrLine> ocrLines = [];
      for (final block in recognized.blocks) {
        for (final line in block.lines) {
          final box = line.boundingBox;
          ocrLines.add(OcrLine(
            text: line.text.trim(),
            boundingBox: Rect.fromLTRB(
              box.left.toDouble(),
              box.top.toDouble(),
              box.right.toDouble(),
              box.bottom.toDouble(),
            ),
          ));
        }
      }

      return parseOcrLines(ocrLines);
    } catch (e) {
      return TimetableParseResult(
        parseSuccess: false,
        layoutFormat: TimetableLayoutFormat.unknown,
        parsedClasses: const [],
        rawExtractedLines: const [],
        errorMessage: 'OCR Processing Error: $e',
      );
    } finally {
      await textRecognizer.close();
    }
  }

  /// Pure algorithmic parser for spatial OCR lines. Fully unit-testable.
  static TimetableParseResult parseOcrLines(List<OcrLine> lines) {
    if (lines.isEmpty) {
      return const TimetableParseResult(
        parseSuccess: false,
        layoutFormat: TimetableLayoutFormat.unknown,
        parsedClasses: [],
        rawExtractedLines: [],
        errorMessage: 'No text recognized in screenshot',
      );
    }

    final rawLinesText = lines.map((l) => l.text).where((t) => t.isNotEmpty).toList();

    // 1. Detect Weekdays
    final weekdayMatches = <_WeekdaySlot>[];
    for (final line in lines) {
      final wd = _matchWeekday(line.text);
      if (wd != null) {
        weekdayMatches.add(_WeekdaySlot(weekday: wd, line: line));
      }
    }

    // 2. Detect Time Slots
    final timeMatches = <_TimeSlot>[];
    for (final line in lines) {
      final ts = _parseTimeInterval(line.text);
      if (ts != null) {
        timeMatches.add(_TimeSlot(
          startTime: ts.$1,
          endTime: ts.$2,
          line: line,
        ));
      }
    }

    // If neither weekdays nor time slots are found, fallback
    if (weekdayMatches.length < 2 && timeMatches.length < 2) {
      return TimetableParseResult(
        parseSuccess: false,
        layoutFormat: TimetableLayoutFormat.unknown,
        parsedClasses: const [],
        rawExtractedLines: rawLinesText,
        errorMessage: 'Could not detect timetable weekday headers or time slots',
      );
    }

    // 3. Classify Layout Format
    final layoutFormat = _classifyLayout(weekdayMatches, timeMatches);

    // 4. Extract Classes by Layout Format
    final List<ParsedClassItem> parsedClasses;
    if (layoutFormat == TimetableLayoutFormat.formatAWeekdayRows) {
      parsedClasses = _extractFormatA(lines, weekdayMatches, timeMatches);
    } else if (layoutFormat == TimetableLayoutFormat.formatBWeekdayColumns) {
      parsedClasses = _extractFormatB(lines, weekdayMatches, timeMatches);
    } else {
      // Indeterminate grid: attempt best-effort heuristic extraction
      parsedClasses = _extractHeuristic(lines, weekdayMatches, timeMatches);
    }

    // 5. Post-process: merge adjacent lab slots on same day and filter breaks
    final cleaned = _postProcessClasses(parsedClasses);

    return TimetableParseResult(
      parseSuccess: cleaned.isNotEmpty,
      layoutFormat: layoutFormat,
      parsedClasses: cleaned,
      rawExtractedLines: rawLinesText,
      detectedWeekdays: weekdayMatches.map((w) => w.weekdayName).toSet().toList(),
      detectedTimeSlots: timeMatches.map((t) => '${t.startTime}-${t.endTime}').toSet().toList(),
      errorMessage: cleaned.isEmpty ? 'Recognized text could not be mapped to class schedule' : null,
    );
  }

  // ===========================================================================
  // LAYOUT CLASSIFICATION
  // ===========================================================================

  static TimetableLayoutFormat _classifyLayout(
    List<_WeekdaySlot> weekdays,
    List<_TimeSlot> times,
  ) {
    if (weekdays.length >= 2) {
      final xCoords = weekdays.map((w) => w.line.centerX).toList();
      final yCoords = weekdays.map((w) => w.line.centerY).toList();

      final xSpan = xCoords.reduce(max) - xCoords.reduce(min);
      final ySpan = yCoords.reduce(max) - yCoords.reduce(min);

      // If weekdays are spread vertically much more than horizontally:
      // Mon at top, then Tue, Wed, Thu -> Format A (Weekday Rows)
      if (ySpan > xSpan * 1.3) {
        return TimetableLayoutFormat.formatAWeekdayRows;
      }
      // If weekdays are spread horizontally across columns:
      // Mon, Tue, Wed, Thu horizontally -> Format B (Weekday Columns)
      if (xSpan > ySpan * 1.3) {
        return TimetableLayoutFormat.formatBWeekdayColumns;
      }
    }

    // Secondary check using time slots if weekdays were inconclusive
    if (times.length >= 2) {
      final xCoords = times.map((t) => t.line.centerX).toList();
      final yCoords = times.map((t) => t.line.centerY).toList();
      final xSpan = xCoords.reduce(max) - xCoords.reduce(min);
      final ySpan = yCoords.reduce(max) - yCoords.reduce(min);

      // If time slots are spread horizontally across columns:
      // Slots across columns means Format A (Weekday Rows, Time Columns)
      if (xSpan > ySpan * 1.3) {
        return TimetableLayoutFormat.formatAWeekdayRows;
      }
      // If time slots are spread vertically down rows:
      // Format B (Weekday Columns, Time Rows)
      if (ySpan > xSpan * 1.3) {
        return TimetableLayoutFormat.formatBWeekdayColumns;
      }
    }

    return TimetableLayoutFormat.unknown;
  }

  // ===========================================================================
  // FORMAT A: WEEKDAY ROWS, TIME-SLOT COLUMNS
  // ===========================================================================

  static List<ParsedClassItem> _extractFormatA(
    List<OcrLine> allLines,
    List<_WeekdaySlot> weekdayHeaders,
    List<_TimeSlot> timeHeaders,
  ) {
    final classes = <ParsedClassItem>[];

    // Sort weekdays vertically (top to bottom)
    weekdayHeaders.sort((a, b) => a.line.centerY.compareTo(b.line.centerY));

    // Sort time headers horizontally (left to right)
    timeHeaders.sort((a, b) => a.line.centerX.compareTo(b.line.centerX));

    // Define row bands for each weekday
    final rowBands = <_RowBand>[];
    for (int i = 0; i < weekdayHeaders.length; i++) {
      final current = weekdayHeaders[i];
      final top = i == 0 ? current.line.top - 10 : (current.line.centerY + weekdayHeaders[i - 1].line.centerY) / 2;
      final bottom = i == weekdayHeaders.length - 1
          ? current.line.bottom + (current.line.height * 3)
          : (current.line.centerY + weekdayHeaders[i + 1].line.centerY) / 2;

      rowBands.add(_RowBand(weekday: current.weekday, top: top, bottom: bottom));
    }

    // Define column bands for each time slot
    final colBands = <_ColBand>[];
    for (int i = 0; i < timeHeaders.length; i++) {
      final current = timeHeaders[i];
      final left = i == 0 ? current.line.left - 10 : (current.line.centerX + timeHeaders[i - 1].line.centerX) / 2;
      final right = i == timeHeaders.length - 1
          ? current.line.right + (current.line.width * 0.8)
          : (current.line.centerX + timeHeaders[i + 1].line.centerX) / 2;

      colBands.add(_ColBand(
        startTime: current.startTime,
        endTime: current.endTime,
        left: left,
        right: right,
      ));
    }

    // Header line bounds to exclude
    final headerLines = {...weekdayHeaders.map((w) => w.line), ...timeHeaders.map((t) => t.line)};

    // Content lines
    final contentLines = allLines.where((l) => !headerLines.contains(l)).toList();

    // Map content lines to (Row, Col)
    for (final line in contentLines) {
      final text = line.text.trim();
      if (text.isEmpty || _isBreakText(text)) continue;

      // Find matching row band
      _RowBand? matchedRow;
      for (final rb in rowBands) {
        if (line.centerY >= rb.top && line.centerY <= rb.bottom) {
          matchedRow = rb;
          break;
        }
      }
      if (matchedRow == null) continue;

      // Find matching column band
      _ColBand? matchedCol;
      for (final cb in colBands) {
        if (line.centerX >= cb.left && line.centerX <= cb.right) {
          matchedCol = cb;
          break;
        }
      }

      // If exact column match not found, check span/overlap
      matchedCol ??= colBands.cast<_ColBand?>().firstWhere(
            (cb) => cb != null && line.left < cb.right && line.right > cb.left,
            orElse: () => null,
          );

      if (matchedCol == null) continue;

      final parsed = _buildParsedClass(
        rawText: text,
        weekday: matchedRow.weekday,
        startTime: matchedCol.startTime,
        endTime: matchedCol.endTime,
        spanColumns: _estimateColumnSpan(line, colBands),
      );

      if (parsed != null) {
        classes.add(parsed);
      }
    }

    return classes;
  }

  // ===========================================================================
  // FORMAT B: WEEKDAY COLUMNS, TIME-SLOT ROWS
  // ===========================================================================

  static List<ParsedClassItem> _extractFormatB(
    List<OcrLine> allLines,
    List<_WeekdaySlot> weekdayHeaders,
    List<_TimeSlot> timeHeaders,
  ) {
    final classes = <ParsedClassItem>[];

    // Sort weekdays horizontally (left to right)
    weekdayHeaders.sort((a, b) => a.line.centerX.compareTo(b.line.centerX));

    // Sort time headers vertically (top to bottom)
    timeHeaders.sort((a, b) => a.line.centerY.compareTo(b.line.centerY));

    // Define column bands for each weekday
    final colBands = <_ColWeekdayBand>[];
    for (int i = 0; i < weekdayHeaders.length; i++) {
      final current = weekdayHeaders[i];
      final left = i == 0 ? current.line.left - 10 : (current.line.centerX + weekdayHeaders[i - 1].line.centerX) / 2;
      final right = i == weekdayHeaders.length - 1
          ? current.line.right + (current.line.width * 0.8)
          : (current.line.centerX + weekdayHeaders[i + 1].line.centerX) / 2;

      colBands.add(_ColWeekdayBand(weekday: current.weekday, left: left, right: right));
    }

    // Define row bands for each time slot
    final rowBands = <_RowTimeBand>[];
    for (int i = 0; i < timeHeaders.length; i++) {
      final current = timeHeaders[i];
      final top = i == 0 ? current.line.top - 10 : (current.line.centerY + timeHeaders[i - 1].line.centerY) / 2;
      final bottom = i == timeHeaders.length - 1
          ? current.line.bottom + (current.line.height * 3)
          : (current.line.centerY + timeHeaders[i + 1].line.centerY) / 2;

      rowBands.add(_RowTimeBand(
        startTime: current.startTime,
        endTime: current.endTime,
        top: top,
        bottom: bottom,
      ));
    }

    final headerLines = {...weekdayHeaders.map((w) => w.line), ...timeHeaders.map((t) => t.line)};
    final contentLines = allLines.where((l) => !headerLines.contains(l)).toList();

    for (final line in contentLines) {
      final text = line.text.trim();
      if (text.isEmpty || _isBreakText(text)) continue;

      // Find matching weekday column
      _ColWeekdayBand? matchedCol;
      for (final cb in colBands) {
        if (line.centerX >= cb.left && line.centerX <= cb.right) {
          matchedCol = cb;
          break;
        }
      }
      if (matchedCol == null) continue;

      // Find matching time row
      _RowTimeBand? matchedRow;
      for (final rb in rowBands) {
        if (line.centerY >= rb.top && line.centerY <= rb.bottom) {
          matchedRow = rb;
          break;
        }
      }
      matchedRow ??= rowBands.cast<_RowTimeBand?>().firstWhere(
            (rb) => rb != null && line.top < rb.bottom && line.bottom > rb.top,
            orElse: () => null,
          );

      if (matchedRow == null) continue;

      final parsed = _buildParsedClass(
        rawText: text,
        weekday: matchedCol.weekday,
        startTime: matchedRow.startTime,
        endTime: matchedRow.endTime,
      );

      if (parsed != null) {
        classes.add(parsed);
      }
    }

    return classes;
  }

  // ===========================================================================
  // HEURISTIC EXTRACTION (INDETERMINATE / PARTIAL GRIDS)
  // ===========================================================================

  static List<ParsedClassItem> _extractHeuristic(
    List<OcrLine> allLines,
    List<_WeekdaySlot> weekdayHeaders,
    List<_TimeSlot> timeHeaders,
  ) {
    final classes = <ParsedClassItem>[];

    // Map each content line to closest weekday by spatial proximity
    for (final line in allLines) {
      final text = line.text.trim();
      if (text.isEmpty || _isBreakText(text)) continue;
      if (_matchWeekday(text) != null || _parseTimeInterval(text) != null) continue;

      int matchedWeekday = DateTime.monday;
      if (weekdayHeaders.isNotEmpty) {
        weekdayHeaders.sort((a, b) =>
            _distance(line.centerX, line.centerY, a.line.centerX, a.line.centerY)
                .compareTo(_distance(line.centerX, line.centerY, b.line.centerX, b.line.centerY)));
        matchedWeekday = weekdayHeaders.first.weekday;
      }

      String startTime = '09:00';
      String endTime = '10:00';
      if (timeHeaders.isNotEmpty) {
        timeHeaders.sort((a, b) =>
            _distance(line.centerX, line.centerY, a.line.centerX, a.line.centerY)
                .compareTo(_distance(line.centerX, line.centerY, b.line.centerX, b.line.centerY)));
        startTime = timeHeaders.first.startTime;
        endTime = timeHeaders.first.endTime;
      }

      final parsed = _buildParsedClass(
        rawText: text,
        weekday: matchedWeekday,
        startTime: startTime,
        endTime: endTime,
        isAmbiguousTime: timeHeaders.isEmpty,
      );

      if (parsed != null) {
        classes.add(parsed);
      }
    }

    return classes;
  }

  // ===========================================================================
  // CONTENT PARSING & CLEANING HELPERS
  // ===========================================================================

  static ParsedClassItem? _buildParsedClass({
    required String rawText,
    required int weekday,
    required String startTime,
    required String endTime,
    int spanColumns = 1,
    bool isAmbiguousTime = false,
  }) {
    if (_isBreakText(rawText)) return null;

    // Extract room number if embedded
    final roomMatch = _extractRoom(rawText);
    String cleanText = rawText;
    String? room = roomMatch?.$1;

    if (roomMatch != null) {
      cleanText = cleanText.replaceAll(roomMatch.$2, ' ').trim();
    }

    // Detect lab
    final isLab = cleanText.toUpperCase().contains('LAB') ||
        cleanText.toUpperCase().contains('PRACTICAL') ||
        spanColumns > 1;

    // Check abbreviation expansion
    final upper = cleanText.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    String subjectName = cleanText;

    if (abbreviationMap.containsKey(upper)) {
      subjectName = abbreviationMap[upper]!;
    } else {
      // Check if abbreviation is a word token inside (e.g. "DBMS LH-301")
      for (final entry in abbreviationMap.entries) {
        final regex = RegExp(r'\b' + entry.key + r'\b', caseSensitive: false);
        if (regex.hasMatch(cleanText)) {
          // If the cleanText is just the abbreviation plus optional noise, replace
          if (cleanText.length <= entry.key.length + 6) {
            subjectName = entry.value;
            break;
          }
        }
      }
    }

    // Clean extra punctuation and double spaces
    subjectName = subjectName.replaceAll(RegExp(r'\s+'), ' ').trim();

    // Check unrecognized or ambiguous
    final isUnrecognized = subjectName.length < 2 || RegExp(r'^[_\W]+$').hasMatch(subjectName);

    return ParsedClassItem(
      id: 'ocr_${weekday}_${startTime.replaceAll(':', '')}_${DateTime.now().microsecondsSinceEpoch % 10000}',
      subjectName: subjectName.isEmpty ? 'Class' : subjectName,
      weekday: weekday,
      startTime: startTime,
      endTime: endTime,
      room: room,
      isLab: isLab,
      isAmbiguousTime: isAmbiguousTime || startTime == endTime,
      isUnrecognized: isUnrecognized,
      originalOcrText: rawText,
    );
  }

  static bool _isBreakText(String text) {
    final upper = text.toUpperCase().trim();
    for (final kw in breakKeywords) {
      if (upper == kw || upper.startsWith('$kw ') || upper.endsWith(' $kw')) {
        return true;
      }
    }
    return false;
  }

  static (String, String)? _extractRoom(String text) {
    // Matches "LH-301", "CR-102", "Lab 2", "Room 405", "LH 3", "LT-1"
    final regex = RegExp(r'\b((?:LH|CR|ROOM|LAB|HALL|BLOCK|LT)[\s-]*\d+[A-Z]?)\b', caseSensitive: false);
    final match = regex.firstMatch(text);
    if (match != null) {
      final fullMatch = match.group(0)!;
      final roomNorm = fullMatch.toUpperCase().replaceAll(RegExp(r'\s+'), '-');
      return (roomNorm, fullMatch);
    }

    // Generic pattern e.g. "B-204"
    final genericRegex = RegExp(r'\b([A-Z]-\d{2,3})\b', caseSensitive: false);
    final genMatch = genericRegex.firstMatch(text);
    if (genMatch != null) {
      return (genMatch.group(1)!.toUpperCase(), genMatch.group(1)!);
    }

    return null;
  }

  static int? _matchWeekday(String text) {
    final norm = text.toUpperCase().replaceAll(RegExp(r'[^A-Z]'), '');
    if (norm == 'MON' || norm == 'MONDAY') return DateTime.monday;
    if (norm == 'TUE' || norm == 'TUES' || norm == 'TUESDAY') return DateTime.tuesday;
    if (norm == 'WED' || norm == 'WEDNESDAY') return DateTime.wednesday;
    if (norm == 'THU' || norm == 'THUR' || norm == 'THURS' || norm == 'THURSDAY') return DateTime.thursday;
    if (norm == 'FRI' || norm == 'FRIDAY') return DateTime.friday;
    if (norm == 'SAT' || norm == 'SATURDAY') return DateTime.saturday;
    if (norm == 'SUN' || norm == 'SUNDAY') return DateTime.sunday;
    return null;
  }

  static (String, String)? _parseTimeInterval(String text) {
    // Pattern 1: HH:mm - HH:mm
    final regCol = RegExp(r'(\d{1,2})[:.](\d{2})\s*(?:-|to|–)\s*(\d{1,2})[:.](\d{2})', caseSensitive: false);
    final m1 = regCol.firstMatch(text);
    if (m1 != null) {
      int h1 = int.parse(m1.group(1)!);
      final min1 = m1.group(2)!;
      int h2 = int.parse(m1.group(3)!);
      final min2 = m1.group(4)!;

      // Adjust afternoon PM hours (e.g. 1 to 5 after morning slots)
      if (h1 >= 1 && h1 <= 6) h1 += 12;
      if (h2 >= 1 && h2 <= 6) h2 += 12;
      if (h2 < h1 && h2 <= 12) h2 += 12;

      final s1 = '${h1.toString().padLeft(2, '0')}:$min1';
      final s2 = '${h2.toString().padLeft(2, '0')}:$min2';
      return (s1, s2);
    }

    // Pattern 2: Single hour range e.g. 9 - 10, 10 - 11, 2 - 4
    final regHour = RegExp(r'\b(\d{1,2})\s*(?:-|to|–)\s*(\d{1,2})\b', caseSensitive: false);
    final m2 = regHour.firstMatch(text);
    if (m2 != null) {
      int h1 = int.parse(m2.group(1)!);
      int h2 = int.parse(m2.group(2)!);
      if (h1 >= 7 && h1 <= 12 && h2 >= 1 && h2 <= 6) h2 += 12;
      if (h1 >= 1 && h1 <= 6) h1 += 12;
      if (h2 >= 1 && h2 <= 6) h2 += 12;

      final s1 = '${h1.toString().padLeft(2, '0')}:00';
      final s2 = '${h2.toString().padLeft(2, '0')}:00';
      return (s1, s2);
    }

    return null;
  }

  static int _estimateColumnSpan(OcrLine line, List<_ColBand> colBands) {
    if (colBands.length <= 1) return 1;
    final avgWidth = colBands.map((c) => c.right - c.left).reduce((a, b) => a + b) / colBands.length;
    if (line.width > avgWidth * 1.6) {
      return (line.width / avgWidth).round().clamp(1, 4);
    }
    return 1;
  }

  static List<ParsedClassItem> _postProcessClasses(List<ParsedClassItem> items) {
    if (items.isEmpty) return items;

    final result = <ParsedClassItem>[];

    // Group by weekday
    final byWeekday = <int, List<ParsedClassItem>>{};
    for (final it in items) {
      byWeekday.putIfAbsent(it.weekday, () => []).add(it);
    }

    for (final entry in byWeekday.entries) {
      final list = entry.value;
      list.sort((a, b) => a.startMinutes.compareTo(b.startMinutes));

      int i = 0;
      while (i < list.length) {
        final current = list[i];

        // Check if next class on same day has same subject and is contiguous (merge lab blocks!)
        if (i + 1 < list.length) {
          final next = list[i + 1];
          final sameSubject = current.subjectName.toLowerCase() == next.subjectName.toLowerCase();
          final isContiguous = current.endTime == next.startTime;
          final isLabBlock = current.isLab || next.isLab;

          if (sameSubject && isContiguous && isLabBlock) {
            result.add(current.copyWith(
              endTime: next.endTime,
              isLab: true,
            ));
            i += 2;
            continue;
          }
        }

        result.add(current);
        i++;
      }
    }

    // Sort final list by weekday and start time
    result.sort((a, b) {
      if (a.weekday != b.weekday) return a.weekday.compareTo(b.weekday);
      return a.startMinutes.compareTo(b.startMinutes);
    });

    return result;
  }

  static double _distance(double x1, double y1, double x2, double y2) {
    final dx = x1 - x2;
    final dy = y1 - y2;
    return sqrt(dx * dx + dy * dy);
  }
}

// Internal spatial helper models
class _WeekdaySlot {
  final int weekday;
  final OcrLine line;
  _WeekdaySlot({required this.weekday, required this.line});

  String get weekdayName {
    switch (weekday) {
      case DateTime.monday:
        return 'Monday';
      case DateTime.tuesday:
        return 'Tuesday';
      case DateTime.wednesday:
        return 'Wednesday';
      case DateTime.thursday:
        return 'Thursday';
      case DateTime.friday:
        return 'Friday';
      case DateTime.saturday:
        return 'Saturday';
      case DateTime.sunday:
        return 'Sunday';
      default:
        return 'Day $weekday';
    }
  }
}

class _TimeSlot {
  final String startTime;
  final String endTime;
  final OcrLine line;
  _TimeSlot({required this.startTime, required this.endTime, required this.line});
}

class _RowBand {
  final int weekday;
  final double top;
  final double bottom;
  _RowBand({required this.weekday, required this.top, required this.bottom});
}

class _ColBand {
  final String startTime;
  final String endTime;
  final double left;
  final double right;
  _ColBand({required this.startTime, required this.endTime, required this.left, required this.right});
}

class _ColWeekdayBand {
  final int weekday;
  final double left;
  final double right;
  _ColWeekdayBand({required this.weekday, required this.left, required this.right});
}

class _RowTimeBand {
  final String startTime;
  final String endTime;
  final double top;
  final double bottom;
  _RowTimeBand({required this.startTime, required this.endTime, required this.top, required this.bottom});
}
