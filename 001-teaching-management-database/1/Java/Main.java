import javax.swing.SwingUtilities;
import javax.swing.UIManager;

public class Main {
    // 运行这个 main 方法，启动 Swing 界面。
    public static void main(String[] args) throws Exception {
        UIManager.setLookAndFeel(UIManager.getSystemLookAndFeelClassName());
        SwingUtilities.invokeLater(() -> new MainWindow().setVisible(true));
    }
}
