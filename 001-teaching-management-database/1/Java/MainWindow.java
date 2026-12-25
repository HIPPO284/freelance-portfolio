import java.awt.BorderLayout;
import java.awt.GridLayout;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.Callable;
import javax.swing.JButton;
import javax.swing.JComboBox;
import javax.swing.JFrame;
import javax.swing.JLabel;
import javax.swing.JOptionPane;
import javax.swing.JPanel;
import javax.swing.JScrollPane;
import javax.swing.JTable;
import javax.swing.JTextField;
import javax.swing.SwingWorker;
import javax.swing.table.DefaultTableModel;

public class MainWindow extends JFrame {
    private final JComboBox<String> select = new JComboBox<>(TableConfig.TITLES);
    private final JTable table = new JTable();
    private final JLabel status = new JLabel("连接本机 SQL Server…");
    private final JButton add = new JButton("新增");
    private final JButton edit = new JButton("修改");
    private final JButton delete = new JButton("删除");
    private final JButton refresh = new JButton("刷新");

    public MainWindow() {
        super("教学管理数据库");
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setSize(1050, 620);
        setLocationRelativeTo(null);
        JPanel tools = new JPanel();
        tools.add(new JLabel("查看：")); tools.add(select);
        tools.add(add); tools.add(edit); tools.add(delete); tools.add(refresh);
        add(tools, BorderLayout.NORTH);
        table.setRowHeight(30);
        table.setSelectionMode(javax.swing.ListSelectionModel.SINGLE_SELECTION); // 一次直选一行
        table.getTableHeader().setReorderingAllowed(false); // 禁止表头交换1
        add(new JScrollPane(table), BorderLayout.CENTER);
        JPanel bottom = new JPanel(new GridLayout(2, 1));
        bottom.add(new JLabel("数据库设计与实现"));
        bottom.add(status); add(bottom, BorderLayout.SOUTH);
        select.addActionListener(event -> reload());
        refresh.addActionListener(event -> reload());
        add.addActionListener(event -> form(false));
        edit.addActionListener(event -> form(true));
        delete.addActionListener(event -> remove());
        reload(); // 首次render
    }

    private void reload() {
        int index = select.getSelectedIndex();
        work(() -> Database.readTable(index));
    }

    // 这两个模块的记录，需要用两列一起定位。
    private static boolean compositeKey(int index) {
        if (index == 3 || index == 5) {
            return true;
        }
        return false;
    }

    // 准备 WHERE 后面的条件；这里不执行 SQL。
    private static String where(int index) {
        String[] fields = TableConfig.FIELDS[index];
        String firstField = fields[0];
        String condition = "[" + firstField + "]=?";

        if (compositeKey(index)) {
            String secondField = fields[1];
            condition = condition + " AND [" + secondField + "]=?";
        }

        return condition;
    }

    // 从选中行取出 ID，按占位符的顺序放进参数列表。
    private void keys(int index, int row, List<Object> values) {
        Object firstId = table.getValueAt(row, 0);
        values.add(firstId);

        if (compositeKey(index)) {
            Object secondId = table.getValueAt(row, 1);
            values.add(secondId);
        }
    }

    private void form(boolean editing) {
        int index = select.getSelectedIndex(), row = table.getSelectedRow();
        if (editing && row < 0) { JOptionPane.showMessageDialog(this, "请先选择一条记录。"); return; }
        // 自增主键由 SQL Server 生成；两张关联表使用联合主键，需要填写两列。
        int start = compositeKey(index) ? 0 : 1;
        JPanel panel = new JPanel(new GridLayout(0, 2, 10, 10));
        List<JTextField> inputs = new ArrayList<>();
        for (int i = start; i < TableConfig.FIELDS[index].length; i++) {
            Object value = editing ? table.getValueAt(row, i) : null;
            JTextField input = new JTextField(value == null ? "" : value.toString(), 22);
            inputs.add(input); panel.add(new JLabel(TableConfig.LABELS[index][i])); panel.add(input);
        }
        if (JOptionPane.showConfirmDialog(this, panel, (editing ? "修改" : "新增") + TableConfig.TITLES[index],
                JOptionPane.OK_CANCEL_OPTION, JOptionPane.PLAIN_MESSAGE) != JOptionPane.OK_OPTION) return;
        try {
            List<String> columns = new ArrayList<>();
            List<String> placeholders = new ArrayList<>();
            List<Object> values = new ArrayList<>();
            for (int i = start; i < TableConfig.FIELDS[index].length; i++) {
                String field = TableConfig.FIELDS[index][i];
                String text = inputs.get(i - start).getText().trim();
                if (text.isEmpty() && !field.equals("grade")) throw new IllegalArgumentException(TableConfig.LABELS[index][i] + "不能为空。");
                Object value = text;
                if (text.isEmpty()) value = null;
                else if (field.endsWith("_id")) value = Long.parseLong(text);
                else if (field.equals("class_hours")) value = Integer.parseInt(text);
                else if (field.equals("grade") || field.equals("credits")) {
                    BigDecimal number = new BigDecimal(text);
                    boolean grade = field.equals("grade");
                    if (number.signum() < 0 || (!grade && number.signum() == 0)
                            || number.compareTo(new BigDecimal(grade ? "100" : "30")) > 0
                            || number.stripTrailingZeros().scale() > (grade ? 2 : 1))
                        throw new IllegalArgumentException("请检查成绩或学分的范围、小数位数。");
                    value = number;
                }
                columns.add("[" + field + "]" + (editing ? "=?" : ""));
                placeholders.add("?"); values.add(value);
            }
            String sql;
            if (editing) {
                sql = "UPDATE dbo.[" + TableConfig.TABLES[index] + "] SET " + String.join(",", columns) + " WHERE " + where(index);
                keys(index, row, values);
            } else sql = "INSERT dbo.[" + TableConfig.TABLES[index] + "] (" + String.join(",", columns)
                + ") VALUES (" + String.join(",", placeholders) + ")";
            work(() -> { Database.execute(sql, values); return Database.readTable(index); });
        } catch (IllegalArgumentException exception) {
            JOptionPane.showMessageDialog(this, "请检查输入：" + exception.getMessage());
        }
    }

    private void remove() {
        int index = select.getSelectedIndex(), row = table.getSelectedRow();
        if (row < 0) { JOptionPane.showMessageDialog(this, "请先选择一条记录。"); return; }
        if (JOptionPane.showConfirmDialog(this, "确定删除选中的记录？", "确认删除",
                JOptionPane.YES_NO_OPTION) != JOptionPane.YES_OPTION) return;
        List<Object> values = new ArrayList<>(); keys(index, row, values);
        work(() -> { Database.execute("DELETE FROM dbo.[" + TableConfig.TABLES[index] + "] WHERE " + where(index), values); return Database.readTable(index); });
    }

    // 数据库访问放到后台线程，窗口不会因等待查询而卡住。
    private void work(Callable<DefaultTableModel> operation) {
        buttons(false); status.setText("正在访问本机 SQL Server…");
        new SwingWorker<DefaultTableModel, Void>() {
            @Override protected DefaultTableModel doInBackground() throws Exception { return operation.call(); }
            @Override protected void done() {
                try {
                    table.setModel(get());
                    status.setText("TeachingManagement · 共 " + table.getRowCount() + " 条记录");
                } catch (Exception exception) {
                    Throwable cause = exception.getCause() == null ? exception : exception.getCause();
                    status.setText("操作失败，可刷新后重试。");
                    JOptionPane.showMessageDialog(MainWindow.this, cause.getMessage(), "数据库提示", JOptionPane.ERROR_MESSAGE);
                } finally { buttons(true); }
            }
        }.execute();
    }
    private void buttons(boolean enabled) {
        select.setEnabled(enabled); refresh.setEnabled(enabled);
        boolean writable = enabled && select.getSelectedIndex() < TableConfig.FIELDS.length;
        add.setEnabled(writable); edit.setEnabled(writable); delete.setEnabled(writable);
    }

}
