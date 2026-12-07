// NotepadDemo: stands in for the plan-A engine in CI.
// Launches real Notepad, types real keystrokes into it, reads the live caret
// position (Win32 GetGUIThreadInfo), and emits the engine contract's NDJSON on
// stdout so the PromptPocket shell places the popup exactly as the engine
// would. Exits after a hide, which ends the shell.
using System.Diagnostics;
using System.Drawing;
using System.Runtime.InteropServices;
using System.Text.Json;
using System.Windows.Forms;

namespace PromptPocket.NotepadDemo;

internal static class Program
{
    [STAThread]
    private static int Main()
    {
        var np = Process.Start(new ProcessStartInfo("notepad.exe") { UseShellExecute = true })!;
        np.WaitForInputIdle(10000);
        Thread.Sleep(2500);
        np.Refresh();
        var hwnd = np.MainWindowHandle;
        if (hwnd == IntPtr.Zero) { Emit(new Dictionary<string, object> { ["event"] = "harness_error", ["detail"] = "no notepad window" }); return 1; }

        // Known geometry so CI frames show Notepad and the popup together.
        NativeMethods.SetWindowPos(hwnd, IntPtr.Zero, 60, 60, 720, 420, 0x0040);
        NativeMethods.SetForegroundWindow(hwnd);
        Thread.Sleep(600);

        SendKeys.SendWait("git");
        Thread.Sleep(800);

        var caret = CaretBottomLeft(hwnd);
        var items = new[]
        {
            new { id = "s1", title = "git amend last commit", body = "git commit --amend --no-edit", tags = new[] { "git", "shell" }, apps = new[] { "Notepad" }, score = 0.98 },
            new { id = "s2", title = "GitHub PR reply - change request", body = "Thanks for the PR. Two changes before merge: ...", tags = new[] { "github", "reply" }, apps = Array.Empty<string>(), score = 0.91 }
        };
        Emit(new { @event = "results", query = "git", selected = 1, x = caret.X, y = caret.Y, items });
        Thread.Sleep(6000);
        Emit(new { @event = "hide" });
        Thread.Sleep(500);
        try { np.Kill(); } catch { }
        return 0;
    }

    private static Point CaretBottomLeft(IntPtr hwnd)
    {
        uint tid = NativeMethods.GetWindowThreadProcessId(hwnd, out _);
        var info = new NativeMethods.GUITHREADINFO { cbSize = Marshal.SizeOf<NativeMethods.GUITHREADINFO>() };
        if (NativeMethods.GetGUIThreadInfo(tid, ref info) && info.hwndCaret != IntPtr.Zero)
        {
            var pt = new Point(info.rcCaret.left, info.rcCaret.bottom + 6);
            NativeMethods.ClientToScreen(info.hwndCaret, ref pt);
            if (pt.X > 0 || pt.Y > 0) return pt;
        }
        // Fallback: modern Notepad may not expose a Win32 caret. Place below the
        // first text line so the popup never covers what is being typed.
        var client = new Point(40, 64);
        NativeMethods.ClientToScreen(hwnd, ref client);
        return client;
    }

    private static void Emit(object ev)
    {
        Console.Out.WriteLine(JsonSerializer.Serialize(ev));
        Console.Out.Flush();
    }
}

internal static class NativeMethods
{
    [StructLayout(LayoutKind.Sequential)]
    public struct RECT { public int left, top, right, bottom; }

    [StructLayout(LayoutKind.Sequential)]
    public struct GUITHREADINFO
    {
        public int cbSize;
        public int flags;
        public IntPtr hwndActive, hwndFocus, hwndCapture, hwndMenuOwner, hwndMoveSize, hwndCaret;
        public RECT rcCaret;
    }

    [DllImport("user32.dll")] public static extern bool GetGUIThreadInfo(uint idThread, ref GUITHREADINFO lpgui);
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint processId);
    [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr hWnd, ref Point lpPoint);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr hWnd, IntPtr after, int x, int y, int cx, int cy, uint flags);
}
