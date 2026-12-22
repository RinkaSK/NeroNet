// The data folder the connection tools use without --home: the one start uses, asked of the NeroNet
// package they lie in. Asked from Node, not from the scripts around it: Windows PowerShell reads the
// output of a program in the system's code page and gets a path with Chinese characters wrong.
import fs from 'node:fs';
import {execFileSync} from 'node:child_process';
import {fileURLToPath} from 'node:url';

/** The data folder, or undefined outside a package. */
export function packageDataFolder(){
 const app=fileURLToPath(new URL('../app/index.mjs',import.meta.url));
 return fs.existsSync(app)?execFileSync(process.execPath,[app,'data-folder'],{encoding:'utf8',windowsHide:true}).replace(/\r?\n$/,''):undefined;
}
