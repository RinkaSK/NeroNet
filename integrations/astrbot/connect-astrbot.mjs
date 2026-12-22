// Connect a NeroNet installation to AstrBot in one step.
//
//   node connect-astrbot.mjs [--home <NeroNet data directory>]   without it: the data folder start uses
//        [--astrbot-data <AstrBot data directory>]   same machine: also writes AstrBot's platform entry
//        [--url ws://127.0.0.1:6199/ws]              where AstrBot's aiocqhttp adapter listens; otherwise the saved address is kept
//        [--default-url <ws://...>]                  the address when NeroNet has no connection yet (the Docker installer);
//                                                    a saved address is kept
//        [--token <value>]                           reuse a token; otherwise kept or generated
//        [--uin <bot QQ>] [--check] [--show-token]
//        [--admin <QQ>]                              AstrBot administrator (the bot owner); only with --astrbot-data
//        [--dashboard-password-file <file>]          AstrBot management login: user astrbot, this initial password
//                                                    (AstrBot asks for a new one at the first login); only with --astrbot-data
//        [--callback-api-base <http://host:port>]   the address NeroNet downloads AstrBot's files from (AstrBot's
//                                                    callback_api_base; written when AstrBot has none); only with --astrbot-data
//
// NeroNet side: adds/updates the reverse WebSocket client "astrbot" in
// config/onebot_<QQ>.json (the actions AstrBot uses are enabled by default).
// AstrBot side (only with --astrbot-data): adds/updates the aiocqhttp platform
// "neronet" in cmd_config.json. An enabled connection or platform made by hand for the
// same address is used instead: a second one would deliver every message twice.
// An update changes only the token, the message format and, with --url, the address, and
// enables what was disabled; other settings stay as the user left them. Every changed file is backed up first.
// Restart NeroNet (and AstrBot, when its file changed) afterwards.
import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import {fileURLToPath} from 'node:url';
import {packageDataFolder} from '../data-folder.mjs';

export const CLIENT_NAME='astrbot', PLATFORM_ID='neronet', DEFAULT_PORT=6199;

// The switch that prints the token, as the caller knows it (the PowerShell script or this tool).
// In Docker the container is restarted (closeout of QA-38).
const restartNeroNet=fs.existsSync('/.dockerenv')?'运行 sudo docker restart neronet':process.platform==='win32'?'先运行 stop.bat，再运行 start.bat':'先运行 ./stop.sh，再运行 ./start.sh';
const showTokenSwitch=()=>process.env.NERONET_TOOL_ENTRY==='powershell'?'-ShowToken':'--show-token';

/** A ws:// or wss:// address as a URL, or null. */
const wsUrl=text=>{try{const u=new URL(text);return u.protocol==='ws:'||u.protocol==='wss:'?u:null;}catch{return null;}};
const portOf=u=>Number(u.port||(u.protocol==='wss:'?443:80));
const isLocal=host=>['127.0.0.1','localhost','::1','[::1]'].includes(host);

export function parseArgs(argv){
 const out={check:false,showToken:false};
 for(let i=0;i<argv.length;i++){
  const a=argv[i],next=()=>{const v=argv[++i];if(v===undefined||v.startsWith('--'))throw Error(`${a} 后面需要一个值`);return v;};
  if(a==='--home')out.home=next();else if(a==='--astrbot-data')out.astrbotData=next();else if(a==='--url')out.url=next();
  else if(a==='--default-url')out.defaultUrl=next();
  else if(a==='--token')out.token=next();else if(a==='--uin')out.uin=next();else if(a==='--check')out.check=true;
  else if(a==='--show-token')out.showToken=true;else if(a==='--admin')out.admin=next();
  else if(a==='--dashboard-password-file')out.dashboardPasswordFile=next();else if(a==='--callback-api-base')out.callbackApiBase=next();else throw Error('不认识的参数 '+a);
 }
 out.home??=packageDataFolder();
 if(!out.home)throw Error('需要用 --home 指定 NeroNet 的数据目录');
 for(const [name,value] of [['--url',out.url],['--default-url',out.defaultUrl]])if(value!==undefined&&!wsUrl(value))throw Error(name+' 必须是 ws:// 或 wss:// 地址');
 if(out.token!==undefined&&(out.token.length<16||/\s/.test(out.token)))throw Error('--token 至少 16 个字符，不能有空格');
 if(out.uin!==undefined&&!/^\d{5,12}$/.test(out.uin))throw Error('--uin 必须是 QQ 号');
 if(out.admin!==undefined&&!/^[1-9]\d{4,11}$/.test(out.admin))throw Error('--admin 必须是 QQ 号');
 if(out.callbackApiBase!==undefined&&!/^https?:\/\/[^\s/]+\/?$/.test(out.callbackApiBase))throw Error('--callback-api-base 必须是 http:// 或 https:// 地址');
 return out;
}

const readJson=file=>JSON.parse(fs.readFileSync(file,'utf8').replace(/^﻿/,''));
const stamp=()=>new Date().toISOString().replace(/[-:]/g,'').replace(/\..*/,'');

export function findOneBotConfig(configDir,uin){
 if(!fs.existsSync(configDir))throw Error(`${path.dirname(configDir)} 里没有 config 目录：请先用这个数据目录启动一次 NeroNet`);
 const files=fs.readdirSync(configDir).filter(n=>/^onebot_\d+\.json$/.test(n));
 const pick=uin?files.filter(n=>n===`onebot_${uin}.json`):files;
 if(pick.length===0)throw Error(uin?`没有找到 config/onebot_${uin}.json`:'还没有 config/onebot_<QQ>.json：请先登录机器人 QQ 并启动一次 NeroNet');
 if(pick.length>1)throw Error('找到多个机器人账号的配置，请用 --uin 指定其中一个：'+files.join(', '));
 return path.join(configDir,pick[0]);
}

/** AstrBot's stored form of a management password (PBKDF2-SHA256, plus the MD5 it keeps as fallback). */
export function dashboardPasswordFields(password){
 if(typeof password!=='string'||password.length<8||!/[A-Z]/.test(password)||!/[a-z]/.test(password)||!/\d/.test(password))throw Error('管理密码至少 8 位，含大小写字母和数字');
 const salt=crypto.randomBytes(16).toString('hex'),digest=crypto.pbkdf2Sync(password,Buffer.from(salt,'hex'),600000,32,'sha256').toString('hex');
 return {pbkdf2_password:`pbkdf2_sha256$600000$${salt}$${digest}`,password:crypto.createHash('md5').update(password).digest('hex'),password_storage_upgraded:true,password_change_required:true};
}

/** Pure planning: returns the new documents, what changed and what the user should know (notes). url: only when given; defaultUrl stands for it while no address is saved. */
export function plan({onebot,astrbot,url:given,defaultUrl,token,admin,dashboardPassword,callbackApiBase}){
 const changes=[],notes=[];
 // NeroNet reverse WebSocket client
 const nets=onebot.networks??(onebot.networks={});
 const clients=Array.isArray(nets.wsClients)?nets.wsClients:(nets.wsClients=[]);
 const saved=clients.find(c=>c?.name===CLIENT_NAME);
 const url=given??(wsUrl(saved?.url)?undefined:defaultUrl);
 const platforms=!astrbot?[]:Array.isArray(astrbot.platform)?astrbot.platform:(astrbot.platform=[]);
 const named=platforms.find(p=>p?.id===PLATFORM_ID);
 const u=wsUrl(url)??wsUrl(saved?.url)??new URL(`ws://127.0.0.1:${Number(named?.ws_reverse_port)||DEFAULT_PORT}/ws`),port=portOf(u);
 const sameAddress=c=>{const x=wsUrl(c?.url);return !!x&&portOf(x)===port&&(x.hostname===u.hostname||isLocal(x.hostname)&&isLocal(u.hostname));};
 // A disabled one is enabled again, but not beside an enabled one to the same AstrBot.
 const existing=saved&&saved.enabled!==false?saved:clients.find(c=>sameAddress(c)&&c.enabled!==false&&(c.role??'Universal')==='Universal')??saved;
 // The platform made by hand for this address (AstrBot's own guide) is used as it is, with its token.
 const samePort=platforms.filter(p=>p?.type==='aiocqhttp'&&p.id!==PLATFORM_ID&&p.enable!==false&&Number(p.ws_reverse_port)===port);
 const platform=named&&(named.enable!==false||!samePort.length)?named:samePort[0];
 const own=platform===named;
 const chosen=token||(own?'':platform?.ws_reverse_token)||existing?.accessToken||platform?.ws_reverse_token||crypto.randomBytes(32).toString('base64url');
 const enable=(target,key,what)=>{if(target[key]===false)notes.push('已重新启用'+what);return {[key]:true};};
 const update=(target,values,message)=>{const before=JSON.stringify(target);Object.assign(target,values);if(JSON.stringify(target)!==before)changes.push(message);};
 if(!existing){clients.push({name:CLIENT_NAME,enabled:true,url:u.toString(),role:'Universal',accessToken:chosen,messageFormat:'array',reportSelfMessage:false,reconnectIntervalMs:5000});changes.push('NeroNet：添加了反向 WebSocket 客户端 "astrbot"');}
 else{
  update(existing,{...enable(existing,'enabled',` NeroNet 的连接 "${existing.name}"`),accessToken:chosen,messageFormat:'array',...(given||!wsUrl(existing.url)?{url:u.toString()}:{})},`NeroNet：更新了反向 WebSocket 客户端 "${existing.name}"`);
  if(existing!==saved)notes.push(`NeroNet 已有连接同一地址的反向 WebSocket 客户端 "${existing.name}"，沿用它`);
 }
 // AstrBot platform
 if(astrbot){
  if(!platform){platforms.push({id:PLATFORM_ID,type:'aiocqhttp',enable:true,ws_reverse_host:isLocal(u.hostname)?'127.0.0.1':'0.0.0.0',ws_reverse_port:port,ws_reverse_token:chosen});changes.push('AstrBot：添加了 aiocqhttp 平台 "neronet"');}
  else{
   // A new address moves the port; the host is only opened (an address the user opened stays open).
   const moved=url?{ws_reverse_port:port,...(!isLocal(u.hostname)&&isLocal(platform.ws_reverse_host)?{ws_reverse_host:'0.0.0.0'}:{})}:{};
   update(platform,{...enable(platform,'enable',` AstrBot 的平台 "${platform.id}"`),ws_reverse_token:chosen,...moved},`AstrBot：更新了 aiocqhttp 平台 "${platform.id}"`);
   if(!own)notes.push(`AstrBot 已有使用端口 ${port} 的 aiocqhttp 平台 "${platform.id}"，沿用它`);
   if(Number(platform.ws_reverse_port)!==port)notes.push(`NeroNet 连接端口 ${port}，AstrBot 监听端口 ${platform.ws_reverse_port}；两者不一致且没有经过端口映射时，请用 --url 指定地址重新运行`);
  }
  if(own&&platform&&samePort.length)notes.push(`AstrBot 的平台 "${samePort[0].id}" 也使用端口 ${port}，请停用其中一个`);
  if(admin){
   const admins=Array.isArray(astrbot.admins_id)?astrbot.admins_id.map(String):[];
   if(!admins.includes(admin)){astrbot.admins_id=[...admins,admin];changes.push(`AstrBot：${admin} 设为管理员`);}
  }
  // AstrBot hands out files (videos, records) as links under this address; an address the owner set is kept.
  if(callbackApiBase&&!astrbot.callback_api_base){astrbot.callback_api_base=callbackApiBase.replace(/\/$/,'');changes.push(`AstrBot：文件地址（callback_api_base）设为 ${astrbot.callback_api_base}`);}
  if(dashboardPassword!==undefined){
   const d=astrbot.dashboard&&typeof astrbot.dashboard==='object'?astrbot.dashboard:(astrbot.dashboard={});
   Object.assign(d,{username:'astrbot'},dashboardPasswordFields(dashboardPassword));
   changes.push('AstrBot：设置了管理界面的初始密码（账号 astrbot）');
  }
 }
 return {onebot,astrbot,token:chosen,url:u,changes,notes};
}

export function run(opts){
 const home=path.resolve(opts.home),configDir=path.join(home,'config');
 const onebotFile=findOneBotConfig(configDir,opts.uin);
 const astrFile=opts.astrbotData?path.join(path.resolve(opts.astrbotData),'cmd_config.json'):null;
 if(astrFile&&!fs.existsSync(astrFile))throw Error(opts.astrbotData+' 里没有 cmd_config.json：请先启动一次 AstrBot');
 const before={onebot:fs.readFileSync(onebotFile,'utf8'),astrbot:astrFile?fs.readFileSync(astrFile,'utf8'):null};
 const dashboardPassword=opts.dashboardPasswordFile?fs.readFileSync(opts.dashboardPasswordFile,'utf8').trim():undefined;
 if((opts.admin||dashboardPassword!==undefined||opts.callbackApiBase)&&!astrFile)throw Error('--admin、--dashboard-password-file 和 --callback-api-base 需要同时指定 --astrbot-data');
 const result=plan({onebot:readJson(onebotFile),astrbot:astrFile?readJson(astrFile):null,url:opts.url,defaultUrl:opts.defaultUrl,token:opts.token,admin:opts.admin,dashboardPassword,callbackApiBase:opts.callbackApiBase});
 const writes=[[onebotFile,JSON.stringify(result.onebot,null,2)+'\n',before.onebot]];
 if(astrFile)writes.push([astrFile,JSON.stringify(result.astrbot,null,2),before.astrbot]);
 const written=[];
 if(!opts.check){
  const tag=stamp();
  for(const [file,text,old] of writes){
   if(old!==null&&JSON.stringify(JSON.parse(old.replace(/^﻿/,'')))===JSON.stringify(JSON.parse(text)))continue;
   if(old!==null)fs.copyFileSync(file,`${file}.bak-astrbot-${tag}`);
   fs.writeFileSync(file,text);written.push(file);
  }
 }
 const remote=!astrFile,port=portOf(result.url);
 // A default port (80/443) usually is a reverse proxy in front of AstrBot, which listens on its own port.
 const proxied=result.url.port===''?`；经过反向代理时，端口填 AstrBot 实际监听的端口（通常是 ${DEFAULT_PORT}）`:'';
 return {
  check:opts.check,changes:result.changes.length?result.changes:['没有需要修改的内容'],notes:result.notes,written,
  astrbotSetup:remote?{note:'请在 AstrBot 管理界面「平台」中新增 OneBot v11（aiocqhttp），填入下面三项'+proxied,ws_reverse_host:'0.0.0.0',ws_reverse_port:port,ws_reverse_token:opts.showToken?result.token:`（没有显示；加 ${showTokenSwitch()} 重新运行可以显示）`}:null,
  next:['重启 NeroNet：'+restartNeroNet,...(astrFile&&written.includes(astrFile)?['重启 AstrBot，让它读取新的平台配置']:[])],
 };
}

if(process.argv[1]&&path.resolve(process.argv[1])===fileURLToPath(import.meta.url)){
 // The notes go to the error output: the Docker installer shows only that.
 try{const {notes,...result}=run(parseArgs(process.argv.slice(2)));console.log(JSON.stringify(result,null,2));for(const note of notes)console.error('注意：'+note);}
 catch(error){console.error('connect-astrbot：'+error.message);process.exitCode=1;}
}
