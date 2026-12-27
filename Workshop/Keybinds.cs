using System;
using System.Drawing;
using System.IO;
using System.Linq;
using System.Windows.Forms;
using System.Collections.Generic;

class Keybinds : Form {
    static readonly string FileName = Path.Combine(Environment.GetEnvironmentVariable("LOCALAPPDATA"), "TeamReturn-Keys.ini");
    static readonly string[] Ids = "Save Return1 Return2 Return3 Return4 Return5 List Size Cursor".Split();
    static readonly string[] Defaults = "F5 F6 F7 F8 F9 F10 F1 F2 F3".Split();
    static readonly string[] Names = {
        "保存当前位置   Save position", "最新存点   Latest", "第 2 个   2nd newest",
        "第 3 个   3rd newest", "第 4 个   4th newest", "第 5 个   5th newest",
        "存点列表   Toggle list", "界面大小   Resize", "鼠标指针   Cursor"
    };
    readonly ComboBox[] boxes = new ComboBox[Ids.Length];
    readonly Button save = new Button { Text="保存  Save", Width=122, Height=36, Left=296, Top=438 };
    readonly Label status = new Label { Left=22, Top=394, Width=408, Height=42 };
    public Keybinds() {
        Text="TeamReturn  ·  快捷键 / Key bindings";
        Font=new Font("Microsoft YaHei UI",10);
        AutoScaleMode=AutoScaleMode.Dpi;
        FormBorderStyle=FormBorderStyle.FixedDialog;
        MaximizeBox=false;
        StartPosition=FormStartPosition.CenterScreen;
        ClientSize=new Size(440,494);
        var keys=new List<string>{"OFF"};
        for(int i=1;i<=10;i++) keys.Add("F"+i);
        for(int i=0;i<10;i++) keys.Add("NUM"+i);
        for(int i=0;i<10;i++) keys.Add(i.ToString());
        foreach(char c in "BCEFGHIJKLMNOPQRTUVXYZ") keys.Add(c.ToString());
        var values=(string[])Defaults.Clone();
        if(File.Exists(FileName)) foreach(string line in File.ReadLines(FileName)) {
            string[] pair=line.Split('=');
            int i=Array.IndexOf(Ids,pair[0].Trim());
            if(i>=0 && pair.Length==2 && keys.Contains(pair[1].Trim().ToUpperInvariant()))
                values[i]=pair[1].Trim().ToUpperInvariant();
        }
        for(int i=0;i<Ids.Length;i++) {
            int y=21+40*i;
            Controls.Add(new Label{Text=Names[i],Left=22,Top=y+3,Width=260,Height=29});
            var box=boxes[i]=new ComboBox{Left=296,Top=y,Width=122,DropDownStyle=ComboBoxStyle.DropDownList};
            box.Items.AddRange(keys.ToArray());
            box.SelectedItem=values[i];
            box.SelectedIndexChanged+=delegate { CheckKeys(); };
            Controls.Add(box);
        }
        var reset=new Button{Text="恢复默认  Reset",Left=22,Top=438,Width=160,Height=36};
        reset.Click+=delegate { for(int i=0;i<Ids.Length;i++) boxes[i].SelectedItem=Defaults[i]; };
        save.Click+=delegate {
            try {
                string temp=FileName+"."+Guid.NewGuid().ToString("N")+".tmp";
                try {
                    File.WriteAllLines(temp,Ids.Select((id,i)=>id+"="+boxes[i].Text));
                    if(File.Exists(FileName)) File.Replace(temp,FileName,null); else File.Move(temp,FileName);
                } finally { if(File.Exists(temp)) File.Delete(temp); }
                Close();
            } catch(Exception ex) { MessageBox.Show(ex.Message,Text); }
        };
        Controls.AddRange(new Control[]{reset,save,status});
        CheckKeys();
    }
    void CheckKeys() {
        var dup=boxes.Select(b=>b.Text).Where(k=>k!="OFF").GroupBy(k=>k).FirstOrDefault(g=>g.Count()>1);
        save.Enabled=dup==null;
        status.ForeColor=save.Enabled ? Color.DarkSlateGray : Color.Firebrick;
        status.Text=save.Enabled ? "OFF 禁用 · NUM 小键盘 · 保存后重启游戏\nOFF disables a key. Restart the game after saving."
            : "按键重复，请更换 / Duplicate key: "+dup.Key;
    }
    [STAThread] static void Main() {
        Application.EnableVisualStyles();
        try { Application.Run(new Keybinds()); }
        catch(Exception ex) { MessageBox.Show(ex.Message,"TeamReturn"); }
    }
}
