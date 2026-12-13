using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Media;

namespace Keypop
{
    /// Invisible window: only the keys show. Clicking never steals the focus from your app.
    public sealed class KeypadWindow : Window
    {
        readonly Settings _settings;
        readonly List<KeyCap> _caps = new();
        public StackPanel Pad { get; }

        // drag / click tracking
        KeyCap? _down;
        bool _dragging;
        Point _startCursor;
        double _startLeft, _startTop;

        public KeypadWindow(Settings settings)
        {
            _settings = settings;
            Title = "Keypop";
            WindowStyle = WindowStyle.None;
            AllowsTransparency = true;
            Background = Brushes.Transparent; // no block behind the keys
            ShowInTaskbar = false;
            ResizeMode = ResizeMode.NoResize;
            SizeToContent = SizeToContent.WidthAndHeight;
            Topmost = settings.AlwaysOnTop;
            ShowActivated = false;

            Pad = BuildPad(Themes.Parse(settings.Theme));
            Content = Pad;

            Loaded += (_, _) => PlaceWindow();
            SourceInitialized += (_, _) => MakeNonActivating();
        }

        public StackPanel BuildPad(ThemeName theme)
        {
            var pad = new StackPanel { Orientation = Orientation.Vertical, Margin = new Thickness(Keys.Margin) };
            for (int r = 0; r < Keys.Rows.Length; r++)
            {
                var row = new StackPanel { Orientation = Orientation.Horizontal, Margin = new Thickness(0, r == 0 ? 0 : Keys.Gap, 0, 0) };
                for (int k = 0; k < Keys.Rows[r].Length; k++)
                {
                    var cap = new KeyCap(Keys.Rows[r][k], theme) { Margin = new Thickness(k == 0 ? 0 : Keys.Gap, 0, 0, 0) };
                    cap.MouseLeftButtonDown += OnDown;
                    cap.MouseMove += OnMove;
                    cap.MouseLeftButtonUp += OnUp;
                    _caps.Add(cap);
                    row.Children.Add(cap);
                }
                pad.Children.Add(row);
            }
            return pad;
        }

        public void SetTheme(ThemeName theme)
        {
            foreach (var c in _caps) c.Theme = theme;
        }

        public void SetOnTop(bool onTop) => Topmost = onTop;

        public void MoveToCorner()
        {
            var area = SystemParameters.WorkArea;
            Left = area.Right - ActualWidth - 12;
            Top = area.Bottom - ActualHeight - 12;
            SavePosition();
        }

        void PlaceWindow()
        {
            var area = SystemParameters.WorkArea;
            if (_settings.X is double x && _settings.Y is double y &&
                x > SystemParameters.VirtualScreenLeft - 50 && x < SystemParameters.VirtualScreenLeft + SystemParameters.VirtualScreenWidth - 50 &&
                y > SystemParameters.VirtualScreenTop - 50 && y < SystemParameters.VirtualScreenTop + SystemParameters.VirtualScreenHeight - 50)
            {
                Left = x;
                Top = y;
            }
            else
            {
                Left = area.Right - ActualWidth - 12;
                Top = area.Bottom - ActualHeight - 12;
            }
        }

        void SavePosition()
        {
            _settings.X = Left;
            _settings.Y = Top;
            _settings.Save();
        }

        void MakeNonActivating()
        {
            var hwnd = new WindowInteropHelper(this).Handle;
            var style = Native.GetWindowLongPtr(hwnd, Native.GWL_EXSTYLE).ToInt64();
            style |= Native.WS_EX_NOACTIVATE | Native.WS_EX_TOOLWINDOW;
            Native.SetWindowLongPtr(hwnd, Native.GWL_EXSTYLE, new IntPtr(style));
            HwndSource.FromHwnd(hwnd)?.AddHook(Hook);
        }

        static IntPtr Hook(IntPtr hwnd, int msg, IntPtr wParam, IntPtr lParam, ref bool handled)
        {
            if (msg == Native.WM_MOUSEACTIVATE)
            {
                handled = true;
                return new IntPtr(Native.MA_NOACTIVATE);
            }
            return IntPtr.Zero;
        }

        // ------------ click = press the key, drag = move the keys ------------

        Point CursorPos() => PointToScreen(Mouse.GetPosition(this)); // physical pixels

        double Scale() => PresentationSource.FromVisual(this)?.CompositionTarget?.TransformToDevice.M11 ?? 1;

        void OnDown(object sender, MouseButtonEventArgs e)
        {
            _down = (KeyCap)sender;
            _dragging = false;
            _startCursor = CursorPos();
            _startLeft = Left;
            _startTop = Top;
            _down.Pressed = true;
            _down.CaptureMouse();
            e.Handled = true;
        }

        void OnMove(object sender, MouseEventArgs e)
        {
            if (_down == null || e.LeftButton != MouseButtonState.Pressed) return;
            var now = CursorPos();
            var dx = now.X - _startCursor.X;
            var dy = now.Y - _startCursor.Y;
            if (!_dragging && Math.Sqrt(dx * dx + dy * dy) > 4)
            {
                _dragging = true;
                _down.Pressed = false;
            }
            if (_dragging)
            {
                var s = Scale();
                Left = _startLeft + dx / s;
                Top = _startTop + dy / s;
            }
        }

        void OnUp(object sender, MouseButtonEventArgs e)
        {
            if (_down == null) return;
            var cap = _down;
            cap.ReleaseMouseCapture();
            cap.Pressed = false;
            _down = null;
            if (_dragging) SavePosition();
            else Actions.Run(cap.Def.Action);
            _dragging = false;
            e.Handled = true;
        }
    }
}
