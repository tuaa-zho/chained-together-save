using System;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Windows.Forms;
using System.Diagnostics;
using System.Security.Cryptography;
using System.Collections.Generic;
using Microsoft.Win32;

class Setup {
    const string Mod = @"ue4ss\Mods\TeamReturn";
    const string Script = Mod + @"\Scripts\main.lua";
    const string Config = @"ue4ss\Mods\mods.txt";
    const string Title = "TeamReturn 3.8.0";
    static string here = AppDomain.CurrentDomain.BaseDirectory;
    static string source = Path.Combine(here, "Win64");
    static string root;
    static string At(string f) { return Path.Combine(root, f); }
    static string Hash(string f) {
        using (var s = File.OpenRead(f)) using (var h = SHA256.Create())
            return BitConverter.ToString(h.ComputeHash(s));
    }
    static IEnumerable<string> Libraries() {
        string steam = Registry.GetValue(@"HKEY_CURRENT_USER\Software\Valve\Steam","SteamPath","") as string;
        if (String.IsNullOrEmpty(steam)) yield break;
        yield return steam;
        string f = Path.Combine(steam,@"steamapps\libraryfolders.vdf");
        if (File.Exists(f)) foreach(string line in File.ReadLines(f)) {
            string[] p = line.Split('"');
            if (p.Length >= 4 && p[1]=="path") yield return p[3].Replace(@"\\",@"\");
        }
    }
    static string Locate() {
        foreach (var lib in Libraries()) {
            string b = Path.GetFullPath(Path.Combine(lib,@"steamapps\common\ChainedTogether\ChainedTogether\Binaries\Win64"));
            if (File.Exists(Path.Combine(b,"ChainedTogether-Win64-Shipping.exe"))) return b;
        }
        throw new Exception("找不到游戏 / Game not found in Steam libraries");
    }
    static void Write(string f,byte[] bytes) {
        Directory.CreateDirectory(Path.GetDirectoryName(f));
        string temp = f + "." + Guid.NewGuid().ToString("N") + ".tmp";
        try {
            File.WriteAllBytes(temp,bytes);
            if(File.Exists(f)) File.Replace(temp,f,null); else File.Move(temp,f);
        } finally { if(File.Exists(temp)) File.Delete(temp); }
    }
    static byte[] Payload() {
        string file = Path.Combine(source, Script);
        var folder = new DirectoryInfo(here);
        if (!Regex.IsMatch(folder.FullName.TrimEnd('\\'), @"(?i)\\steamapps\\workshop\\content\\2567870\\[0-9]+$"))
            return File.ReadAllBytes(file);
        if (file.Contains("]==]")) throw new Exception("Unsupported Steam path");
        return Encoding.UTF8.GetBytes(File.ReadAllText(Path.Combine(here,"Loader.txt")).Replace("<LUA_PATH>",file));
    }
    static void Apply(bool remove) {
        string cfg=At(Config), lua=At(Script);
        string old=File.Exists(cfg)?File.ReadAllText(cfg):"";
        Regex entry=new Regex(@"(?im)^[ \t]*TeamReturn[ \t]*:[ \t]*[01][ \t]*(?:;[^\r\n]*)?(?=\r?$)");
        byte[] payload=Payload();
        if(remove) {
            if(File.Exists(lua) && !File.ReadAllBytes(lua).SequenceEqual(payload) && Hash(lua)!=Hash(Path.Combine(source,Script)))
                throw new Exception("脚本已修改，已保留 / Modified script preserved");
            if(entry.IsMatch(old)) Write(cfg,Encoding.UTF8.GetBytes(entry.Replace(old,"TeamReturn : 0")));
            if(File.Exists(lua)) File.Delete(lua);
            return;
        }
        string[] shared={@"dwmapi.dll",@"ue4ss\UE4SS.dll",@"ue4ss\Mods\shared\UEHelpers\UEHelpers.lua"};
        foreach(string f in shared) if(File.Exists(At(f)) && Hash(At(f))!=Hash(Path.Combine(source,f)))
            throw new Exception("检测到不同版本，已停止 / Conflicting file: "+f);
        foreach(string path in Directory.GetFiles(source,"*",SearchOption.AllDirectories)) {
            string rel=path.Substring(source.Length+1);
            if(rel==Config || rel==Script || File.Exists(At(rel))) continue;
            Write(At(rel),File.ReadAllBytes(path));
        }
        if(File.Exists(lua) && !File.ReadAllBytes(lua).SequenceEqual(payload))
            File.Copy(lua,lua+"."+Guid.NewGuid().ToString("N")+".bak");
        Write(lua,payload);
        string next=!File.Exists(cfg)?File.ReadAllText(Path.Combine(source,Config)):
            entry.IsMatch(old)?entry.Replace(old,"TeamReturn : 1"):old.TrimEnd('\r','\n')+"\r\nTeamReturn : 1\r\n";
        if(next!=old) Write(cfg,Encoding.UTF8.GetBytes(next));
        if(!File.ReadAllBytes(lua).SequenceEqual(payload) || !File.ReadAllText(cfg).Contains("TeamReturn : 1"))
            throw new Exception("安装校验失败 / Verification failed");
    }
    [STAThread] static int Main(string[] args) {
        bool remove=Path.GetFileName(Application.ExecutablePath).Equals("Uninstall.exe",StringComparison.OrdinalIgnoreCase);
        bool quiet=args.Length==1 && args[0]=="--quiet";
        try {
            root=Locate();
            if(Process.GetProcessesByName("ChainedTogether-Win64-Shipping").Length!=0)
                throw new Exception("请先退出游戏 / Close the game first");
            if(!quiet && MessageBox.Show((remove?"卸载 / Uninstall TeamReturn?":"安装或更新 / Install or update TeamReturn?")+"\n\n"+root,Title,MessageBoxButtons.YesNo)!=DialogResult.Yes) return 2;
            Apply(remove);
            if(!quiet) MessageBox.Show(remove?"已移除脚本，保留 UE4SS / Removed script, kept UE4SS":"安装成功 / Installed. Keybinds.exe 可改键 / Customize shortcuts",Title);
            return 0;
        } catch(Exception e) {
            if(!quiet) MessageBox.Show(e.Message,Title,MessageBoxButtons.OK,MessageBoxIcon.Error);
            return 1;
        }
    }
}
