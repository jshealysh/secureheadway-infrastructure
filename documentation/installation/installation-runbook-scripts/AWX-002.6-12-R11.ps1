#requires -Version 5.1
#requires -RunAsAdministrator
<#
.SYNOPSIS
 Prepare Ubuntu Autoinstall configuration and a verified NoCloud seed ISO.
.DESCRIPTION
 AWX-002.6 through AWX-002.12. Run on the physical Windows Hyper-V host.
 Reads the accepted installation configuration without modifying it. Does not
 create a VM, VHDX, switch, or install software. Creates missing storage parent
 directories only after configuration confirmation. All generated files are local.
 Password input is interactive; never pass credentials as script arguments.
 A failed or interrupted run must not be treated as installation readiness.
.NOTES
 R11: select the same administrator-trusted Git distribution used for AWX-002.2/4/5; preserve R10 capacity checks, SSH and database configuration.
#>
[CmdletBinding()]
param([string]$ConfigurationPath, [string]$GitExecutablePath = '')
# Pre-installation readiness only; actual installer acceptance is AWX-003.
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$release = '24.04.5'
$isoName = "ubuntu-$release-live-server-amd64.iso"
# Digest from accepted AWX-002.5 authenticated release evidence. This revision
# deliberately supports only that release; changing releases requires review.
$expectedIso = '97F3D7FFB032C3EB3B23D2C8BE9CC76E60C2C1F2C0146BA5BA9FE01CAFAE0FD8'
$phase = 'AWX-002.6'; $status = 'FAIL'; $lock = $null; $stage = $null
$ready = $null; $committing = $false

# Reject reparse points in existing path components; do not follow redirected
# installation directories. Only local, drive-qualified paths are supported.
function Assert-LocalPath([string]$Path) {
    if ($Path -notmatch '^[A-Za-z]:\\' -or $Path.Substring(2).Contains(':')) { throw 'Use a local absolute drive path.' }
    $full = [IO.Path]::GetFullPath($Path)
    $cursor = $full
    while ($cursor) {
        if (Test-Path -LiteralPath $cursor) {
            $item = Get-Item -LiteralPath $cursor -Force
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Reparse points are not supported.' }
        }
        $parent = Split-Path -Path $cursor -Parent
        if ($parent -eq $cursor) { break }; $cursor = $parent
    }
    return $full
}


# Select the same administrator-trusted Git for Windows installation as AWX-002.2/4/5.
# The caller must use the same explicit path if one was selected. Unknown provenance stops before invocation.
function Resolve-PreparationGit([string]$GitExecutablePath) {
    # Collect conventional candidates without invoking Git.
    # Normalize standard cmd and bin entry points to the same installation.
    $roots = @($env:ProgramFiles, ${env:ProgramFiles(x86)}) | Where-Object { $_ }
    $paths = @($roots | ForEach-Object { Join-Path $_ 'Git\cmd\git.exe' })
    if ($env:LOCALAPPDATA) { $paths += Join-Path $env:LOCALAPPDATA 'Programs\Git\cmd\git.exe' }
    foreach ($key in @('HKLM:\SOFTWARE\GitForWindows','HKLM:\SOFTWARE\WOW6432Node\GitForWindows','HKCU:\SOFTWARE\GitForWindows','HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Git_is1','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Git_is1','HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Git_is1')) {
        if (Test-Path -LiteralPath $key) {
            $record = Get-ItemProperty -LiteralPath $key
            foreach ($name in @('InstallPath','InstallLocation')) {
                $property = $record.PSObject.Properties[$name]
                if ($null -ne $property -and $property.Value) {
                    $root = [Environment]::ExpandEnvironmentVariables(([string]$property.Value).Trim().Trim('"'))
                    if ($root -match '^[A-Za-z]:\\') { $paths += Join-Path $root 'cmd\git.exe' }
                }
            }
        }
    }
    foreach ($entry in ($env:PATH -split ';')) {
        $dir = [Environment]::ExpandEnvironmentVariables($entry.Trim().Trim('"'))
        if ($dir -match '^[A-Za-z]:\\') {
            $p = Join-Path $dir 'git.exe'
            if (Test-Path -LiteralPath $p -PathType Leaf) {
                if ((Split-Path $dir -Leaf) -eq 'bin') {
                    $alternate = Join-Path (Split-Path $dir -Parent) 'cmd\git.exe'
                    if (Test-Path -LiteralPath $alternate -PathType Leaf) { $p = $alternate }
                }
                $paths += $p
            }
        }
    }
    $candidates = @($paths | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | ForEach-Object { [IO.Path]::GetFullPath($_) } | Sort-Object -Unique)
    if ($GitExecutablePath) { $candidate = $GitExecutablePath }
    elseif ($candidates.Count -eq 0) {
        throw 'Git not found. Complete AWX-002.2 first.'
    } elseif ($candidates.Count -gt 1) {
        $candidates | Out-Host
        throw 'Multiple candidates: supply the intended cmd\git.exe path.'
    } else { $candidate = $candidates[0] }
    $candidate=Assert-LocalPath $candidate
    $file=Get-Item -LiteralPath $candidate -Force
    if($file -isnot [IO.FileInfo] -or $file.Name -ne 'git.exe' -or $file.Directory.Name -ne 'cmd'){throw 'Unsupported candidate layout.'}
    if((New-Object IO.DriveInfo($file.PSDrive.Root)).DriveType -ne [IO.DriveType]::Fixed){throw 'Fixed local drive required.'}
    $root=Assert-LocalPath $file.Directory.Parent.FullName
    $openssl=Assert-LocalPath (Join-Path $root 'usr\bin\openssl.exe')
    if(-not(Test-Path -LiteralPath $openssl -PathType Leaf)){throw 'Git-bundled OpenSSL not found; review AWX-002.2.'}
    # Do not launch an obsolete or ambiguous version; match the existing R02 static metadata gate.
    $metadata=[Diagnostics.FileVersionInfo]::GetVersionInfo($file.FullName)
    $versions=@()
    foreach($raw in @($metadata.ProductVersion,$metadata.FileVersion)){
        if($raw -and $raw.Trim() -match '^([0-9]+\.[0-9]+\.[0-9]+)(?:\.windows)?\.([0-9]+)$'){
            $versions += [version]($Matches[1]+'.'+$Matches[2])
        }
    }
    $versions=@($versions | Sort-Object -Unique)
    if($versions.Count -ne 1 -or $versions[0] -lt [version]'2.56.1.2'){throw 'Git version missing, inconsistent or below the prerequisite; review AWX-002.2.'}
    # Bind the native probe to this distribution; use no PATH-based Git resolution.
    $psi=New-Object Diagnostics.ProcessStartInfo
    $psi.FileName=$file.FullName; $psi.Arguments='--version'
    $psi.UseShellExecute=$false; $psi.CreateNoWindow=$true
    $psi.RedirectStandardOutput=$true; $psi.RedirectStandardError=$true; $psi.RedirectStandardInput=$true
    Set-PreparationGitProcessEnvironment $psi $root
    $process=[Diagnostics.Process]::Start($psi)
    try {
        $process.StandardInput.Close()
        $stdout=$process.StandardOutput.ReadToEndAsync(); $stderr=$process.StandardError.ReadToEndAsync()
        if(-not $process.WaitForExit(15000)){ $process.Kill(); throw 'Git version probe timed out.' }
        if(-not $stdout.Wait(5000) -or -not $stderr.Wait(5000)){throw 'Git version probe output timed out.'}
        $runtime=$stdout.Result.Trim()
        if($process.ExitCode -ne 0 -or $runtime -notmatch '^git version (\d+\.\d+\.\d+)\.windows\.(\d+)$'){throw 'Unexpected Git version.'}
        if([version]($Matches[1]+'.'+$Matches[2]) -ne $versions[0]){throw 'Git runtime version differs from static metadata.'}
    } finally { $process.Dispose() }
    Write-Host "Selected administrator-trusted Git: $($file.FullName)"
    Write-Host "Selected bundled OpenSSL: $openssl"
    return [pscustomobject]@{Root=$root; Git=$file.FullName; OpenSSL=$openssl}
}

# Restricted child PATH, consistent with the prior R02 readiness probes.
function Set-PreparationGitProcessEnvironment([Diagnostics.ProcessStartInfo]$Info,[string]$GitRoot) {
    $Info.WorkingDirectory=Split-Path $Info.FileName -Parent
    $Info.EnvironmentVariables['PATH']=((Join-Path $GitRoot 'usr\bin'),(Join-Path $GitRoot 'mingw64\bin'),(Join-Path $env:SystemRoot 'System32'),$env:SystemRoot) -join ';'
}

# Validate the private key ACL without modifying an existing customer's key.
function Assert-KeyPermissions([string]$Path) {
    $acl=Get-Acl -LiteralPath $Path
    $sid=[Security.Principal.WindowsIdentity]::GetCurrent().User.Value
    if($acl.GetOwner([Security.Principal.SecurityIdentifier]).Value -ne $sid){throw 'Private key must be owned by the current Windows account.'}
    foreach($rule in $acl.GetAccessRules($true,$true,[Security.Principal.SecurityIdentifier])){
        if($rule.AccessControlType -eq 'Allow' -and $rule.IdentityReference.Value -notin @($sid,'S-1-5-18','S-1-5-32-544')){throw 'Private key permissions are too broad. Select a protected key or generate a new one.'}
    }
}
# Native passphrase prompts remain in the console; only public output is captured.
function Confirm-KeyPair([string]$Public,[string]$Private) {
    $Public=Assert-LocalPath $Public; $Private=Assert-LocalPath $Private
    if($Public -notmatch '\.pub$' -or !(Test-Path -LiteralPath $Public -PathType Leaf) -or !(Test-Path -LiteralPath $Private -PathType Leaf)){throw 'Both public and private key files must exist.'}
    $key=(Get-Content -LiteralPath $Public -Raw).Trim()
    if($key -cnotmatch '^ssh-ed25519 [A-Za-z0-9+/]+={0,2}( [^\r\n]*)?$'){throw 'Select an Ed25519 public key.'}
    Assert-KeyPermissions $Private
    $kg=(Get-Command ssh-keygen.exe -CommandType Application).Source
    Write-Host 'Enter the private key passphrase if requested.'
    $saved=$ErrorActionPreference
    try{$ErrorActionPreference='Continue';$derived=@(& $kg -y -f $Private);$code=$LASTEXITCODE}finally{$ErrorActionPreference=$saved}
    if($code -ne 0 -or $derived.Count -ne 1 -or (($derived[0] -split ' ')[0..1] -join ' ') -cne (($key -split ' ')[0..1] -join ' ')){throw 'Private key could not be unlocked or does not match the public key.'}
    Write-Host 'PASS - Public key, private key permissions and key correspondence'
    return $key
}
function Select-KeyPublicFile([string]$Directory) {
    if($Host.Name -eq 'ConsoleHost' -and [Threading.Thread]::CurrentThread.ApartmentState -eq 'STA' -and ![Console]::IsInputRedirected){
        Add-Type -AssemblyName System.Windows.Forms
        $dialog=New-Object System.Windows.Forms.OpenFileDialog
        try{
            $dialog.Title='Select Ed25519 public key';$dialog.Filter='SSH public keys (*.pub)|*.pub';$dialog.InitialDirectory=$Directory
            $dialog.CheckFileExists=$true
            if($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK){return $dialog.FileName}
            return $null
        }finally{$dialog.Dispose()}
    }
    return (Ask 'Full path to SSH public key (.pub)')
}

# Read a value with an optional suggested default. Validation is performed by
# the caller before persistence. Q cancels without writing installation data.
function Ask([string]$Prompt,[string]$Default='') {
    $suffix = if ($Default) { " [$Default]" } else { '' }
    $v = Read-Host "$Prompt$suffix (Q to cancel)"
    if ($v -ceq 'Q') { throw 'Cancelled by customer.' }
    if ([string]::IsNullOrWhiteSpace($v)) { $v = $Default }
    while ([string]::IsNullOrWhiteSpace($v)) { Write-Warning 'A value is required.'; $v=Read-Host "$Prompt (Q to cancel)"; if($v -ceq 'Q'){throw 'Cancelled by customer.'} }
    return $v.Trim()
}
function Read-DirectoryWithBrowse {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Prompt,
        [string]$DefaultDirectory = '',
        [string]$DialogTitle = 'Select Installation Directory',
        [switch]$KeyboardOnly
    )
    # Use ordinary input when the native interactive console is unavailable.
    if ($KeyboardOnly -or $Host.Name -ne 'ConsoleHost' -or
        [Threading.Thread]::CurrentThread.ApartmentState -ne 'STA' -or
        [Console]::IsInputRedirected -or [Console]::IsOutputRedirected) {
        $answer = Read-Host "$Prompt [$DefaultDirectory] (type :cancel to cancel)"
        if ($answer -ceq ':cancel') { return $null }
        if ($answer -eq '') { return $DefaultDirectory }
        return $answer
    }
    if (-not ('SecureHeadway.DirectoryInputR06Candidate' -as [type])) {
        Add-Type -ReferencedAssemblies 'System.Windows.Forms.dll' -TypeDefinition @'
using System;
using System.IO;
using System.Text;
using System.ComponentModel;
using System.Runtime.InteropServices;
using System.Windows.Forms;
namespace SecureHeadway {
public static class DirectoryInputR06Candidate {
    // Native input record layout is identical on x86 and x64.
    [StructLayout(LayoutKind.Sequential)] struct Coord { public short X,Y; }
    [StructLayout(LayoutKind.Sequential)] struct Mouse {
        public Coord Position; public uint Buttons, Control, Flags;
    }
    [StructLayout(LayoutKind.Sequential)] struct Key {
        public int Down; public ushort Repeat, Code, Scan, Character; public uint Control;
    }
    [StructLayout(LayoutKind.Explicit, Size=20)] struct Record {
        [FieldOffset(0)] public ushort Type;
        [FieldOffset(4)] public Mouse Mouse;
        [FieldOffset(4)] public Key Key;
    }
    [DllImport("kernel32.dll", SetLastError=true)] static extern IntPtr GetStdHandle(int n);
    [DllImport("kernel32.dll", SetLastError=true)] static extern bool GetConsoleMode(IntPtr h,out uint m);
    [DllImport("kernel32.dll", SetLastError=true)] static extern bool SetConsoleMode(IntPtr h,uint m);
    [DllImport("kernel32.dll", EntryPoint="ReadConsoleInputW", SetLastError=true)] static extern bool ReadConsoleInput(IntPtr h,out Record r,uint n,out uint count);
    [DllImport("kernel32.dll")] static extern IntPtr GetConsoleWindow();
    static void Mode(IntPtr h,uint m) { if(!SetConsoleMode(h,m)) throw new Win32Exception(Marshal.GetLastWin32Error()); }
    public static bool Supported() {
        uint m; return GetConsoleMode(GetStdHandle(-10),out m) && GetConsoleWindow()!=IntPtr.Zero && Console.BufferWidth>=60;
    }
    // COM vtable methods must remain in their declared native order.
    [ComImport, Guid("DC1C5A9C-E88A-4DDE-A5A1-60F82A20AEF7")] class FileOpenDialog {}
    [ComImport, Guid("43826D1E-E718-42EE-BC55-A1E261C37BFE"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IShellItem {
        void BindToHandler(IntPtr p,ref Guid b,ref Guid i,out IntPtr v);
        void GetParent(out IShellItem p);
        void GetDisplayName(uint kind,out IntPtr name);
        void GetAttributes(uint mask,out uint a);
        void Compare(IShellItem item,uint hint,out int order);
    }
    [ComImport, Guid("42F85136-DB7E-439C-85F1-E4075D135FC8"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IFileDialog {
        [PreserveSig] int Show(IntPtr owner);
        void SetFileTypes(uint count,IntPtr filters);
        void SetFileTypeIndex(uint index); void GetFileTypeIndex(out uint index);
        void Advise(IntPtr events,out uint cookie); void Unadvise(uint cookie);
        void SetOptions(uint options); void GetOptions(out uint options);
        void SetDefaultFolder(IShellItem item); void SetFolder(IShellItem item);
        void GetFolder(out IShellItem item); void GetCurrentSelection(out IShellItem item);
        void SetFileName([MarshalAs(UnmanagedType.LPWStr)] string name);
        void GetFileName(out IntPtr name);
        void SetTitle([MarshalAs(UnmanagedType.LPWStr)] string title);
        void SetOkButtonLabel([MarshalAs(UnmanagedType.LPWStr)] string text);
        void SetFileNameLabel([MarshalAs(UnmanagedType.LPWStr)] string text);
        void GetResult(out IShellItem item);
    }
    [DllImport("shell32.dll", CharSet=CharSet.Unicode)] static extern int SHCreateItemFromParsingName(string path,IntPtr ctx,ref Guid iid,[MarshalAs(UnmanagedType.Interface)] out IShellItem item);
    // Browse from the nearest existing parent; never create a directory.
    static string ExistingParent(string path) {
        try {
            if(!String.IsNullOrWhiteSpace(path) && Path.IsPathRooted(path)) {
                string p=Path.GetFullPath(path);
                while(!String.IsNullOrEmpty(p)) {
                    if(Directory.Exists(p)) return p;
                    p=Path.GetDirectoryName(p);
                }
            }
        } catch(ArgumentException) {} catch(NotSupportedException) {} catch(IOException) {}
        return Environment.CurrentDirectory;
    }
    static string Browse(string path,string title) {
        IFileDialog d=null; IShellItem start=null, result=null; IntPtr name=IntPtr.Zero;
        try {
            d=(IFileDialog)new FileOpenDialog(); uint options; d.GetOptions(out options);
            d.SetOptions(options|0x20|0x40|0x800); // folders, filesystem, existing path
            d.SetTitle(title); d.SetOkButtonLabel("Select Folder");
            Guid iid=typeof(IShellItem).GUID;
            if(SHCreateItemFromParsingName(ExistingParent(path),IntPtr.Zero,ref iid,out start)>=0 && start!=null) d.SetFolder(start);
            int hr=d.Show(GetConsoleWindow()); // Only called after a link click.
            if(hr==unchecked((int)0x800704C7)) return null;
            Marshal.ThrowExceptionForHR(hr); d.GetResult(out result);
            result.GetDisplayName(0x80058000,out name);
            return Marshal.PtrToStringUni(name);
        } finally {
            if(name!=IntPtr.Zero) Marshal.FreeCoTaskMem(name);
            if(result!=null) Marshal.ReleaseComObject(result);
            if(start!=null) Marshal.ReleaseComObject(start);
            if(d!=null) Marshal.ReleaseComObject(d);
        }
    }
    // Horizontal viewport. Character-cell width assumes ordinary single-width text.
    static void Render(int row,int width,string value,int cursor,bool all,ConsoleColor fg,ConsoleColor bg) {
        int offset=Math.Max(0,cursor-width+1);
        string visible=value.Substring(offset,Math.Min(width,value.Length-offset));
        Console.SetCursorPosition(0,row);
        Console.ForegroundColor=all?bg:fg; Console.BackgroundColor=all?fg:bg;
        Console.Write(visible); Console.ForegroundColor=fg; Console.BackgroundColor=bg;
        Console.Write(new string(' ',width-visible.Length));
        Console.SetCursorPosition(cursor-offset,row);
    }
    static void ReplaceSelection(StringBuilder v,ref int cursor,ref bool all) {
        if(all) { v.Clear(); cursor=0; all=false; }
    }
    public static string Run(string prompt,string initial,string title) {
        IntPtr h=GetStdHandle(-10); uint original;
        if(!GetConsoleMode(h,out original)) throw new Win32Exception(Marshal.GetLastWin32Error());
        // Enable mouse/window events; disable Quick Edit, processed input and VT input.
        uint edit=(original|0x10u|0x80u|0x08u)&~(0x40u|0x01u|0x200u);
        ConsoleColor fg=Console.ForegroundColor,bg=Console.BackgroundColor;
        bool cursorVisible=Console.CursorVisible;
        int width=Console.BufferWidth, row=-1; bool all=false;
        StringBuilder v=new StringBuilder(initial??String.Empty); int cursor=v.Length;
        Mode(h,edit);
        try {
            Console.CursorVisible=true;
            Console.Write(prompt+": ");
            string link="[Select Folder]";
            if(Console.CursorLeft+link.Length>=width) Console.WriteLine();
            int start=Console.CursorLeft;
            Console.ForegroundColor=ConsoleColor.Cyan; Console.WriteLine(link); Console.ForegroundColor=fg;
            Console.WriteLine(); row=Console.CursorTop-1; int linkRow=row-1;
            Render(row,width-1,v.ToString(),cursor,all,fg,bg);
            while(true) {
                Record r; uint count;
                if(!ReadConsoleInput(h,out r,1,out count)) throw new Win32Exception(Marshal.GetLastWin32Error());
                if(count==0) continue;
                if(Console.BufferWidth!=width || row>=Console.BufferHeight) throw new InvalidOperationException("Console resized; retry the prompt.");
                if(r.Type==2) {
                    if(r.Mouse.Flags!=0 || (r.Mouse.Buttons&1)==0 || r.Mouse.Position.Y!=linkRow || r.Mouse.Position.X<start || r.Mouse.Position.X>=start+link.Length) continue;
                    string selected;
                    Mode(h,original);
                    try { selected=Browse(v.ToString(),title); } finally { Mode(h,edit); }
                    if(selected!=null) { v.Clear(); v.Append(selected); cursor=v.Length; all=false; }
                } else if(r.Type==1 && r.Key.Down!=0) {
                    Key k=r.Key; bool ctrl=(k.Control&12)!=0;
                    if(k.Code==27 || (ctrl && k.Code==67)) return null;
                    if(k.Code==13) return v.ToString();
                    if(ctrl && k.Code==65) all=true;
                    else if(ctrl && k.Code==86) {
                        string pasted=null;
                        try { pasted=Clipboard.GetText(); } catch(ExternalException) {}
                        if(!String.IsNullOrEmpty(pasted) && pasted.IndexOfAny(new char[]{'\r','\n','\t','\0'})<0) {
                            ReplaceSelection(v,ref cursor,ref all); v.Insert(cursor,pasted); cursor+=pasted.Length;
                        }
                    } else {
                        for(int i=0;i<Math.Max(1,(int)k.Repeat);i++) {
                            switch(k.Code) {
                                case 36: cursor=0; all=false; break;
                                case 35: cursor=v.Length; all=false; break;
                                case 37: cursor=all?0:Math.Max(0,cursor-1); all=false; break;
                                case 39: cursor=all?v.Length:Math.Min(v.Length,cursor+1); all=false; break;
                                case 8: if(all) ReplaceSelection(v,ref cursor,ref all); else if(cursor>0) { v.Remove(--cursor,1); } break;
                                case 46: if(all) ReplaceSelection(v,ref cursor,ref all); else if(cursor<v.Length) v.Remove(cursor,1); break;
                                default: char c=(char)k.Character; if(!Char.IsControl(c)) { ReplaceSelection(v,ref cursor,ref all); v.Insert(cursor++,c); } break;
                            }
                        }
                    }
                } else continue;
                if(Console.BufferWidth!=width || row>=Console.BufferHeight) throw new InvalidOperationException("Console resized; retry the prompt.");
                Render(row,width-1,v.ToString(),cursor,all,fg,bg);
            }
        } finally {
            // Restore input mode first, even if subsequent display cleanup fails.
            Mode(h,original);
            Console.ForegroundColor=fg; Console.BackgroundColor=bg; Console.CursorVisible=cursorVisible;
            if(row>=0 && row<Console.BufferHeight) { Console.SetCursorPosition(0,row); Console.WriteLine(); }
        }
    }
}}
'@
    }
    if (-not [SecureHeadway.DirectoryInputR06Candidate]::Supported()) {
        return (Read-DirectoryWithBrowse -Prompt $Prompt -DefaultDirectory $DefaultDirectory -KeyboardOnly)
    }
    return [SecureHeadway.DirectoryInputR06Candidate]::Run($Prompt,$DefaultDirectory,$DialogTitle)
}


# Collect a directory without changing the filesystem. Cancellation is fatal.
# Validate storage without creating or deleting any filesystem object.
function Assert-StorageTarget([string]$Path,[string]$Kind,[string[]]$Other=@()) {
    $path=Assert-LocalPath $Path
    $rootPath=[IO.Path]::GetPathRoot($path)
    if($path.TrimEnd('\') -ieq $rootPath.TrimEnd('\')){throw 'A drive root cannot be a destination.'}
    $drive=New-Object IO.DriveInfo($rootPath)
    if(-not $drive.IsReady -or $drive.DriveType -ne [IO.DriveType]::Fixed){throw 'Use a ready fixed local drive.'}
    # Reject ambiguous Windows path components, including trailing dots/spaces.
    foreach($part in $path.Substring(3).TrimEnd('\').Split('\')){
        if($part -match '[ .]$|^(CON|PRN|AUX|NUL|COM[1-9\u00B9\u00B2\u00B3]|LPT[1-9\u00B9\u00B2\u00B3])(?:\.|$)' -or $part.IndexOfAny([IO.Path]::GetInvalidFileNameChars()) -ge 0){throw 'Invalid destination path component.'}
    }
    $path=$path.TrimEnd('\')
    if($Kind -ne 'Disk' -and $path -match '(?i)\.(vhdx|vhd)$'){throw 'Enter a directory path only. Do not include a VHD or VHDX filename.'}
    if($Kind -eq 'Disk' -and $path -notmatch '\.vhdx$'){throw 'VHDX filename required.'}
    if(Test-Path -LiteralPath $path){
        if($Kind -eq 'Disk'){throw "Disk destination already exists: $path"}
        if(-not(Test-Path -LiteralPath $path -PathType Container)){throw "Not a directory: $path"}
        if($Kind -eq 'VM' -and @(Get-ChildItem -LiteralPath $path -Force -ErrorAction Stop).Count){throw "VM directory is not empty: $path"}
    }
    $cursor=Split-Path $path -Parent
    while($cursor){
        if((Test-Path -LiteralPath $cursor) -and -not(Test-Path -LiteralPath $cursor -PathType Container)){throw "Parent is not a directory: $cursor"}
        $next=Split-Path $cursor -Parent; if($next -eq $cursor){break}; $cursor=$next
    }
    # Shared disk parents are valid; destination ancestry is not.
    foreach($target in $Other){
        $t=$target.TrimEnd('\')
        if($path -ieq $t -or $path.StartsWith($t+'\',[StringComparison]::OrdinalIgnoreCase) -or ($Kind -ne 'Parent' -and $t.StartsWith($path+'\',[StringComparison]::OrdinalIgnoreCase))){throw "Storage destination overlaps: $target"}
    }
    return $path
}
function Assert-StorageSet([string]$VMDirectory,[string]$OSDisk,[string]$DBDisk){
    $null=Assert-StorageTarget $VMDirectory VM @($OSDisk,$DBDisk)
    $null=Assert-StorageTarget $OSDisk Disk @($VMDirectory,$DBDisk)
    $null=Assert-StorageTarget $DBDisk Disk @($VMDirectory,$OSDisk)
    # Reject overlap with registered VM configuration locations and attached disks.
    foreach($registered in @(Get-VM -ErrorAction Stop)){
        foreach($used in @($registered.Path)+@(Get-VMHardDiskDrive -VM $registered | ForEach-Object {$_.Path})){
            if(-not $used){continue}
            $u=$used.TrimEnd('\')
            foreach($candidate in @($VMDirectory,$OSDisk,$DBDisk)){
                $c=$candidate.TrimEnd('\')
                if($c -ieq $u -or $c.StartsWith($u+'\',[StringComparison]::OrdinalIgnoreCase) -or $u.StartsWith($c+'\',[StringComparison]::OrdinalIgnoreCase)){throw "Destination overlaps registered VM storage: $used"}
            }
        }
    }
}

function Ask-StorageDirectory([string]$Prompt,[string]$DefaultDirectory,[string]$Kind="Parent",[string[]]$Other=@()) {
    # A saved disk-like directory is not an acceptable default.
    while($DefaultDirectory -match '(?i)\.(vhdx|vhd)[ .]*[\\/]*$') {
        $DefaultDirectory=[IO.Path]::GetDirectoryName($DefaultDirectory.TrimEnd([char[]]'\/'))
    }
    while($true) {
        $answer=Read-DirectoryWithBrowse -Prompt $Prompt -DefaultDirectory $DefaultDirectory -DialogTitle "Select $Prompt"
        if($null -eq $answer -or $answer -ceq 'Q'){throw 'Cancelled by customer.'}
        try {
            $path=Assert-LocalPath $answer.Trim()
            if($path -match '(?i)\.(vhdx|vhd)[ .]*[\\/]*$') {
                throw 'Enter a directory path only. Do not include a VHD or VHDX filename.'
            }
            return (Assert-StorageTarget $path $Kind $Other)
        }
        catch { Write-Warning $_.Exception.Message }
    }
}
# Accept a leaf filename only; retain the original full-path validation later.
function Ask-VhdxPath([string]$Label,[string]$DefaultPath,[string[]]$Other=@()) {
    $DefaultPath=Assert-LocalPath $DefaultPath
    Write-Host 'Enter the directory only. The VHDX filename will be requested separately.'
    $directory=Ask-StorageDirectory "$Label directory" ([IO.Path]::GetDirectoryName($DefaultPath)) Parent $Other
    $defaultName=[IO.Path]::GetFileName($DefaultPath)
    while($true) {
        $name=Ask "$Label filename" $defaultName
        if($name.IndexOfAny([IO.Path]::GetInvalidFileNameChars()) -ge 0 -or
           $name -notmatch '\.vhdx$' -or $name -match '^(CON|PRN|AUX|NUL|COM[1-9\u00B9\u00B2\u00B3]|LPT[1-9\u00B9\u00B2\u00B3])(?:\.|$)' -or
           $name -match '^\s|[ .]$' -or $name.Length -gt 255 -or $name.Length -le 5) {
            Write-Warning 'Enter a valid VHDX filename only, including .vhdx.'; continue
        }
        try { return (Assert-StorageTarget (Join-Path $directory $name) Disk $Other) }
        catch { Write-Warning $_.Exception.Message }
    }
}

function Ask-Int([string]$Prompt,$Default,[int]$Min,[int]$Max) {
    if($Min -gt $Max){throw "No eligible value for ${Prompt}: required range $Min to $Max is empty."}
    # A saved/default suggestion outside today's valid range must not be reused or clamped.
    $suggestion=''; $n=0
    if([int]::TryParse([string]$Default,[ref]$n) -and $n -ge $Min -and $n -le $Max){$suggestion=[string]$n}
    else{Write-Warning "Saved or recommended value for ${Prompt} is invalid or unavailable; enter a whole number from $Min to $Max."}
    while($true){$n=0; $v=Ask $Prompt $suggestion
        if([int]::TryParse($v,[ref]$n) -and $n -ge $Min -and $n -le $Max){return $n}
        Write-Warning "Enter a whole number from $Min to $Max."
    }
}
function Ask-Choice([string]$Prompt,[string]$Default,[string[]]$Choices) {
    while($true){$v=Ask $Prompt $Default; if($v -in $Choices){return $v}; Write-Warning ("Choose: "+($Choices -join ', '))}
}
function Read-Json([string]$Path) {
    $null=Assert-LocalPath $Path
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { throw 'Required JSON file missing.' }
    return (Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json)
}
function Write-Utf8([string]$Path,[string]$Value) {
    [IO.File]::WriteAllText($Path,$Value,(New-Object Text.UTF8Encoding($false)))
}
function Hash([string]$Path) { return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash }
function Pass([string]$Message) { Write-Host "${phase}: PASS - $Message" }
# Restrict new sensitive files through inheritance from a private directory.
# Administrators and SYSTEM retain access; this is not encryption.
function Protect-Directory([string]$Path) {
    $acl=New-Object Security.AccessControl.DirectorySecurity
    $acl.SetAccessRuleProtection($true,$false)
    foreach ($sid in @([Security.Principal.WindowsIdentity]::GetCurrent().User.Value,'S-1-5-18','S-1-5-32-544') | Select-Object -Unique) {
        $identity=New-Object Security.Principal.SecurityIdentifier($sid)
        $rule=New-Object Security.AccessControl.FileSystemAccessRule($identity,'FullControl','ContainerInherit,ObjectInherit','None','Allow')
        $acl.AddAccessRule($rule)
    }
    Set-Acl -LiteralPath $Path -AclObject $acl
}
# Strict dotted-decimal IPv4 parser; reject abbreviated and noncanonical forms.
function IPv4([string]$Value) {
    if ($Value -notmatch '^(0|[1-9][0-9]{0,2})(\.(0|[1-9][0-9]{0,2})){3}$') { throw 'Invalid IPv4 address.' }
    $ip=[Net.IPAddress]::Parse($Value)
    if ($ip.AddressFamily -ne [Net.Sockets.AddressFamily]::InterNetwork) { throw 'IPv4 required.' }
    return $ip
}
function IPNumber([string]$Value) {
    $b=(IPv4 $Value).GetAddressBytes(); [array]::Reverse($b); return [uint64][BitConverter]::ToUInt32($b,0)
}
# Generate SHA-512 crypt using the trusted Git-bundled OpenSSL. Redirect stdin
# rather than exposing the password in the command line. Managed strings cannot
# be guaranteed erased; keep their lifetime short and clear unmanaged buffers.
function New-PasswordHash([string]$OpenSSL,[string]$GitRoot) {
    # Retry input errors without exposing the password or restarting preparation.
    while($true){
    $a=Read-Host 'Linux account password (Ctrl+C to cancel)' -AsSecureString
    $b=Read-Host 'Confirm Linux account password' -AsSecureString
    $pa=[IntPtr]::Zero; $pb=[IntPtr]::Zero; $plain=$null; $confirm=$null; $proc=$null
    try {
        $pa=[Runtime.InteropServices.Marshal]::SecureStringToBSTR($a)
        $pb=[Runtime.InteropServices.Marshal]::SecureStringToBSTR($b)
        $plain=[Runtime.InteropServices.Marshal]::PtrToStringBSTR($pa)
        $confirm=[Runtime.InteropServices.Marshal]::PtrToStringBSTR($pb)
        if ([string]::IsNullOrEmpty($plain)) { Write-Warning 'Password cannot be empty.'; continue }
        if ($plain -cne $confirm) { Write-Warning 'Passwords do not match. Try again.'; continue }
        # ASCII is retained for this Windows OpenSSL stdin transport; no arbitrary minimum.
        if ($plain -match '[^\x20-\x7E]') { Write-Warning 'Use printable ASCII characters for this hashing transport.'; continue }
        if ($plain.Length -gt 256) { Write-Warning 'Use at most 256 characters to avoid OpenSSL input truncation.'; continue }
        $psi=New-Object Diagnostics.ProcessStartInfo
        $psi.FileName=$OpenSSL; $psi.Arguments='passwd -6 -stdin'; $psi.UseShellExecute=$false
        $psi.RedirectStandardInput=$true; $psi.RedirectStandardOutput=$true; $psi.RedirectStandardError=$true; $psi.CreateNoWindow=$true
        Set-PreparationGitProcessEnvironment $psi $GitRoot
        $proc=[Diagnostics.Process]::Start($psi)
        $proc.StandardInput.NewLine = "`n"; $proc.StandardInput.WriteLine($plain); $proc.StandardInput.Close()
        $out=$proc.StandardOutput.ReadToEnd().Trim(); $null=$proc.StandardError.ReadToEnd(); $proc.WaitForExit()
        if ($proc.ExitCode -ne 0 -or $out -cnotmatch '^\$6\$[./0-9A-Za-z]{1,16}\$[./0-9A-Za-z]{86}$') { throw 'OpenSSL password hashing failed.' }
        # Recompute the hash with its original salt, using protected stdin.
        $salt=$out.Split('$')[2]
        $proc.Dispose(); $psi.Arguments="passwd -6 -salt $salt -stdin"
        $proc=[Diagnostics.Process]::Start($psi)
        $proc.StandardInput.NewLine = "`n"; $proc.StandardInput.WriteLine($plain); $proc.StandardInput.Close()
        $check=$proc.StandardOutput.ReadToEnd().Trim(); $null=$proc.StandardError.ReadToEnd(); $proc.WaitForExit()
        if($proc.ExitCode -ne 0 -or $check -cne $out){throw 'Password hash recomputation failed.'}
        return $out
    } finally {
        if ($pa -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pa) }
        if ($pb -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($pb) }
        $plain=$null; $confirm=$null; $a.Dispose(); $b.Dispose(); if ($proc) { $proc.Dispose() }
    }
    }
}
# IMAPI returns a COM IStream, not a PowerShell byte array. Copy the stream
# using a small .NET helper; no external ISO authoring program is needed.
function New-SeedIso([string]$Source,[string]$Destination) {
    if (-not ('SecureHeadway.IsoWriter' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.IO;
using System.Runtime.InteropServices;
using System.Runtime.InteropServices.ComTypes;
namespace SecureHeadway {
 public static class IsoWriter {
  public static void Save(object source, string path) {
   IStream stream=(IStream)source;
   IntPtr count=Marshal.AllocHGlobal(4);
   try { using(FileStream file=new FileStream(path,FileMode.CreateNew,FileAccess.Write,FileShare.None)) {
    byte[] buffer=new byte[65536];
    while(true) { Marshal.WriteInt32(count,0); stream.Read(buffer,buffer.Length,count);
     int n=Marshal.ReadInt32(count); if(n==0) break;
     if(n<0 || n>buffer.Length) throw new IOException("Invalid stream length");
     file.Write(buffer,0,n);
    } file.Flush(true);
   }} finally { Marshal.FreeHGlobal(count); }
  }
 }
}
'@
    }
    $image=$null; $root=$null; $result=$null; $stream=$null
    try {
        $image=New-Object -ComObject IMAPI2FS.MsftFileSystemImage
        $image.FileSystemsToCreate=3 # ISO9660 (1) + Joliet (2)
        $image.VolumeName='CIDATA'; $root=$image.Root
        $root.AddTree($Source,$false); $result=$image.CreateResultImage(); $stream=$result.ImageStream
        [SecureHeadway.IsoWriter]::Save($stream,$Destination)
    } finally {
        foreach ($obj in @($stream,$result,$root,$image)) { if ($null -ne $obj -and [Runtime.InteropServices.Marshal]::IsComObject($obj)) { $null=[Runtime.InteropServices.Marshal]::ReleaseComObject($obj) } }
    }
}
# Independently mount and compare actual root file names and SHA-256 digests.
function Test-SeedIso([string]$Path,[string]$Source) {
    $disk=Mount-DiskImage -ImagePath $Path -Access ReadOnly -PassThru
    try {
        $vol=@($disk | Get-Volume); if ($vol.Count -ne 1 -or $vol[0].FileSystemLabel -ine 'CIDATA' -or -not $vol[0].DriveLetter) { throw 'Seed volume label or mount invalid.' }
        $rootPath="$($vol[0].DriveLetter):\"
        $items=@(Get-ChildItem -LiteralPath $rootPath -Force)
        if ($items.Count -ne 2 -or @($items | Where-Object {$_.PSIsContainer}).Count -ne 0) { throw 'Unexpected seed root contents.' }
        foreach ($name in @('user-data','meta-data')) {
            if ($name -cnotin @($items.Name) -or (Hash (Join-Path $rootPath $name)) -cne (Hash (Join-Path $Source $name))) { throw 'Seed file name or digest mismatch.' }
        }
    } finally { Dismount-DiskImage -ImagePath $Path | Out-Null }
}

Write-Host '=== BEGIN AWX-002.6-12 R11 ==='
try {
    if ($PSVersionTable.PSEdition -ne 'Desktop' -or $PSVersionTable.PSVersion.Major -ne 5 -or $PSVersionTable.PSVersion.Minor -ne 1 -or -not [Environment]::Is64BitProcess) { throw 'Use elevated Windows PowerShell 5.1 x64.' }
    Import-Module Hyper-V
    $p=[Environment]::GetEnvironmentVariable('SECUREHEADWAY_INSTALLATION_CONFIG','Process')
    $u=[Environment]::GetEnvironmentVariable('SECUREHEADWAY_INSTALLATION_CONFIG','User')
    if (-not $ConfigurationPath) { if ($p -and $u -and $p -ine $u) { throw 'Conflicting configuration pointers; supply -ConfigurationPath explicitly.' }; $ConfigurationPath=if($p){$p}else{$u} }
    if (-not $ConfigurationPath) { $ConfigurationPath=Ask 'Full path to InstallationConfiguration.json' }
    $ConfigurationPath=Assert-LocalPath $ConfigurationPath; $base=Read-Json $ConfigurationPath
    if ($base.SchemaVersion -cne '1.0' -or $base.UbuntuVersion -cne $release -or $base.VMName -cnotmatch '^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$' -or $base.VMName -match '^(con|prn|aux|nul|com[1-9]|lpt[1-9])$') { throw 'Invalid existing installation configuration.' }
    $root=Assert-LocalPath $base.InstallationRoot; $vm=$base.VMName
    $vmRoot=Join-Path $root "VirtualMachines\$vm"
    if ($ConfigurationPath -ine (Join-Path $vmRoot 'Configuration\InstallationConfiguration.json')) { throw 'Configuration path does not match installation identity.' }
    $configDir=Join-Path $vmRoot 'Configuration'; $seedDir=Join-Path $vmRoot 'Seed'; $verifyDir=Join-Path $vmRoot 'Verification'
    foreach ($dir in @($configDir,$seedDir,$verifyDir,(Join-Path $vmRoot 'Logs'))) { $null=Assert-LocalPath $dir; if (-not (Test-Path -LiteralPath $dir -PathType Container)) { throw 'Run AWX-002.3 first.' } }
    $lockPath=Join-Path $configDir '.prepare.lock'; $null=Assert-LocalPath $lockPath
    $lock=[IO.File]::Open($lockPath,[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
    $original=Join-Path $root "Ubuntu\$release\Original\$isoName"; $null=Assert-LocalPath $original
    $evidence=Read-Json (Join-Path $root "Ubuntu\$release\Verification\UbuntuISOVerification.json")
    if ($evidence.ExpectedISOSHA256 -cne $expectedIso -or $evidence.ActualISOSHA256 -cne $expectedIso -or (Hash $original) -cne $expectedIso) { throw 'Original ISO verification failed; return to AWX-002.5.' }
    if (Get-VM -Name $vm -ErrorAction SilentlyContinue) { throw 'VM already exists; this procedure prepares a new VM only.' }
    $hostInfo=Get-VMHost; $os=Get-CimInstance Win32_OperatingSystem; $cpu=(Get-CimInstance Win32_ComputerSystem).NumberOfLogicalProcessors
    $freeGiB=[math]::Floor($os.FreePhysicalMemory/1MB)
    Write-Host "Host logical processors: $cpu; available RAM: $freeGiB GiB"
    $configPath=Join-Path $configDir 'VMConfiguration.json'; $ready=Join-Path $verifyDir 'InstallationReadinessVerification.json'
    $seedName="seed-$vm.iso"; $finalIso=Join-Path $seedDir $seedName
    foreach($f in @($configPath,$ready,$finalIso,(Join-Path $seedDir 'user-data'),(Join-Path $seedDir 'meta-data'))) { $null=Assert-LocalPath $f }
    # Repeated runs display existing configuration as suggested defaults.
    $old=$null; if(Test-Path -LiteralPath $configPath){$old=Read-Json $configPath; if($old.VMName -cne $vm){throw 'Existing VM configuration identity mismatch.'}}
    function Default($Section,$Key,$Fallback) { if($old -and $old.PSObject.Properties[$Section] -and $old.$Section.PSObject.Properties[$Key]) { return $old.$Section.$Key }; return $Fallback }
    # Four CPUs and 8 GiB of observed guest memory are required by the existing AWX-008 baseline.
    # Eight GiB assigned is only a necessary input floor, not a guarantee of guest-visible memory.
    if($cpu -lt 4 -or $freeGiB -lt 9){throw "Insufficient current host capacity: observed $cpu logical processors and $freeGiB GiB available RAM; need at least 4 and 9 respectively (including minimum reserve)."}
    $selectedGit=Resolve-PreparationGit $GitExecutablePath
    $processors=Ask-Int 'Virtual processors' (Default VirtualMachine ProcessorCount 4) 4 $cpu
    $memory=Ask-Int 'Startup RAM GiB' (Default VirtualMachine StartupMemoryGiB 12) 8 ($freeGiB-1)
    if($memory -eq 8){Write-Warning '8 GiB startup RAM may not supply 8 GiB guest-visible memory. 12 GiB is recommended; AWX-003V will verify the actual guest value.'}
    $reserve=Ask-Int 'Additional host RAM reserve GiB' (Default VirtualMachine HostReserveGiB 8) 1 ($freeGiB-$memory)
    if($memory+$reserve -gt $freeGiB){throw 'Insufficient available RAM including reserve.'}
    $vmDir=Ask-StorageDirectory 'VM configuration directory' (Default VirtualMachine ConfigurationDirectory (Join-Path $hostInfo.VirtualMachinePath $vm)) VM
    $osDisk=Ask-VhdxPath 'OS VHDX' (Default Storage OSDiskPath (Join-Path $hostInfo.VirtualHardDiskPath "$vm-os.vhdx")) @($vmDir)
    # Prefer a valid saved database directory; otherwise share the OS directory.
    $dbDefault=Join-Path (Split-Path $osDisk -Parent) "$vm-db.vhdx"
    $savedDB=Default Storage DatabaseDiskPath ''
    if($savedDB){
        try { $null=Assert-StorageTarget (Split-Path $savedDB -Parent) Parent @($vmDir,$osDisk); $dbDefault=$savedDB }
        catch { Write-Host 'Saved database directory is unsuitable; using the OS directory as default.' }
    }
    $dbDisk=Ask-VhdxPath 'Database VHDX' $dbDefault @($vmDir,$osDisk)
    $osSize=Ask-Int 'OS disk GiB' (Default Storage OSDiskCapacityGiB 80) 25 65536
    $dbSize=Ask-Int 'Database disk GiB' (Default Storage DatabaseDiskCapacityGiB 40) 10 65536
    if($osDisk -ieq $dbDisk -or $osDisk -notmatch '\.vhdx$' -or $dbDisk -notmatch '\.vhdx$'){throw 'Distinct VHDX paths required.'}
    # Validate all destinations without creating anything during input collection.
    # A missing parent is permitted; an existing file or redirected ancestor is not.
    Assert-StorageSet $vmDir $osDisk $dbDisk
    $destinations=@($vmDir,$osDisk,$dbDisk)
    $parents=@()
    foreach($f in $destinations){
        $null=Assert-LocalPath $f
        $driveRoot=[IO.Path]::GetPathRoot($f)
        $di=New-Object IO.DriveInfo($driveRoot)
        if(-not $di.IsReady -or $di.DriveType -ne [IO.DriveType]::Fixed){throw "Destination must be on a ready fixed local drive: $f"}
        # Destination type and emptiness already checked by Assert-StorageSet.
        $parent=Split-Path -Path $f -Parent
        if(-not $parent){throw "Destination parent is invalid: $f"}
        $cursor=$parent
        while($cursor){
            if((Test-Path -LiteralPath $cursor) -and -not (Test-Path -LiteralPath $cursor -PathType Container)){throw "Parent component is not a directory: $cursor"}
            $next=Split-Path -Path $cursor -Parent
            if($next -eq $cursor){break}; $cursor=$next
        }
        # Never create a directory at or beneath any proposed VM/disk target.
        foreach($target in $destinations){
            if($parent -ieq $target -or $parent.StartsWith($target.TrimEnd('\')+'\',[StringComparison]::OrdinalIgnoreCase)){throw "Storage parent overlaps a proposed destination: $parent"}
        }
        if($parent -notin $parents){$parents+= $parent}
    }
    # Budget full disk capacities, even though VHDX files will expand dynamically.
    $budget=@{}; foreach($entry in @(@($osDisk,$osSize),@($dbDisk,$dbSize),@($vmDir,10))){$drive=[IO.Path]::GetPathRoot($entry[0]); if(-not $budget.ContainsKey($drive)){$budget[$drive]=0}; $budget[$drive]+=$entry[1]}
    foreach($drive in $budget.Keys){$di=New-Object IO.DriveInfo($drive); if($di.AvailableFreeSpace -lt (($budget[$drive]+10)*1GB)){throw 'Insufficient disk capacity including reserve.'}}
    $switches=@(Get-VMSwitch -SwitchType External); if(-not $switches.Count){throw 'No external switch available.'}; $switches | Select-Object Name,NetAdapterInterfaceDescription | Format-Table | Out-Host
    $switch=Ask 'External switch name' (Default Network VirtualSwitchName $(if($switches.Count -eq 1){$switches[0].Name}else{''}))
    while($switch -notin @($switches.Name)){Write-Warning 'Select an existing external switch.'; $switch=Ask 'External switch name'}
    # Candidate locally administered unicast MAC; network-wide uniqueness must
    # be confirmed by the customer, including offline devices and reservations.
    $bytes=New-Object byte[] 6; $rng=[Security.Cryptography.RandomNumberGenerator]::Create(); try{$rng.GetBytes($bytes)}finally{$rng.Dispose()}; $bytes[0]=2
    $candidate=([BitConverter]::ToString($bytes)).Replace('-','')
    $mac=(Ask 'Static MAC (12 hex digits)' (Default Network MacAddress $candidate)).Replace(':','').Replace('-','').ToUpperInvariant()
    if($mac -notmatch '^[0-9A-F]{12}$' -or ([Convert]::ToInt32($mac.Substring(0,2),16) -band 3) -ne 2){throw 'Use a locally administered unicast MAC.'}
    if($mac -in @(Get-VM | Get-VMNetworkAdapter | ForEach-Object {$_.MacAddress})){throw 'MAC already assigned locally.'}
    $macNum=[Convert]::ToUInt64($mac,16); if($macNum -ge [Convert]::ToUInt64($hostInfo.MacAddressMinimum,16) -and $macNum -le [Convert]::ToUInt64($hostInfo.MacAddressMaximum,16)){throw 'MAC overlaps Hyper-V dynamic pool.'}
    $net=Get-NetIPConfiguration -InterfaceAlias "vEthernet ($switch)" -ErrorAction SilentlyContinue
    $hostIP=@($net | ForEach-Object {$_.IPv4Address} | Where-Object {$_})
    $hostGW=@($net | ForEach-Object {$_.IPv4DefaultGateway} | Where-Object {$_})
    $hostDNS=@($net | ForEach-Object {Get-DnsClientServerAddress -InterfaceIndex $_.InterfaceIndex -AddressFamily IPv4} | ForEach-Object {$_.ServerAddresses} | Where-Object {$_})
    $prefixDefault=if($hostIP.Count -eq 1){$hostIP[0].PrefixLength}else{24}
    $gatewayDefault=if($hostGW.Count -eq 1){$hostGW[0].NextHop}else{''}
    Write-Host "Selected switch: $switch; host IPv4: $(@($hostIP | ForEach-Object {$_.IPAddress}) -join ', '); gateway: $gatewayDefault; DNS: $($hostDNS -join ', ')"
    $mode=Ask-Choice 'IPv4 mode (Static/DHCP)' (Default Network Mode 'Static') @('Static','DHCP')
    $ip=$null;$prefix=$null;$gateway=$null;$dns=@()
    if($mode -eq 'Static'){
        Write-Host 'Enter an unused guest IPv4 address on the intended LAN.'
        while($true){$ip=Ask 'Guest IPv4 address' (Default Network IPv4Address ''); try{$n=IPNumber $ip; break}catch{Write-Warning 'Invalid IPv4 address. Try again.'}}
        $prefix=Ask-Int 'Subnet prefix length' (Default Network PrefixLength $prefixDefault) 1 30
        while($true){$gateway=Ask 'IPv4 gateway' (Default Network Gateway $gatewayDefault); try{$g=IPNumber $gateway; break}catch{Write-Warning 'Invalid IPv4 gateway. Try again.'}}
        $block=[uint64][math]::Pow(2,32-$prefix); $network=$n-($n%$block)
        if($n -eq $network -or $n -eq ($network+$block-1) -or $g -le $network -or $g -ge ($network+$block-1) -or $n -eq $g){throw 'Invalid guest address or gateway for subnet.'}
        if($ip -in @(Get-NetIPAddress -AddressFamily IPv4 | ForEach-Object {$_.IPAddress})){throw 'Guest IP matches a host IP.'}
        while($true){$dns=@((Ask 'DNS IPv4 addresses, comma separated' ((Default Network DnsServers $hostDNS) -join ',')) -split ',' | ForEach-Object {$_.Trim()}); try{foreach($d in $dns){$null=IPv4 $d}; break}catch{Write-Warning 'Enter valid comma-separated IPv4 DNS addresses.'}}
        if(Test-Connection -ComputerName $ip -Count 1 -Quiet -ErrorAction SilentlyContinue){throw 'Candidate IP responds to ping.'}
        if(@(Get-NetNeighbor -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object {$_.IPAddress -eq $ip -and $_.State -in @('Reachable','Stale','Delay','Probe','Permanent')}).Count){throw 'Candidate IP appears in neighbor inventory.'}
    }
    if((Ask-Choice 'Confirm intended LAN, untagged switch access, MAC/IP inventory and DHCP reservations/exclusions (Y/N)' 'N' @('Y','N')) -ine 'Y'){throw 'Network confirmation required.'}
    while($true){
    $hostname=Ask 'Ubuntu hostname' (Default Ubuntu Hostname $vm); $username=Ask 'Linux installation username' (Default Ubuntu Username '')
    if($hostname -cnotmatch '^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$' -or $username -cnotmatch '^[a-z_][a-z0-9_-]{0,30}$' -or $username -in @('root','ubuntu','daemon','nobody','bin','sys','adm','sync','shutdown','halt','mail','www-data','postgres')){Write-Warning 'Invalid or reserved Linux identity. Try again.'; continue}; break
    }
    while($true){
    $locale=Ask 'Ubuntu locale' (Default Ubuntu Locale 'en_US.UTF-8'); $keyboard=Ask 'Keyboard layout' (Default Ubuntu KeyboardLayout 'us'); $tz=Ask 'IANA time zone' (Default Ubuntu TimeZone 'Etc/UTC')
    # Syntax checks only; supported locale, keyboard and time zone catalogs
    # must be verified against the target installer before release.
    if($locale -cnotmatch '^[a-z]{2,3}_[A-Z]{2}\.UTF-8$' -or $keyboard -cnotmatch '^[a-z]{2,3}$' -or $tz -cnotmatch '^[A-Za-z0-9_+/-]+$'){Write-Warning 'Invalid regional setting syntax. Try again.'; continue}; break
    }
    Write-Host 'SSH Key uses an Ed25519 key pair; Password uses the Linux account password.'
    $ssh=Ask-Choice 'SSH authentication (Key/Password)' (Default SSH Mode 'Key') @('Key','Password')
    $keys=@();$privateKeyPath=$null
    if($ssh -eq 'Key'){
        $keyDir=Assert-LocalPath (Join-Path $env:USERPROFILE '.ssh')
        $suggested=Join-Path $keyDir $vm
        $null=Get-Command ssh-keygen.exe -CommandType Application
        $null=Get-Command ssh.exe -CommandType Application
        while($true){
            $choice=Ask-Choice 'SSH key setup (Generate/Existing)' $(if(Test-Path -LiteralPath ($suggested+'.pub')){'Existing'}else{'Generate'}) @('Generate','Existing')
            try{
                if($choice -eq 'Generate'){
                    $keyName=Ask 'New SSH key filename' $vm
                    if($keyName -cnotmatch '^[A-Za-z0-9][A-Za-z0-9._-]{0,63}$' -or $keyName -match '\.pub$'){throw 'Use a simple filename without .pub.'}
                    $privateKeyPath=Assert-LocalPath (Join-Path $keyDir $keyName)
                    $pub=$privateKeyPath+'.pub'
                    if((Test-Path -LiteralPath $privateKeyPath) -or (Test-Path -LiteralPath $pub)){throw 'Key already exists. Choose Existing or a different name.'}
                    Write-Host "New key location: $privateKeyPath"
                    if((Ask-Choice 'Authorize creation of local SSH key pair (Y/N)' 'N' @('Y','N')) -ne 'Y'){continue}
                    if(!(Test-Path -LiteralPath $keyDir)){
                        $null=[IO.Directory]::CreateDirectory($keyDir)
                        Protect-Directory $keyDir
                    }
                    $null=Assert-LocalPath $keyDir
                    $kg=(Get-Command ssh-keygen.exe -CommandType Application).Source
                    Write-Host 'Use a strong passphrase at the native prompts (recommended). Never share it.'
                    $saved=$ErrorActionPreference
                    try{$ErrorActionPreference='Continue';& $kg -t ed25519 -f $privateKeyPath -C $vm;$code=$LASTEXITCODE}finally{$ErrorActionPreference=$saved}
                    if($code -ne 0){throw 'Key generation failed. Existing or partial files are preserved.'}
                }else{
                    $pub=Select-KeyPublicFile $keyDir
                    if(!$pub){continue}
                    $pub=Assert-LocalPath $pub
                    if($pub -notmatch '\.pub$'){throw 'Select a .pub file.'}
                    $privateKeyPath=$pub.Substring(0,$pub.Length-4)
                    if(!(Test-Path -LiteralPath $privateKeyPath -PathType Leaf)){$privateKeyPath=Assert-LocalPath (Ask 'Full path to matching private key')}
                }
                $keys=@(Confirm-KeyPair $pub $privateKeyPath)
                break
            }catch{
                if($_.Exception.Message -eq 'Cancelled by customer.'){throw}
                Write-Warning $_.Exception.Message
                Write-Host 'Choose Generate or Existing again, or Q to cancel.'
            }
        }
    }
    $instance=if($old){$old.NoCloud.InstanceId}else{"$vm-$([guid]::NewGuid().ToString('N'))"}
    if($instance -cnotmatch ('^'+[regex]::Escape($vm)+'-[a-f0-9]{32}$')){throw 'Invalid existing instance ID.'}
    $cfg=[ordered]@{VMName=$vm;UbuntuVersion=$release;VirtualMachine=[ordered]@{Generation=2;ProcessorCount=$processors;StartupMemoryGiB=$memory;HostReserveGiB=$reserve;ConfigurationDirectory=$vmDir;DynamicMemoryEnabled=$false;AutomaticCheckpointsEnabled=$false;SecureBootEnabled=$true;SecureBootTemplate='MicrosoftUEFICertificateAuthority'};Storage=[ordered]@{OSDiskPath=$osDisk;OSDiskCapacityGiB=$osSize;DatabaseDiskPath=$dbDisk;DatabaseDiskCapacityGiB=$dbSize;Allocation='Dynamic'};Network=[ordered]@{VirtualSwitchName=$switch;MacAddress=$mac;Mode=$mode;UseDhcp=($mode -eq 'DHCP');IPv4Address=$ip;PrefixLength=$prefix;Gateway=$gateway;DnsServers=$dns};Ubuntu=[ordered]@{Hostname=$hostname;Username=$username;Locale=$locale;KeyboardLayout=$keyboard;TimeZone=$tz};SSH=[ordered]@{Mode=$ssh;AllowPasswordAuthentication=($ssh -eq 'Password');AuthorizedPublicKeys=$keys;PrivateKeyPath=$privateKeyPath};NoCloud=[ordered]@{InstanceId=$instance}}
    # Display configuration locally only; do not share private values.
    $cfg | ConvertTo-Json -Depth 10 | Write-Host
    Write-Host 'Required storage parent directories (missing directories will be created after confirmation):'
    foreach($parent in $parents){Write-Host "  $parent"}
    if((Ask-Choice 'Authorize storage parent creation and generation/replacement of local configuration/seed files (Y/N)' 'N' @('Y','N')) -ine 'Y'){throw 'Cancelled by customer.'}
    # Revalidate immediately before creation. Directory.CreateDirectory supports
    # spaces and nested missing parents without creating any VM or VHDX.
    # Empty parents are intentionally retained if a later phase fails.
    Assert-StorageSet $vmDir $osDisk $dbDisk
    foreach($drive in $budget.Keys){$di=New-Object IO.DriveInfo($drive); if(-not $di.IsReady -or $di.AvailableFreeSpace -lt (($budget[$drive]+10)*1GB)){throw "Insufficient available storage: $drive"}}
    foreach($parent in $parents){
        $null=Assert-LocalPath $parent
        if(-not(Test-Path -LiteralPath $parent -PathType Container)){
            Write-Host "Creating required parent directory: $parent"
            $null=[IO.Directory]::CreateDirectory($parent)
        }
        $null=Assert-LocalPath $parent
        if(-not(Test-Path -LiteralPath $parent -PathType Container)){throw "Parent directory verification failed: $parent"}
        Write-Host "PATH: PASS - $parent"
    }
    Assert-StorageSet $vmDir $osDisk $dbDisk
    Pass 'Installation inputs validated and confirmed.'
    # Stage all files under a private directory before writing credentials.
    $stage=Join-Path $seedDir ('.prepare-'+[guid]::NewGuid().ToString('N')); $null=New-Item -ItemType Directory -Path $stage; Protect-Directory $stage
    $source=Join-Path $stage 'source'; $null=New-Item -ItemType Directory -Path $source
    $phase='AWX-002.7'
    # Use the selected Git distribution and its own bundled OpenSSL.
    $openssl=$selectedGit.OpenSSL
    $gitRoot=$selectedGit.Root
    # Public known-answer vector: independently reproducible SHA512 crypt.
    $psi=New-Object Diagnostics.ProcessStartInfo
    $psi.FileName=$openssl; $psi.Arguments='passwd -6 -salt AWXTestSalt -stdin'
    $psi.UseShellExecute=$false; $psi.RedirectStandardInput=$true
    $psi.RedirectStandardOutput=$true; $psi.RedirectStandardError=$true
    $psi.CreateNoWindow=$true
    Set-PreparationGitProcessEnvironment $psi $gitRoot
    $testProc=[Diagnostics.Process]::Start($psi)
    try {
        $testProc.StandardInput.NewLine=[string][char]10
        $testProc.StandardInput.WriteLine('DiagnosticTest123!')
        $testProc.StandardInput.Close()
        $testHash=$testProc.StandardOutput.ReadToEnd().Trim()
        $null=$testProc.StandardError.ReadToEnd(); $testProc.WaitForExit()
        if($testProc.ExitCode -ne 0 -or $testHash -cne '$6$AWXTestSalt$CASEUDDZAPUhW3PUsvm4Y0SEUxHzgfmv.XUpnyw0f35h8uoP/6cAgdoUn22AnUndxzL65EzfzFWvE9kt854jd/'){throw 'Password transport known-answer test failed.'}
        Write-Host 'PWD-V05: PASS - LF password transport known-answer test.'
    } finally {$testProc.Dispose()}
    $passwordHash=New-PasswordHash $openssl $gitRoot; Pass 'Linux password hash generated.'
    $phase='AWX-002.8'
    $nic=[ordered]@{match=@{macaddress=($mac -replace '(..)(?!$)','$1:').ToLowerInvariant()};dhcp4=($mode -eq 'DHCP')}
    if($mode -eq 'Static'){$nic.addresses=@("$ip/$prefix");$nic.routes=@(@{to='default';via=$gateway});$nic.nameservers=@{addresses=$dns}}
    $ai=[ordered]@{version=1;identity=@{hostname=$hostname;username=$username;password=$passwordHash};locale=$locale;keyboard=@{layout=$keyboard};timezone=$tz;ssh=@{'install-server'=$true;'allow-pw'=($ssh -eq 'Password');'authorized-keys'=$keys};network=@{version=2;ethernets=@{'awx-network'=$nic}};storage=@{layout=@{name='direct'}};'refresh-installer'=@{update=$false};updates='security'}
    # JSON flow mappings are valid YAML 1.2. Serialize rather than interpolate
    # customer text into YAML. Parse back to verify structure and values. This
    # does NOT replace validation against the actual Subiquity schema.
    $body=@{autoinstall=$ai}|ConvertTo-Json -Depth 20
    $userPath=Join-Path $source 'user-data'; Write-Utf8 $userPath ("#cloud-config`n$body`n")
    $parsed=(Get-Content -LiteralPath $userPath -Raw) -replace '^#cloud-config\r?\n','' | ConvertFrom-Json
    if($parsed.autoinstall.identity.password -cne $passwordHash -or $parsed.autoinstall.identity.hostname -cne $hostname -or $parsed.autoinstall.version -ne 1){throw 'Generated user-data round-trip failed.'}
    $passwordHash=$null; $ai=$null; $body=$null; $parsed=$null; Pass 'user-data generated; structural round-trip passed.'
    $phase='AWX-002.9'; $metaPath=Join-Path $source 'meta-data'
    Write-Utf8 $metaPath ((@{'instance-id'=$instance;'local-hostname'=$hostname}|ConvertTo-Json)+"`n")
    $meta=Read-Json $metaPath; if($meta.'instance-id' -cne $instance -or $meta.'local-hostname' -cne $hostname){throw 'Metadata mismatch.'}; Pass 'meta-data verified.'
    $phase='AWX-002.10'; $stagedIso=Join-Path $stage $seedName; New-SeedIso $source $stagedIso; Pass 'Seed ISO created.'
    $phase='AWX-002.11'; Test-SeedIso $stagedIso $source; $seedHash=Hash $stagedIso; Pass 'Mounted ISO label, root names and bytes verified.'
    $phase='AWX-002.12'
    $stagedConfig=Join-Path $stage 'VMConfiguration.json'; Write-Utf8 $stagedConfig ($cfg|ConvertTo-Json -Depth 10); $null=Read-Json $stagedConfig
    if((Hash $original) -cne $expectedIso){throw 'Original ISO changed.'}
    # Invalidate old readiness BEFORE promoting any files. An interruption may
    # leave mixed files, but never a current PASS record. Rerun to regenerate.
    $committing=$true; if(Test-Path -LiteralPath $ready){Remove-Item -LiteralPath $ready -Force}
    Protect-Directory $seedDir
    foreach($pair in @(@($stagedConfig,$configPath),@($userPath,(Join-Path $seedDir 'user-data')),@($metaPath,(Join-Path $seedDir 'meta-data')),@($stagedIso,$finalIso))){
        $digest=Hash $pair[0]
        # Remove old seed files to prevent retention of their explicit ACLs.
        if((Split-Path $pair[1] -Parent) -ieq $seedDir -and (Test-Path -LiteralPath $pair[1])){Remove-Item -LiteralPath $pair[1] -Force}
        Copy-Item -LiteralPath $pair[0] -Destination $pair[1] -Force
        if((Split-Path $pair[1] -Parent) -ieq $seedDir){
            $allowed=@([Security.Principal.WindowsIdentity]::GetCurrent().User.Value,'S-1-5-18','S-1-5-32-544')
            $acl=Get-Acl -LiteralPath $pair[1]
            foreach($rule in $acl.GetAccessRules($true,$true,[Security.Principal.SecurityIdentifier])){
                if($rule.AccessControlType -eq 'Allow' -and $rule.IdentityReference.Value -notin $allowed){throw 'Unexpected seed file access permission.'}
            }
        }
        if((Hash $pair[1]) -cne $digest){throw 'Promoted artifact digest mismatch.'}
    }
    Test-SeedIso $finalIso $seedDir
    $record=[ordered]@{Revision='R11';VMName=$vm;TimestampUtc=[DateTime]::UtcNow.ToString('o');OriginalIsoSHA256=$expectedIso;ConfigurationSHA256=(Hash $configPath);UserDataSHA256=(Hash (Join-Path $seedDir 'user-data'));MetaDataSHA256=(Hash (Join-Path $seedDir 'meta-data'));SeedIsoSHA256=$seedHash;Status='READY_FOR_INSTALLATION';Qualification='Pre-installation checks only; actual installer acceptance pending AWX-003.'}
    # Readiness permits an installation attempt, not certification of installer compatibility.
    Write-Utf8 $ready ($record|ConvertTo-Json -Depth 5)
    $status='READY_FOR_INSTALLATION'; Write-Host 'AWX-002.12: PASS - pre-installation readiness; installer acceptance pending AWX-003.'
} catch {
    # Do not print exception details from credential-bearing operations.
    if($phase -in @('AWX-002.7','AWX-002.8')){Write-Warning "$phase failed; credential-bearing diagnostic suppressed."}else{Write-Warning $_.Exception.Message}
    if($committing -and $ready -and (Test-Path -LiteralPath $ready)){Remove-Item -LiteralPath $ready -Force -ErrorAction SilentlyContinue}
    throw 'Installation preparation did not complete successfully.'
} finally {
    if($stage -and (Test-Path -LiteralPath $stage)){Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue}
    if($lock){$lock.Dispose()}
    Write-Host "=== END AWX-002.6-12 R11 | $status ==="
}
