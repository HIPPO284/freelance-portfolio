package com.teaching.web;

import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import org.springframework.dao.DataAccessException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

@RestController
public class TeachingController {
    private final NamedParameterJdbcTemplate jdbc;

    public TeachingController(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    // value 是接口使用的名称，label 是下拉框显示的中文。
    private static final List<Map<String, String>> TABLES = List.of(
        Map.of("value", "students", "label", "学生"),
        Map.of("value", "teachers", "label", "教师"),
        Map.of("value", "courses", "label", "课程"),
        Map.of("value", "course_responsibilities", "label", "课程负责人"),
        Map.of("value", "offerings", "label", "教学班"),
        Map.of("value", "offering_teachers", "label", "授课安排"),
        Map.of("value", "enrollments", "label", "选课与成绩"),
        Map.of("value", "vw_student_transcript", "label", "学生成绩单"),
        Map.of("value", "vw_teacher_courses", "label", "教师授课清单"),
        Map.of("value", "vw_course_statistics", "label", "课程成绩统计")
    );


    // 两张关联表使用联合主键；自增 ID 不允许手动修改。
    private static final Map<String, List<String>> KEYS = Map.of(
        "students", List.of("student_id"),
        "teachers", List.of("teacher_id"),
        "courses", List.of("course_id"),
        "course_responsibilities", List.of("course_id", "teacher_id"),
        "offerings", List.of("offering_id"),
        "offering_teachers", List.of("offering_id", "teacher_id"),
        "enrollments", List.of("enrollment_id")
    );

    public record Column(String name, String type, boolean nullable,
                         boolean identity, int length, int scale) {}
    public record TableInfo(List<Column> columns, List<String> keys, boolean writable) {}
    public record Change(Map<String, Object> keys, Map<String, Object> values) {}

    private void checkTable(String table, boolean write) {
        boolean allowed = TABLES.stream().anyMatch(t -> t.get("value").equals(table));
        if (!allowed) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "不支持的表名。");
        if (write && !KEYS.containsKey(table))
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "统计视图只允许查询。");
    }

    @GetMapping("/api/tables")
    public List<Map<String, String>> tables() { return TABLES; }

    @GetMapping("/api/columns")
    public TableInfo columns(@RequestParam("table") String table) {
        checkTable(table, false);
        // 参数绑定的是 OBJECT_ID 的字符串值，不是把表名当作 SQL 参数。
        String sql = """
            SELECT c.name,t.name AS type_name,c.is_nullable,c.is_identity,
                   c.max_length,c.scale
            FROM sys.columns c JOIN sys.types t ON c.user_type_id=t.user_type_id
            WHERE c.object_id=OBJECT_ID(:objectName) ORDER BY c.column_id
            """;
        List<Column> fields = jdbc.query(sql, Map.of("objectName", "dbo." + table),
            (rs, row) -> new Column(rs.getString("name"), rs.getString("type_name"),
                rs.getBoolean("is_nullable"), rs.getBoolean("is_identity"),
                rs.getInt("max_length") / 2, rs.getInt("scale")));
        return new TableInfo(fields, KEYS.getOrDefault(table, List.of()), KEYS.containsKey(table));
    }

    @GetMapping("/api/records")
    public List<Map<String, Object>> records(@RequestParam("table") String table) {
        checkTable(table, false);
        return jdbc.queryForList("SELECT * FROM dbo.[" + table + "]", Map.of());
    }

    // 根据数据库字段类型检查输入，再交给命名参数模板执行。
    private Object convert(Column column, Object value) {
        String text = value == null ? "" : value.toString().trim();
        if (text.isEmpty()) {
            if (column.nullable()) return null;
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, column.name() + " 不能为空。");
        }
        try {
            if (column.type().equals("bigint")) return new BigDecimal(text).longValueExact();
            if (column.type().equals("int")) return new BigDecimal(text).intValueExact();
            if (column.type().equals("decimal")) {
                BigDecimal number = new BigDecimal(text);
                if (number.stripTrailingZeros().scale() > column.scale())
                    throw new ArithmeticException();
                if (column.name().equals("score") &&
                    (number.signum() < 0 || number.compareTo(new BigDecimal("100")) > 0))
                    throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "成绩须在 0～100 之间。");
                return number;
            }
        } catch (NumberFormatException | ArithmeticException ex) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                column.name() + " 的数字格式、范围或小数位数不正确。");
        }
        if (column.length() > 0 && text.length() > column.length())
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, column.name() + " 内容过长。");
        return text;
    }

    private Map<String, Object> values(TableInfo info, Map<String, Object> input) {
        if (input == null) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "缺少表单内容。");
        List<String> names = info.columns().stream().filter(c -> !c.identity()).map(Column::name).toList();
        if (!names.containsAll(input.keySet()))
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "表单含未知字段或自增ID。");
        Map<String, Object> result = new LinkedHashMap<>();
        for (Column column : info.columns()) {
            if (!column.identity()) result.put(column.name(), convert(column, input.get(column.name())));
        }
        return result;
    }

    private String where(TableInfo info, Map<String, Object> keys, Map<String, Object> params) {
        if (keys == null || !keys.keySet().equals(new java.util.HashSet<>(info.keys())))
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "必须提供完整的原记录主键。");
        List<String> conditions = new ArrayList<>();
        for (String name : info.keys()) {
            Column column = info.columns().stream().filter(c -> c.name().equals(name)).findFirst().orElseThrow();
            params.put("key_" + name, convert(column, keys.get(name)));
            conditions.add("[" + name + "]=:key_" + name);
        }
        return String.join(" AND ", conditions);
    }

    private Map<String, String> changed(int count, String message) {
        if (count == 0) throw new ResponseStatusException(HttpStatus.NOT_FOUND, "记录已不存在，请刷新。");
        if (count != 1) throw new ResponseStatusException(HttpStatus.CONFLICT, "影响记录数量异常，已回滚。");
        return Map.of("message", message);
    }

    @PostMapping("/api/records")
    @Transactional
    public ResponseEntity<Map<String, String>> insert(@RequestParam("table") String table,
                                                      @RequestBody Map<String, Object> input) {
        checkTable(table, true);
        Map<String, Object> params = values(columns(table), input);
        List<String> names = new ArrayList<>();
        List<String> placeholders = new ArrayList<>();
        for (String name : params.keySet()) {
            names.add("[" + name + "]");
            placeholders.add(":" + name);
        }
        String sql = "INSERT INTO dbo.[" + table + "] (" + String.join(",", names)
            + ") VALUES (" + String.join(",", placeholders) + ")";
        return ResponseEntity.status(HttpStatus.CREATED).body(changed(jdbc.update(sql, params), "新增成功。"));
    }

    @PutMapping("/api/records")
    @Transactional
    public Map<String, String> update(@RequestParam("table") String table, @RequestBody Change change) {
        checkTable(table, true);
        TableInfo info = columns(table);
        Map<String, Object> params = values(info, change.values());
        List<String> assignments = new ArrayList<>();
        for (String name : params.keySet()) assignments.add("[" + name + "]= :" + name);
        String condition = where(info, change.keys(), params);
        String sql = "UPDATE dbo.[" + table + "] SET " + String.join(",", assignments) + " WHERE " + condition;
        return changed(jdbc.update(sql, params), "修改成功。");
    }

    @DeleteMapping("/api/records")
    @Transactional
    public Map<String, String> delete(@RequestParam("table") String table,
                                      @RequestBody Map<String, Object> keys) {
        checkTable(table, true);
        Map<String, Object> params = new LinkedHashMap<>();
        String condition = where(columns(table), keys, params);
        return changed(jdbc.update("DELETE FROM dbo.[" + table + "] WHERE " + condition, params), "删除成功。");
    }

    @ExceptionHandler(ResponseStatusException.class)
    public ResponseEntity<Map<String, String>> requestError(ResponseStatusException ex) {
        return ResponseEntity.status(ex.getStatusCode()).body(Map.of("message", ex.getReason()));
    }

    @ExceptionHandler(DataAccessException.class)
    public ResponseEntity<Map<String, String>> databaseError(DataAccessException ex) {
        int code = ex.getRootCause() instanceof SQLException sql ? sql.getErrorCode() : 0;
        String message = switch (code) {
            case 2601, 2627 -> "编号或关联组合已存在，操作未保存。";
            case 547 -> "关联记录不存在、仍被引用，或字段值不符合约束。";
            case 51001 -> "同一学生不能重复选修同一课程。";
            case 51002 -> "教学班尚未安排授课教师，不能选课。";
            case 51003 -> "已有选课的教学班不能变更课程。";
            case 51004 -> "已有选课的教学班必须保留至少一名教师。";
            default -> "数据库操作失败，请检查连接或数据内容。";
        };
        boolean conflict = code == 2601 || code == 2627 || code == 547 || (code >= 51001 && code <= 51004);
        return ResponseEntity.status(conflict ? 409 : 503).body(Map.of("message", message));
    }
}
