// 界面中各模块对应的数据库表、字段及中文表头。
public final class TableConfig {
    static final String[] TABLES = {"students", "teachers", "courses", "course_responsibilities",
        "offerings", "offering_teachers", "enrollments", "vw_student_transcript",
        "vw_teacher_courses", "vw_course_statistics"};
    static final String[] TITLES = {"学生", "教师", "课程", "课程负责人", "教学班", "授课安排",
        "选课与成绩", "学生成绩单", "教师授课清单", "课程成绩统计"};
    static final String[][] FIELDS = {
        {"student_id", "student_no", "student_name", "major", "class_name"},
        {"teacher_id", "teacher_no", "teacher_name", "department", "title"},
        {"course_id", "course_code", "course_name", "credits", "class_hours"},
        {"course_id", "teacher_id"}, {"offering_id", "course_id", "term", "section_no"},
        {"offering_id", "teacher_id"}, {"enrollment_id", "student_id", "offering_id", "grade"}
    };
    static final String[][] LABELS = {
        {"学生ID", "学号", "姓名", "专业", "行政班"},
        {"教师ID", "工号", "姓名", "院系", "职称"},
        {"课程ID", "课程编号", "课程名称", "学分", "学时"},
        {"课程ID", "负责教师ID"}, {"教学班ID", "课程ID", "学期", "班号"},
        {"教学班ID", "授课教师ID"}, {"选课ID", "学生ID", "教学班ID", "成绩"},
        {"学号", "姓名", "课程编号", "课程名称", "学期", "班号", "学分", "成绩"},
        {"工号", "教师", "课程编号", "课程名称", "学期", "班号"},
        {"课程编号", "课程名称", "选课人数", "已录成绩人数", "平均分", "及格人数"}
    };

    private TableConfig() {} 
}
