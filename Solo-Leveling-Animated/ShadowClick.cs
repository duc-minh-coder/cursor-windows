using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;

using System.Runtime.InteropServices;
using System.Threading;
using System.Windows.Forms;

public static class ShadowClick
{
    public static void Run(bool test)
    {
        bool owner;
        using (var mutex = new Mutex(true, @"Local\SoloLevelingShadowClick", out owner))
        {
            if (!owner)
            {
                if (test) throw new InvalidOperationException("Click effect already running.");
                return;
            }
            SetProcessDPIAware();
            using (var context = new EffectContext(test))
                Application.Run(context);
        }
    }

    [DllImport("user32.dll")]
    private static extern bool SetProcessDPIAware();

    private sealed class EffectContext : ApplicationContext
    {
        private readonly List<Pulse> pulses = new List<Pulse>();
        private readonly System.Windows.Forms.Timer timer = new System.Windows.Forms.Timer { Interval = 16 };
        private readonly Stopwatch clock = Stopwatch.StartNew();
        private readonly NotifyIcon tray;
        private readonly HookProc receive;
        private readonly bool test;
        private IntPtr hook;
        private Point? pending;
        private bool alternate;
        private bool shown;
        private bool disposed;

        public EffectContext(bool test)
        {
            this.test = test;
            receive = OnMouse;
            hook = SetWindowsHookEx(14, receive, GetModuleHandle(null), 0);
            if (hook == IntPtr.Zero)
                throw new System.ComponentModel.Win32Exception(Marshal.GetLastWin32Error());

            var menu = new ContextMenuStrip();
            menu.Items.Add("Exit click effect", null, delegate { ExitThread(); });
            tray = new NotifyIcon {
                Icon = SystemIcons.Information, Text = "Solo Leveling - Shadow Click",
                ContextMenuStrip = menu, Visible = !test
            };
            timer.Tick += OnTick;
            timer.Start();
            if (test) pending = Cursor.Position;
        }

        private IntPtr OnMouse(int code, IntPtr message, IntPtr data)
        {
            int id = message.ToInt32();
            if (code >= 0 && (id == 0x0201 || id == 0x0204))
            {
                pending = new Point(Marshal.ReadInt32(data), Marshal.ReadInt32(data, 4));
                alternate = id == 0x0204;
            }
            return CallNextHookEx(hook, code, message, data);
        }

        private void OnTick(object sender, EventArgs args)
        {
            long now = clock.ElapsedMilliseconds;
            if (pending.HasValue)
            {
                if (pulses.Count >= 12)
                {
                    pulses[0].Dispose();
                    pulses.RemoveAt(0);
                }
                var pulse = new Pulse(pending.Value, now, alternate);
                pending = null;
                pulses.Add(pulse);
                pulse.Show();
                shown = true;
            }
            for (int i = pulses.Count - 1; i >= 0; i--)
            {
                if (pulses[i].Advance(now)) continue;
                pulses[i].Dispose();
                pulses.RemoveAt(i);
            }
            if (test && shown && pulses.Count == 0) ExitThread();
        }

        protected override void Dispose(bool disposing)
        {
            if (hook != IntPtr.Zero)
            {
                UnhookWindowsHookEx(hook);
                hook = IntPtr.Zero;
            }
            if (disposing && !disposed)
            {
                disposed = true;
                timer.Dispose();
                foreach (var pulse in pulses) pulse.Dispose();
                tray.Visible = false;
                tray.ContextMenuStrip.Dispose();
                tray.Dispose();
            }
            base.Dispose(disposing);
        }
    }

    private sealed class Pulse : Form
    {
        private readonly long start;
        private readonly Color accent;
        private double progress;

        public Pulse(Point point, long start, bool alternate)
        {
            this.start = start;
            accent = alternate ? Color.FromArgb(104, 206, 255) : Color.FromArgb(171, 116, 255);
            FormBorderStyle = FormBorderStyle.None;
            StartPosition = FormStartPosition.Manual;
            Bounds = new Rectangle(point.X - 48, point.Y - 48, 96, 96);
            ShowInTaskbar = false;
            TopMost = true;
            BackColor = Color.Magenta;
            TransparencyKey = BackColor;
            DoubleBuffered = true;
        }

        protected override bool ShowWithoutActivation { get { return true; } }
        protected override CreateParams CreateParams
        {
            get
            {
                var parameters = base.CreateParams;
                parameters.ExStyle |= 0x08000000 | 0x00000020 | 0x00000080 | 0x00080000;
                return parameters;
            }
        }

        protected override void WndProc(ref Message message)
        {
            if (message.Msg == 0x0084)
            {
                message.Result = new IntPtr(-1);
                return;
            }
            base.WndProc(ref message);
        }

        public bool Advance(long now)
        {
            progress = (now - start) / 350.0;
            if (progress >= 1) return false;
            Opacity = Math.Max(0.04, 1 - progress * progress);
            Invalidate();
            return true;
        }

        protected override void OnPaint(PaintEventArgs args)
        {
            float radius = (float)(5 + 31 * (1 - Math.Pow(1 - progress, 2)));
            var g = args.Graphics;
            using (var outer = new Pen(accent, 2.2f))
            using (var core = new Pen(Color.FromArgb(238, 225, 255), 1.1f))
            using (var sparks = new SolidBrush(accent))
            {
                g.DrawEllipse(outer, 48-radius, 48-radius, radius*2, radius*2);
                float inner = radius * .58f;
                g.DrawEllipse(core, 48-inner, 48-inner, inner*2, inner*2);
                for (int i=0; i<6; i++)
                {
                    double angle = i * Math.PI / 3 + progress;
                    float x = 48 + (float)Math.Cos(angle) * (radius + 5);
                    float y = 48 + (float)Math.Sin(angle) * (radius + 5);
                    g.FillPolygon(sparks, new[] {new PointF(x,y-3),new PointF(x+2,y),
                        new PointF(x,y+3),new PointF(x-2,y)});
                }
            }
        }
    }

    private delegate IntPtr HookProc(int code, IntPtr message, IntPtr data);
    [DllImport("user32.dll", SetLastError = true)]
    private static extern IntPtr SetWindowsHookEx(int id, HookProc callback, IntPtr module, uint thread);
    [DllImport("user32.dll")]
    private static extern IntPtr CallNextHookEx(IntPtr hook, int code, IntPtr message, IntPtr data);
    [DllImport("user32.dll")]
    private static extern bool UnhookWindowsHookEx(IntPtr hook);
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)]
    private static extern IntPtr GetModuleHandle(string module);
}

