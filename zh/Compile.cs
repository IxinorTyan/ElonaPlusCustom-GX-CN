using System;
using System.Runtime.InteropServices;
using System.IO;
using System.Text;

// HSP 3.6 compiler DLL, x86 ABI.
class Compile {
    [DllImport("kernel32.dll", CharSet=CharSet.Unicode)] static extern bool SetDllDirectory(string path);
    [DllImport("hspcmp.dll",EntryPoint="_hsc_ini@16")] static extern int Init(int a,string fn,int c,int d);
    [DllImport("hspcmp.dll",EntryPoint="_hsc_objname@16")] static extern int Obj(int a,string fn,int c,int d);
    [DllImport("hspcmp.dll",EntryPoint="_hsc_compath@16")] static extern int Common(int a,string path,int c,int d);
    [DllImport("hspcmp.dll",EntryPoint="_hsc_comp@16")] static extern int Build(int a,int b,int c,int d);
    [DllImport("hspcmp.dll",EntryPoint="_hsc3_make@16")] static extern int Pack(int a,string path,int c,int d);
    [DllImport("hspcmp.dll",EntryPoint="_hsc3_messize@16")] static extern int Size(ref int size,int b,int c,int d);
    [DllImport("hspcmp.dll",EntryPoint="_hsc_getmes@16")] static extern int Log([Out] byte[] text,int b,int c,int d);

    static void Check(int status,string stage) {
        int n=0;
        Size(ref n,0,0,0);
        byte[] data=new byte[Math.Max(65536,n+16)];
        Log(data,0,0,0);
        string log=Encoding.GetEncoding(932).GetString(data).TrimEnd('\0');
        File.WriteAllText(stage+".log",log);
        if (status!=0) {
            Console.WriteLine(log.Substring(Math.Max(0,log.Length-800)));
            Environment.Exit(1);
        }
        Console.WriteLine(stage+" OK");
    }
    static void Main(string[] args) {
        string sdk=Path.GetFullPath(args[0])+@"\";
        SetDllDirectory(sdk);
        Directory.SetCurrentDirectory(args[1]);
        Init(0,"main.hsp",0,0);
        Obj(0,"start.ax",0,0);
        Common(0,sdk+@"common\",0,0);
        // Generate packfile (4) and read UTF-8 source (32).
        Check(Build(0,36,0,0),"compile");
        Check(Pack(0,sdk,0,0),"pack");
    }
}
