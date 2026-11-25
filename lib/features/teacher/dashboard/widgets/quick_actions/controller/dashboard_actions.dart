

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../examination/domain/models/examination_model.dart';
import '../../../../../mark_entry/presentation/screens/mark_entry_screen.dart';
import '../../../../../result_view/presentation/providers/selected_class_subject_provider.dart';
import '../../../../../result_view/presentation/screens/teacher_result_screen.dart';
import '../../../provider/teacher_class_provider.dart';
import '../dialogs/add_class_dialog.dart';



///////////////////////

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../dialogs/confirm_delete_dialog.dart';
import '../utils/app_snackbar.dart';


/// Dashboard-এর সব action logic (ক্লাস/বিষয় যোগ-মোছা, নির্বাচন, navigation)।
///
/// UI থেকে আলাদা রাখা হয়েছে যাতে [DashboardQuickActions] শুধু লেআউট সামলায়।
/// এটি কোনো state ধরে না, শুধু [context] ও [ref] ব্যবহার করে কাজ করে।
class DashboardActions {
  final BuildContext context;
  final WidgetRef ref;

  DashboardActions(this.context, this.ref);

  // ─────────────────────────── Helpers ───────────────────────────

  /// Exception-কে ব্যবহারকারীর জন্য পাঠযোগ্য বার্তায় রূপান্তর করে।
  /// `23505` হলো PostgreSQL-এর unique violation কোড (ডুপ্লিকেট এন্ট্রি)।
  String _errorText(Object? error) {
    final text = error.toString().replaceFirst('Exception: ', '');
    if (text.contains('23505')) return 'এটি আগেই যোগ করা হয়েছে';
    return 'সমস্যা হয়েছে!\n$text';
  }

  /// অপারেশনের ফলাফল অনুযায়ী সফলতা বা ত্রুটির বার্তা দেখায়।
  void _report(bool success, String successMessage) {
    if (!context.mounted) return;

    if (success) {
      AppSnackbar.show(context, successMessage);
    } else {
      AppSnackbar.show(
        context,
        _errorText(ref.read(teacherClassControllerProvider).error),
        isError: true,
      );
    }
  }

  // ─────────────────────────── Selection ───────────────────────────

  /// ক্লাস নির্বাচন। ক্লাস বদলালে আগের বিষয়ের নির্বাচন মুছে দেওয়া হয়।
  void selectClass(TeacherClass teacherClass) {
    final currentId = ref.read(selectedClassIdProvider);
    if (currentId != teacherClass.id) {
      ref.read(selectedClassIdProvider.notifier).state = teacherClass.id;
      ref.read(selectedClassNameProvider.notifier).state =
          teacherClass.className;

      ref.read(selectedSubjectIdProvider.notifier).state = null;
      ref.read(selectedSubjectNameProvider.notifier).state = null;
      ref.read(selectedClassSubjectIdProvider.notifier).state = null;
    }
  }

  /// বিষয় নির্বাচন। ক্লাস ও বিষয়ের নাম ও classSubjectId সংরক্ষণ করে,
  /// যা রেজাল্ট স্ক্রিনে ব্যবহৃত হয়।
  void selectSubject(TeacherClass teacherClass, TeacherSubject subject) {
    ref.read(selectedClassIdProvider.notifier).state = teacherClass.id;
    ref.read(selectedClassNameProvider.notifier).state = teacherClass.className;

    ref.read(selectedSubjectIdProvider.notifier).state = subject.id;
    ref.read(selectedSubjectNameProvider.notifier).state = subject.name;
    ref.read(selectedClassSubjectIdProvider.notifier).state =
        subject.classSubjectId;
  }

  // ─────────────────────────── Class actions ───────────────────────────

  /// ক্লাস যোগ করার dialog দেখায় এবং নির্বাচিত ক্লাস যোগ করে।
  Future<void> addClass(List<ClassOption> available) async {
    if (available.isEmpty) {
      AppSnackbar.show(context, 'সব ক্লাস আগেই যোগ করা হয়েছে');
      return;
    }

    final id = await showAddClassDialog(context, available);
    if (id == null) return;

    final ok =
    await ref.read(teacherClassControllerProvider.notifier).addClass(id);
    _report(ok, 'ক্লাস যোগ হয়েছে');
  }

  /// নিশ্চিতকরণের পর ক্লাস মুছে ফেলে।
  /// মোছা ক্লাসটি নির্বাচিত থাকলে নির্বাচন রিসেট করে।
  Future<void> deleteClass(TeacherClass teacherClass) async {
    final confirmed = await showConfirmDeleteDialog(
      context,
      title: 'ক্লাস মুছবেন?',
      message: '${teacherClass.className} ও এর সব বিষয় তালিকা থেকে মুছে যাবে।',
    );
    if (confirmed != true) return;

    final ok = await ref
        .read(teacherClassControllerProvider.notifier)
        .removeClass(teacherClass.id);

    if (ok && ref.read(selectedClassIdProvider) == teacherClass.id) {
      ref.read(selectedClassIdProvider.notifier).state = null;
      ref.read(selectedSubjectIdProvider.notifier).state = null;
    }
    _report(ok, 'ক্লাস মুছে ফেলা হয়েছে');
  }

  // ─────────────────────────── Subject actions ───────────────────────────

  /// নির্দিষ্ট ক্লাসে নতুন বিষয় যোগ করে।
  Future<void> addSubject(TeacherClass teacherClass, int classSubjectId) async {
    final ok = await ref
        .read(teacherClassControllerProvider.notifier)
        .addSubject(
      teacherClassId: teacherClass.id,
      classSubjectId: classSubjectId,
    );
    _report(ok, 'বিষয় যোগ হয়েছে');
  }

  /// বিষয় মুছে ফেলে। মোছা বিষয়টি নির্বাচিত থাকলে নির্বাচন রিসেট করে।
  Future<void> removeSubject(TeacherSubject subject) async {
    final ok = await ref
        .read(teacherClassControllerProvider.notifier)
        .removeSubject(subject.id);

    if (ok && ref.read(selectedSubjectIdProvider) == subject.id) {
      ref.read(selectedSubjectIdProvider.notifier).state = null;
    }
    _report(ok, 'বিষয় মুছে ফেলা হয়েছে');
  }

  // ─────────────────────────── Navigation ───────────────────────────

  /// মার্কস এন্ট্রি স্ক্রিনে যায়। পরীক্ষা, ক্লাস ও বিষয় তিনটিই বাছা থাকতে হবে।
  void openMarkEntry(
      ExaminationModel? exam,
      TeacherClass? selectedClass,
      TeacherSubject? selectedSubject,
      ) {
    if (selectedClass == null || selectedSubject == null) {
      AppSnackbar.show(context, 'আগে ক্লাস ও বিষয় বাছুন', isError: true);
      return;
    }

    if (exam == null) {
      AppSnackbar.show(context, 'আগে পরীক্ষা বাছুন', isError: true);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MarkEntryScreen(
          examinationId: exam.id,
          examinationName: exam.name,
          academicYear: exam.academicYear,
          className: selectedClass.className,
          subjectName: selectedSubject.name,
          classSubjectId: selectedSubject.classSubjectId,
        ),
      ),
    );
  }

  /// রেজাল্ট স্ক্রিনে যায়। পরীক্ষা, ক্লাস ও বিষয় তিনটিই বাছা থাকতে হবে।
  void openResults(
      ExaminationModel? exam,
      TeacherClass? selectedClass,
      TeacherSubject? selectedSubject,
      ) {
    if (exam == null || selectedClass == null || selectedSubject == null) {
      AppSnackbar.show(
        context,
        'আগে পরীক্ষা, ক্লাস ও বিষয় বাছুন',
        isError: true,
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TeacherResultScreen(
          examName: exam.name,
          academicYear: exam.academicYear.toString(),
          className: selectedClass.className,
          subjectName: selectedSubject.name,
        ),
      ),
    );
  }
}