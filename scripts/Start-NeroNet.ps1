# Kept until 3.0 for callers of the 2.x scripts: the same as start.bat (app\index.mjs start).
# The options are the same, e.g. -BotPid 1234; -NodePath names the Node.js to use; -PassThru is
# accepted and ignored.
$root=Split-Path -Parent $PSScriptRoot
$node=$null;$rest=@()
for($i=0;$i -lt $args.Count;$i++){if("$($args[$i])" -ieq '-NodePath'){$node=$args[$i+1];$i++}else{$rest+=$args[$i]}}
if(!$node){$node=Join-Path $root 'node.exe';if(!(Test-Path -LiteralPath $node -PathType Leaf)){$node='node.exe'}}
& $node (Join-Path $root 'app\index.mjs') start @rest
exit $LASTEXITCODE
