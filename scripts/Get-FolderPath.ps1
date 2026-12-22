# A folder given by the user, as it can be passed on to node.exe.
# Without the \ (or a stray quote) at the end: Windows PowerShell passes "C:\a b\" on as C:\a b" and what follows it.
function Get-FolderPath([string]$Path){$p=$Path.Trim().TrimEnd('"','\');if($p -match '^[A-Za-z]:$'){$p+'\'}else{$p}}
