// Apprentice - Explorer folder windows only. Out-of-process, no DLLs or taskbar changes.
using System;
using System.Text;
using System.IO;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows.Forms;
using System.Diagnostics;
class ApprenticeFolders {
  const int Corner=33, Backdrop=38;
  const string StopName=@"Local\Apprentice-Folders-Restore-v1";
  static string dir=AppDomain.CurrentDomain.BaseDirectory;
  static string journal;
  static int owner;
  static Dictionary<IntPtr,int[]> original=new Dictionary<IntPtr,int[]>();
  delegate bool Enumeration(IntPtr hwnd, IntPtr data);
  delegate void WindowEvent(IntPtr hook,uint ev,IntPtr hwnd,int obj,int child,uint tid,uint time);
  [DllImport("user32.dll")] static extern IntPtr GetShellWindow();
  [DllImport("user32.dll")] static extern bool EnumWindows(Enumeration cb,IntPtr data);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h,out int id);
  [DllImport("user32.dll",CharSet=CharSet.Unicode)] static extern int GetClassName(IntPtr h,StringBuilder name,int length);
  [DllImport("user32.dll")] static extern IntPtr SetWinEventHook(uint min,uint max,IntPtr module,WindowEvent fn,uint pid,uint tid,uint flags);
  [DllImport("user32.dll")] static extern bool UnhookWinEvent(IntPtr h);
  [DllImport("dwmapi.dll")] static extern int DwmGetWindowAttribute(IntPtr h,int id,out int val,int count);
  [DllImport("dwmapi.dll")] static extern int DwmSetWindowAttribute(IntPtr h,int id,ref int val,int count);
  static bool Folder(IntPtr h){
    int pid;GetWindowThreadProcessId(h,out pid);
    if(pid!=owner)return false;
    StringBuilder name=new StringBuilder(64);
    return GetClassName(h,name,64)>0 && name.ToString()=="CabinetWClass";
  }
  static void Log(string s){
    File.AppendAllText(journal,DateTime.UtcNow.ToString("o")+" "+s+Environment.NewLine);
  }
  static bool Read(IntPtr h,int k,out int value){return DwmGetWindowAttribute(h,k,out value,4)==0;}
  static bool Write(IntPtr h,int k,int v){
    int checkedValue;
    return Folder(h)&&DwmSetWindowAttribute(h,k,ref v,4)==0&&Read(h,k,out checkedValue)&&checkedValue==v;
  }
  static bool RestoreOne(IntPtr h,int k,int saved){
    int cur;
    if(!Read(h,k,out cur))return false;
    return cur!=1||cur==saved||Write(h,k,saved);
  }
  static void Restore(IntPtr h){
    int[] a;
    if(!original.TryGetValue(h,out a)||!Folder(h))return;
    bool bg=RestoreOne(h,Backdrop,a[1]),edge=RestoreOne(h,Corner,a[0]);
    try{Log("restored "+h+" corner="+edge+" backdrop="+bg);}catch(IOException){}
  }
  static void Apply(IntPtr h){
    if(!IsWindowVisible(h)||!Folder(h)||original.ContainsKey(h))return;
    int a,b;
    if(!Read(h,Corner,out a)||!Read(h,Backdrop,out b)||a<0||a>3||b<0||b>4)return;
    if(a==1&&b==1)return;
    Log("before "+h+" corner="+a+" backdrop="+b);
    original[h]=new int[]{a,b};
    if((a!=1&&!Write(h,Corner,1))||(b!=1&&!Write(h,Backdrop,1))){
      Restore(h);Log("unsupported "+h);return;
    }
    Log("applied "+h+" corner=1 backdrop=1");
  }
  static WindowEvent observer=Observe;
  static void Observe(IntPtr hook,uint ev,IntPtr h,int obj,int child,uint tid,uint time){
    if(obj!=0||child!=0||h==IntPtr.Zero)return;
    try{
      if(ev==0x8001){original.Remove(h);return;}
      if(ev==0x8002)Apply(h);
    }catch(Exception){Application.ExitThread();}
  }
  [STAThread] static int Main(string[] argv){
    if(argv.Length==1&&argv[0]=="restore"){
      EventWaitHandle signal;
      if(!EventWaitHandle.TryOpenExisting(StopName,out signal))return 2;
      using(signal){signal.Set();}return 0;
    }
    if(argv.Length!=0)return 3;
    bool first;
    using(Mutex lockfile=new Mutex(true,@"Local\Apprentice-Folders-v1",out first)){
      if(!first)return 4;
      GetWindowThreadProcessId(GetShellWindow(),out owner);
      if(owner<=0)return 5;
      using(Process explorer=Process.GetProcessById(owner))
      using(EventWaitHandle stop=new EventWaitHandle(false,EventResetMode.ManualReset,StopName))
      using(System.Windows.Forms.Timer timer=new System.Windows.Forms.Timer()){
        if(!String.Equals(explorer.MainModule.FileName,Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Windows),"explorer.exe"),StringComparison.OrdinalIgnoreCase))return 6;
        journal=Path.Combine(dir,"before-"+DateTime.UtcNow.ToString("yyyyMMdd-HHmmssfff")+".txt");
        Log("Explorer "+owner+"; restore via Apprentice-Folders.exe restore; per-window only.");
        IntPtr listener=SetWinEventHook(0x8001,0x8002,IntPtr.Zero,observer,(uint)owner,0,0);
        if(listener==IntPtr.Zero)return 7;
        try{
          EnumWindows(delegate(IntPtr w,IntPtr p){Apply(w);return true;},IntPtr.Zero);
          timer.Interval=1200;
          timer.Tick+=delegate{if(stop.WaitOne(0)||explorer.HasExited)Application.ExitThread();};
          timer.Start();Application.Run();
        }finally{
          timer.Stop();UnhookWinEvent(listener);
          foreach(IntPtr h in new List<IntPtr>(original.Keys))Restore(h);
        }
      }
    }
    return 0;
  }
}

