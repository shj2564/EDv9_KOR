using System;
using System.Diagnostics;
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;
using System.ComponentModel;
using System.Globalization;
using System.Threading;

public static class IsoReadAhead {
 const uint READ=0x80000000, SHARE=3, OPEN=3, OVERLAPPED_FLAG=0x40000000, PENDING=997, EOF=38, SECTOR=2048;
 [StructLayout(LayoutKind.Sequential)] struct Ov {public IntPtr Internal, InternalHigh;public uint Offset, OffsetHigh;public IntPtr Event;}
 [DllImport("kernel32.dll",CharSet=CharSet.Unicode,SetLastError=true)] static extern SafeFileHandle CreateFile(string path,uint access,uint share,IntPtr sec,uint disp,uint flags,IntPtr temp);
 [DllImport("kernel32.dll",SetLastError=true)] static extern bool ReadFile(SafeFileHandle h,IntPtr b,uint n,out uint got,IntPtr ov);
 [DllImport("kernel32.dll",SetLastError=true)] static extern bool GetOverlappedResult(SafeFileHandle h,IntPtr ov,out uint n,bool wait);
 [DllImport("kernel32.dll",SetLastError=true)] static extern bool CancelIoEx(SafeFileHandle h,IntPtr ov);
 [DllImport("kernel32.dll",SetLastError=true)] static extern bool ResetEvent(IntPtr h);
 [DllImport("kernel32.dll",CharSet=CharSet.Unicode)] static extern uint GetDriveType(string root);
 [DllImport("bcrypt.dll",CharSet=CharSet.Unicode)] static extern int BCryptOpenAlgorithmProvider(out IntPtr a,string alg,string impl,uint flags);
 [DllImport("bcrypt.dll")] static extern int BCryptCreateHash(IntPtr a,out IntPtr h,IntPtr obj,uint objlen,IntPtr secret,uint secretlen,uint flags);
 [DllImport("bcrypt.dll")] static extern int BCryptHashData(IntPtr h,IntPtr b,uint n,uint flags);
 [DllImport("bcrypt.dll")] static extern int BCryptFinishHash(IntPtr h,byte[] b,uint n,uint flags);
 [DllImport("bcrypt.dll")] static extern int BCryptDestroyHash(IntPtr h);
 [DllImport("bcrypt.dll")] static extern int BCryptCloseAlgorithmProvider(IntPtr a,uint flags);
 static void Check(int n){if(n!=0)throw new Exception("BCrypt status "+n.ToString("X8"));}
 sealed class Slot:IDisposable{
  public IntPtr Data,Over;public EventWaitHandle Event;public long Pos;public uint Count;public bool Active;
  public Slot(int bytes){try{Data=Marshal.AllocHGlobal(bytes);Over=Marshal.AllocHGlobal(Marshal.SizeOf(typeof(Ov)));Event=new EventWaitHandle(false,EventResetMode.ManualReset);}catch{Dispose();throw;}}
  public void Begin(SafeFileHandle f,long pos,uint count){if(Active)throw new InvalidOperationException("Pending read");Pos=pos;Count=count;IntPtr ev=Event.SafeWaitHandle.DangerousGetHandle();if(!ResetEvent(ev))throw new Win32Exception();Marshal.StructureToPtr(new Ov {Offset=(uint)pos,OffsetHigh=(uint)(pos>>32),Event=ev},Over,false);
   uint got;bool ok=ReadFile(f,Data,count,out got,Over);int err=Marshal.GetLastWin32Error();if(!ok&&err!=PENDING)throw new Win32Exception(err);Active=true;}
  public void End(SafeFileHandle f){if(!Active)throw new InvalidOperationException();uint got;bool ok=GetOverlappedResult(f,Over,out got,true);int err=Marshal.GetLastWin32Error();Active=false;if(!ok)throw new Win32Exception(err);if(got!=Count)throw new Exception("Short read at "+Pos+": "+got+"/"+Count);}
  public void Drain(SafeFileHandle f){if(!Active)return;CancelIoEx(f,Over);uint got;GetOverlappedResult(f,Over,out got,true);Active=false;}
  public void Dispose(){if(Event!=null)Event.Dispose();if(Over!=IntPtr.Zero)Marshal.FreeHGlobal(Over);if(Data!=IntPtr.Zero)Marshal.FreeHGlobal(Data);}
 }
 static void Feed(IntPtr h,Slot s,long norm){long first=Math.Max(s.Pos,norm),last=Math.Min(s.Pos+s.Count,norm+64);for(long p=first;p<last;p++)Marshal.WriteByte(s.Data,(int)(p-s.Pos),48);Check(BCryptHashData(h,s.Data,s.Count,0));}
 static uint Size(long remaining,int chunk){return (uint)Math.Min(remaining,chunk);}
 static string Run(string drive,long total,long norm,string expected,int mib,bool pipeline){
 if(total<=0||total%SECTOR!=0||norm<0||norm>total-64)throw new ArgumentException("Invalid media dimensions");
 if(drive.Length!=2||drive[1]!=':'||GetDriveType(drive+"\\")!=5)throw new ArgumentException("CD-ROM volume required");
 int chunk=checked(mib*1024*1024);if(mib<1||mib>32)throw new ArgumentException("Invalid buffer size");
 var watch=Stopwatch.StartNew();var f=CreateFile(@"\\.\"+drive,READ,SHARE,IntPtr.Zero,OPEN,pipeline?OVERLAPPED_FLAG:0,IntPtr.Zero);
 if(f.IsInvalid){f.Dispose();throw new Win32Exception();}
 IntPtr alg=IntPtr.Zero,h=IntPtr.Zero;Slot a=null,b=null;long pos=0;int calls=0;byte[] hash=new byte[32];double rs=0,hs=0;
 try{
  Check(BCryptOpenAlgorithmProvider(out alg,"SHA256",null,0));Check(BCryptCreateHash(alg,out h,IntPtr.Zero,0,IntPtr.Zero,0,0));a=new Slot(chunk);
  if(pipeline){b=new Slot(chunk);Slot cur=a,next=b;cur.Begin(f,0,Size(total,chunk));calls++;
   while(pos<total){long t=Stopwatch.GetTimestamp();cur.End(f);rs+=(Stopwatch.GetTimestamp()-t)/(double)Stopwatch.Frequency;if(cur.Pos!=pos)throw new Exception("Out of order");long end=pos+cur.Count;
    if(end<total){next.Begin(f,end,Size(total-end,chunk));calls++;}
    t=Stopwatch.GetTimestamp();Feed(h,cur,norm);hs+=(Stopwatch.GetTimestamp()-t)/(double)Stopwatch.Frequency;pos=end;Slot tmp=cur;cur=next;next=tmp;}
  }else{
   while(pos<total){a.Pos=pos;a.Count=Size(total-pos,chunk);uint got;long t=Stopwatch.GetTimestamp();if(!ReadFile(f,a.Data,a.Count,out got,IntPtr.Zero)||got!=a.Count)throw new Exception("Short read at "+pos);rs+=(Stopwatch.GetTimestamp()-t)/(double)Stopwatch.Frequency;calls++;t=Stopwatch.GetTimestamp();Feed(h,a,norm);hs+=(Stopwatch.GetTimestamp()-t)/(double)Stopwatch.Frequency;pos+=a.Count;}
  }
  // Ensure no readable sector exists beyond approved length. Accept only documented EOF or a zero-length successful read.
  if(pipeline){
   try{a.Begin(f,total,SECTOR);uint got;bool ok=GetOverlappedResult(f,a.Over,out got,true);int err=Marshal.GetLastWin32Error();a.Active=false;if(ok&&got!=0)throw new Exception("Extra data");if(!ok&&err!=EOF&&err!=87&&err!=27)throw new Win32Exception(err);}catch(Win32Exception e){if(e.NativeErrorCode!=EOF&&e.NativeErrorCode!=87&&e.NativeErrorCode!=27)throw;}
  }else{uint got;bool ok=ReadFile(f,a.Data,SECTOR,out got,IntPtr.Zero);int err=Marshal.GetLastWin32Error();if(ok&&got!=0)throw new Exception("Extra data");if(!ok&&err!=EOF&&err!=87&&err!=27)throw new Win32Exception(err);}
  Check(BCryptFinishHash(h,hash,32,0));string hex=BitConverter.ToString(hash).Replace("-","");if(!String.Equals(hex,expected,StringComparison.OrdinalIgnoreCase))throw new Exception("DIGEST_MISMATCH "+hex);
  return String.Format(CultureInfo.InvariantCulture,"{0} MiB={1} bytes={2} calls={3} readwait={4:F3} hash={5:F3} total={6:F3} digest={7}",pipeline?"PIPE":"SYNC",mib,pos,calls,rs,hs,watch.Elapsed.TotalSeconds,hex);
 }finally{if(a!=null)a.Drain(f);if(b!=null)b.Drain(f);if(a!=null)a.Dispose();if(b!=null)b.Dispose();if(h!=IntPtr.Zero)BCryptDestroyHash(h);if(alg!=IntPtr.Zero)BCryptCloseAlgorithmProvider(alg,0);f.Dispose();}
 }
 public static int Main(string[] args){try{if(args.Length!=5)throw new ArgumentException("Usage: IsoReadAhead.exe H: length normOffset expectedSHA mode(sync|pipe)");if(args[4]!="sync"&&args[4]!="pipe")throw new ArgumentException("Invalid mode");if(args[3].Length!=64)throw new ArgumentException("Invalid hash");Console.WriteLine(Run(args[0],long.Parse(args[1],CultureInfo.InvariantCulture),long.Parse(args[2],CultureInfo.InvariantCulture),args[3],4,args[4]=="pipe"));return 0;}catch(Exception e){Console.Error.WriteLine("FAIL: "+e.Message);return 1;}}
}