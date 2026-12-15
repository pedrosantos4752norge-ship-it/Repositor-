<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no">
<title>Zombie City 23.1</title>
<style>
/* Reset global e prevenção de rolagem/seleção para jogabilidade fluida no celular e PC */
*{box-sizing:border-box;-webkit-tap-highlight-color:transparent}
html,body{margin:0;width:100%;height:100%;overflow:hidden;background:#070d0b;color:#f3faf5;font-family:Inter,Arial,Helvetica,sans-serif;touch-action:none}
canvas{display:block;width:100%;height:100%}
button{font:inherit;cursor:pointer;touch-action:manipulation;user-select:none}

/* HUD principal RPG */
#hud{position:fixed;top:8px;left:8px;z-index:5;pointer-events:none}
#stats{min-width:184px;padding:10px 12px;background:linear-gradient(155deg,#1d2e28f5,#09110ffa);border:1px solid #88e3ad85;border-radius:14px;box-shadow:0 8px 28px #000c,inset 0 1px 0 #ffffff24;backdrop-filter:blur(10px);font-size:11px;line-height:1.36}
#stats b{color:#a8f7c6;font-size:12px;letter-spacing:.5px;display:block;margin-bottom:2px;text-shadow:0 1px 6px #28b86d66}
#health,#xpbar,#shieldBar{height:8px;background:#1f2d28;border:1px solid #ffffff1c;border-radius:9px;margin-top:5px;overflow:hidden;box-shadow:inset 0 1px 3px #000a}
#healthFill{height:100%;width:100%;background:linear-gradient(90deg,#19b861,#8efab0);box-shadow:0 0 10px #3ce08088;transition:width .12s}
#xpFill{height:100%;width:0;background:linear-gradient(90deg,#3396f2,#88dbff);transition:width .12s}
#shieldBar{height:5px;background:#182938}
#shieldFill{height:100%;width:0;background:linear-gradient(90deg,#2590ed,#82e6ff);box-shadow:0 0 8px #59caff;transition:width .12s}

/* Radar, distrito, atividades e alerta da Zona Radioativa */
#radar{position:fixed;right:8px;top:8px;width:120px;height:120px;background:#0c1613f5;border:2px solid #82e6b090;border-radius:14px;z-index:5;box-shadow:0 6px 22px #000a,inset 0 0 14px #0008;pointer-events:none}
#district{position:fixed;top:9px;left:50%;transform:translateX(-50%);padding:7px 14px;border-radius:18px;background:linear-gradient(145deg,#1a2a24f5,#0b1311f8);border:1px solid #86e6b078;font-size:10.5px;font-weight:bold;letter-spacing:.35px;white-space:nowrap;z-index:5;pointer-events:none;box-shadow:0 5px 18px #0009,inset 0 1px 0 #ffffff1c}
#activityHud{position:fixed;top:38px;left:50%;transform:translateX(-50%);padding:4px 11px;border-radius:12px;background:#0e1916e8;border:1px solid #96e8ba54;font-size:9.5px;font-weight:bold;color:#d6eee0;white-space:nowrap;z-index:5;pointer-events:none;box-shadow:0 4px 14px #0008}
#radWarning{display:none;position:fixed;top:66px;left:50%;transform:translateX(-50%);padding:5px 13px;border-radius:12px;background:#244714f5;border:1px solid #a8ff66;color:#d8ffba;font-size:10px;font-weight:bold;white-space:nowrap;z-index:8;pointer-events:none;box-shadow:0 4px 16px #000a}

/* Indicador de arma e auto-mira */
#weaponInfo{position:fixed;right:10px;bottom:98px;background:linear-gradient(145deg,#192c26f2,#0b1512f5);border:1px solid #8bd8ae65;border-radius:12px;padding:8px 11px;z-index:5;font-size:10px;min-width:112px;text-align:center;pointer-events:none;box-shadow:0 4px 16px #0008}
#weaponName{color:#a5edc0;font-size:12px;display:block}
#weaponSub{color:#c9dfd1;margin-top:2px}
#aimBadge{display:block;margin-top:3px;font-size:9px;color:#8be5ff;font-weight:bold}

/* Controles virtuais e botões de ação */
#controls{position:fixed;inset:0;pointer-events:none;z-index:6}
.joy{position:absolute;width:108px;height:108px;border-radius:50%;background:#ffffff14;border:2px solid #ffffff3c;pointer-events:auto;box-shadow:0 6px 18px #0007}
.nub{position:absolute;width:40px;height:40px;left:32px;top:32px;border-radius:50%;background:#ffffff80;border:2px solid #ffffffbe;box-shadow:0 2px 8px #0008}
#stick{left:15px;bottom:17px}
#aimStick{right:92px;bottom:17px;width:72px;height:72px;background:#ff706614;border-color:#ff9b9455}
#aimNub{width:28px;height:28px;left:20px;top:20px;background:#ff8a8088;border-color:#ffd0cc}

.ctrl{pointer-events:auto;position:absolute;border:1px solid #ffffff65;background:#17251fee;color:#fff;border-radius:11px;font-weight:bold;box-shadow:0 4px 12px #0008,inset 0 1px #ffffff22;backdrop-filter:blur(8px);transition:transform .1s,filter .1s;display:flex;align-items:center;justify-content:center;text-align:center;line-height:1.1}
.ctrl:active{transform:scale(.93);filter:brightness(1.3)}

#fire{right:16px;bottom:18px;width:66px;height:66px;border-radius:50%;border:2px solid #ffaaa1;background:linear-gradient(145deg,#e24d43,#922b28);box-shadow:0 0 18px #e34d4560,0 5px 12px #0008;font-size:11px;letter-spacing:.4px}
#aimToggle{right:174px;bottom:24px;width:54px;height:38px;font-size:8.5px;background:linear-gradient(145deg,#2f5978,#183145);border-color:#84d2ff90}
#swap{right:174px;bottom:68px;width:54px;height:36px;font-size:8.5px;background:linear-gradient(145deg,#344f68,#1c3043);border-color:#83c8f080}
#skill{right:16px;bottom:156px;width:48px;height:36px;font-size:8.5px;border-radius:9px;background:linear-gradient(145deg,#8058d5,#452c87);border-color:#c3a5ff90}
#shopButton{right:72px;bottom:156px;width:52px;height:36px;font-size:8.5px;border-radius:9px;background:linear-gradient(145deg,#d3a443,#80551e);border-color:#ffe09a90}
#mapButton{right:132px;bottom:156px;width:54px;height:36px;font-size:8.5px;border-radius:9px;background:linear-gradient(145deg,#347f91,#1d4855);border-color:#8be5f090}
#baseButton{right:132px;bottom:112px;width:54px;height:36px;font-size:8.5px;border-radius:9px;background:linear-gradient(145deg,#4e9366,#28543a);border-color:#9be5ad90}

#skills{display:none;position:fixed;right:14px;bottom:198px;pointer-events:auto;background:#101f19f7;border:1px solid #8bd8ae75;border-radius:11px;padding:6px;width:154px;box-shadow:0 8px 24px #000b;backdrop-filter:blur(10px);z-index:12}
#skills button{display:block;width:100%;margin:3px 0;padding:6px 8px;background:linear-gradient(90deg,#2e4b3b,#20352c);color:#fff;border:1px solid #ffffff20;border-radius:7px;text-align:left;font-size:9.5px;font-weight:bold}
#skills button:active{background:#467658}

/* Toast, loja/mapa modal e tela inicial */
#toast{position:fixed;left:50%;top:38%;transform:translate(-50%,-50%);background:#13251df7;border:1px solid #79dba085;border-radius:13px;padding:11px 17px;z-index:30;display:none;text-align:center;font-size:12px;font-weight:bold;max-width:85vw;box-shadow:0 6px 25px #000a;pointer-events:none}
#modal{display:none;position:fixed;inset:0;background:#000b;z-index:25;align-items:center;justify-content:center;padding:12px}
#panel{width:min(460px,96vw);max-height:84vh;overflow:auto;background:linear-gradient(145deg,#20382c,#101d18);border:1px solid #83d9a680;border-radius:18px;padding:15px;box-shadow:0 12px 45px #000c}
#panel h2{margin:0 0 5px;font-size:18px;color:#a3efbb}
#panel p{color:#b8c9bd;font-size:11px;line-height:1.4;margin:0 0 8px}
.tabs{display:flex;gap:6px;margin:10px 0;flex-wrap:wrap}
.tabs button{flex:1;min-width:74px;padding:8px 6px;border:1px solid #ffffff25;border-radius:8px;background:#30483b;color:#fff;font-size:10px;font-weight:bold}
.shopItem{display:flex;align-items:center;justify-content:space-between;gap:8px;padding:9px;margin-top:7px;background:linear-gradient(100deg,#2c4938,#20352b);border:1px solid #ffffff20;border-radius:11px;font-size:11px}
.shopItem button,.close{border:0;border-radius:8px;padding:8px 10px;background:linear-gradient(145deg,#63e09a,#2aab6c);color:#082015;font-weight:bold;font-size:10px;white-space:nowrap}
.shopItem button:disabled{background:#5d6b63;color:#d6ded9}
.close{width:100%;margin-top:12px;background:#425b4c;color:#fff}

#start{position:fixed;inset:0;z-index:40;background:radial-gradient(ellipse at center,#254536b8,#08120fef 78%);backdrop-filter:blur(4px);display:flex;align-items:center;justify-content:center;text-align:center;padding:20px}
#startBox{max-width:430px;background:#101c17eb;border:1px solid #75dca055;border-radius:20px;padding:22px 20px;box-shadow:0 12px 40px #000b}
#start h1{font-size:26px;margin:0 0 8px;color:#8cf0ad;text-shadow:0 0 20px #38b87965}
#start p{color:#c3d1c8;font-size:12px;line-height:1.48;margin:0 0 10px}
#play{min-width:185px;background:linear-gradient(145deg,#43d48c,#269e63);color:#06140c;border:0;padding:13px 28px;border-radius:12px;font-weight:bold;font-size:15px;box-shadow:0 5px 18px #36b87955;margin-top:6px}

#eventBanner{display:none;position:fixed;top:90px;left:50%;transform:translateX(-50%);z-index:8;background:#3c1520f2;border:1px solid #ff8a8a;padding:7px 14px;border-radius:12px;text-align:center;font-weight:bold;font-size:11px;pointer-events:none;box-shadow:0 4px 16px #0009}

/* Mobile retrato */
@media(max-width:540px) and (orientation:portrait){
 #stats{min-width:142px;padding:8px 10px;font-size:10.5px}
 #radar{width:92px;height:92px;right:8px;top:46px}
 #district{top:8px;font-size:9px;max-width:186px;overflow:hidden;text-overflow:ellipsis;padding:6px 10px}
 #activityHud{top:35px;font-size:8.5px;padding:3px 9px}
 #radWarning{top:58px;font-size:8.5px;padding:4px 10px}
 #stick{left:12px;bottom:14px;width:102px;height:102px}
 #nub{left:31px;top:31px}
 #aimStick{right:86px;bottom:16px;width:64px;height:64px}
 #aimNub{width:26px;height:26px;left:19px;top:19px}
 #fire{right:14px;bottom:16px;width:60px;height:60px;font-size:10px}
 #aimToggle{right:156px;bottom:22px;width:48px;height:34px;font-size:7.5px}
 #swap{right:156px;bottom:62px;width:48px;height:34px;font-size:7.5px}
 #skill{right:14px;bottom:146px;width:46px;height:34px;font-size:8px}
 #shopButton{right:66px;bottom:146px;width:48px;height:34px;font-size:8px}
 #mapButton{right:120px;bottom:146px;width:50px;height:34px;font-size:8px}
 #baseButton{right:120px;bottom:106px;width:50px;height:34px;font-size:8px}
 #weaponInfo{right:10px;bottom:94px;min-width:96px;padding:6px 9px}
 #skills{right:12px;bottom:186px;width:140px;padding:5px}
 #skills button{padding:5px 7px;font-size:9px}
}

/* Mobile paisagem / telas baixas */
@media(max-height:500px){
 #radar{width:84px;height:84px;top:6px;right:8px}
 #stats{padding:7px 9px;font-size:10px;min-width:138px}
 #district{top:6px;font-size:9px;padding:5px 10px}
 #activityHud{top:31px;font-size:8.5px;padding:3px 9px}
 #radWarning{top:53px;font-size:8.5px;padding:4px 9px}
 #stick{left:12px;bottom:10px;width:90px;height:90px}
 #nub{width:34px;height:34px;left:28px;top:28px}
 #aimStick{right:76px;bottom:12px;width:58px;height:58px}
 #aimNub{width:24px;height:24px;left:17px;top:17px}
 #fire{right:14px;bottom:12px;width:54px;height:54px;font-size:9.5px}
 #aimToggle{right:140px;bottom:16px;width:48px;height:32px;font-size:7.5px}
 #swap{right:140px;bottom:52px;width:48px;height:32px;font-size:7.5px}
 #skill{right:14px;bottom:76px;width:46px;height:32px;font-size:8px}
 #shopButton{right:66px;bottom:76px;width:50px;height:32px;font-size:8px}
 #mapButton{right:122px;bottom:76px;width:52px;height:32px;font-size:8px}
 #baseButton{right:122px;bottom:40px;width:52px;height:32px;font-size:8px}
 #weaponInfo{right:10px;bottom:114px;padding:6px 8px;min-width:92px}
 #skills{right:12px;bottom:114px;width:138px;padding:5px}
 #skills button{padding:5px 6px;font-size:8.5px}
}

/* Desktop */
@media(min-width:820px) and (min-height:501px){
 #stick,#aimStick,#fire{display:none}
 #aimToggle{right:16px;bottom:16px;width:64px;height:38px;font-size:8.5px}
 #swap{right:86px;bottom:16px;width:58px;height:38px;font-size:8.5px}
 #skill{right:16px;bottom:62px;width:52px;height:36px;font-size:8.5px}
 #shopButton{right:74px;bottom:62px;width:56px;height:36px;font-size:8.5px}
 #mapButton{right:136px;bottom:62px;width:58px;height:36px;font-size:8.5px}
 #baseButton{right:200px;bottom:62px;width:58px;height:36px;font-size:8.5px}
 #weaponInfo{right:16px;bottom:108px}
 #skills{right:16px;bottom:104px}
}
</style>
</head>
<body>
<canvas id="game"></canvas>
<div id="hud">
  <div id="stats">
    <b>🧟 ZOMBIE CITY 23.1</b>
    <div id="level">Nível 1 · XP 0/65</div>
    <div id="health"><div id="healthFill"></div></div>
    <div id="healthText">100 / 100</div>
    <div id="xpbar"><div id="xpFill"></div></div>
    <div id="shieldBar"><div id="shieldFill"></div></div>
    <div id="money">🪙 0 · 🏆 0</div>
    <div id="allies">Aliados: 0</div>
    <div id="envStatus">☀️ Dia · 🌤️ Limpo</div>
  </div>
</div>
<canvas id="radar" width="120" height="120"></canvas>
<div id="district">D1 · Núcleo Carmesim · 1.0x</div>
<div id="activityHud">Atividades D1: 0/0 · Mobs: 0</div>
<div id="radWarning">☢ ZONA RADIOATIVA — DANO CRESCENTE!</div>
<div id="weaponInfo">
  <b id="weaponName">Pistola</b>
  <div id="weaponSub">Nv.1 · Dano 25</div>
  <span id="aimBadge">🎯 AUTO-MIRA: ON</span>
</div>
<div id="eventBanner">⚠ EVENTO ESPECIAL DO NÍVEL</div>
<div id="controls">
  <div class="joy" id="stick"><div class="nub" id="nub"></div></div>
  <div class="joy" id="aimStick"><div class="nub" id="aimNub"></div></div>
  <button class="ctrl" id="fire">ATIRAR</button>
  <button class="ctrl" id="aimToggle">🎯 AUTO</button>
  <button class="ctrl" id="swap">🔄 ARMA</button>
  <button class="ctrl" id="skill">⚡ SKILLS</button>
  <button class="ctrl" id="shopButton">🛒 LOJA</button>
  <button class="ctrl" id="mapButton">🗺️ MAPA</button>
  <button class="ctrl" id="baseButton">🏥 BASE</button>
  <div id="skills">
    <button data-skill="drone">🔒 🤖 Drone</button>
    <button data-skill="shield">🔒 🛡️ Escudo</button>
    <button data-skill="heal">🔒 💚 Curar</button>
    <button data-skill="dash">🔒 💨 Impulso</button>
    <button data-skill="pulse">🔒 ⚡ Pulso</button>
  </div>
</div>
<div id="toast"></div>
<div id="modal">
  <div id="panel">
    <h2 id="panelTitle">Loja</h2>
    <p id="panelDesc">Armas, habilidades, apoio e troféus.</p>
    <div class="tabs">
      <button data-tab="upgrades">ARMAS &amp; UP</button>
      <button data-tab="skills">SKILLS</button>
      <button data-tab="support">APOIO</button>
      <button data-tab="trophy">TROFÉUS</button>
    </div>
    <div id="shopItems"></div>
    <button class="close" id="closePanel">FECHAR</button>
  </div>
</div>
<div id="start">
  <div id="startBox">
    <h1>🧟 ZOMBIE CITY 23.1</h1>
    <p><b>7 DISTRITOS CONECTADOS · ZONA RADIOATIVA</b></p>
    <p>Explore 7 anéis concêntricos interligados com dificuldade, densidade de mobs e atividades crescentes. Além da borda há uma Zona Radioativa sem barreira com dano progressivo, e à noite os inimigos ficam mais fortes.</p>
    <p>Celular: analógico esquerdo move, analógico direito mira e ATIRAR dispara. PC: WASD / setas, mouse mira e clica/segura para atirar, F alterna auto-mira, Q troca arma, E interage.</p>
    <button id="play" type="button">JOGAR</button>
  </div>
</div>

<script>
(()=>{
'use strict';

// Configuração do Canvas principal e mini-radar com suporte a DPR e redimensionamento
const canvas=document.getElementById('game'),ctx=canvas.getContext('2d');
const radar=document.getElementById('radar'),rctx=radar.getContext('2d');
let W=innerWidth,H=innerHeight,DPR=1;

function resize(){
  W=Math.max(1,innerWidth);
  H=Math.max(1,innerHeight);
  DPR=Math.min(devicePixelRatio||1,2);
  canvas.width=Math.max(1,Math.floor(W*DPR));
  canvas.height=Math.max(1,Math.floor(H*DPR));
  ctx.setTransform(DPR,0,0,DPR,0,0);
}
addEventListener('resize',resize);
addEventListener('orientationchange',()=>setTimeout(resize,120));
resize();

// Arena circular (ARENA_R = 4700) e faixa externa da Zona Radioativa (ARENA_R + 1400) sem barreira sólida
const ARENA_R=4700;
const RAD_MARGIN=1400;
const MAX_WORLD_R=ARENA_R+RAD_MARGIN;
const CX=MAX_WORLD_R,CY=MAX_WORLD_R,WORLD=MAX_WORLD_R*2;

const rand=(a,b)=>a+Math.random()*(b-a);
const clamp=(v,a,b)=>Math.max(a,Math.min(b,v));
const dist=(a,b)=>Math.hypot(a.x-b.x,a.y-b.y);

// 7 distritos concêntricos conectados (D1 -> D7) com escala progressiva de raio/área, dificuldade, spawns e atividades
const districts=[
  {id:1,name:'Núcleo Carmesim',r0:0,r1:220,rewardMult:1.0,diffMult:1.0,spawnCap:36,spawnMs:980,ground:'#3e2824',ring:'#4d312c',accent:'#e36b49',boss:'Colosso do Núcleo',bossColor:'#e05246',mobs:['infectado','corredor','demonio'],desc:'Centro urbano em chamas. Recompensas base (1.0x).'},
  {id:2,name:'Anel Dourado',r0:220,r1:460,rewardMult:1.25,diffMult:1.28,spawnCap:46,spawnMs:840,ground:'#4c5954',ring:'#5c6b65',accent:'#ebd483',boss:'Serafim Radiante',bossColor:'#e8c85b',mobs:['corredor','bruto','anjo'],desc:'Avenidas de pedra clara e luz intensa (1.25x).'},
  {id:3,name:'Faixa Arcana',r0:460,r1:840,rewardMult:1.55,diffMult:1.6,spawnCap:58,spawnMs:710,ground:'#343356',ring:'#3f3e68',accent:'#a78bfa',boss:'Arcanjo Astral',bossColor:'#a78bfa',mobs:['mutante','elite','arcanjo'],desc:'Runas e energia violeta na cidade (1.55x).'},
  {id:4,name:'Círculo Sombrio',r0:840,r1:1500,rewardMult:1.95,diffMult:1.98,spawnCap:72,spawnMs:590,ground:'#241e35',ring:'#2e2644',accent:'#c06ce8',boss:'Guardião das Sombras',bossColor:'#b663e3',mobs:['elite','sombrio','abissal'],desc:'Névoa densa e criaturas sombrias (1.95x).'},
  {id:5,name:'Bastião Dracônico',r0:1500,r1:2540,rewardMult:2.4,diffMult:2.42,spawnCap:86,spawnMs:480,ground:'#273837',ring:'#314746',accent:'#5eead4',boss:'Wyrm de Aço',bossColor:'#38d9c0',mobs:['wyrm','golem','sentinela'],desc:'Criaturas não-zumbi: wyrms, golens e sentinelas (2.4x).'},
  {id:6,name:'Fenda do Vácuo',r0:2540,r1:3650,rewardMult:3.0,diffMult:2.95,spawnCap:102,spawnMs:380,ground:'#1e253d',ring:'#27304f',accent:'#60a5fa',boss:'Leitor do Vácuo',bossColor:'#579df7',mobs:['espectro','golem','sentinela'],desc:'Distorções do vácuo e entidades antigas (3.0x).'},
  {id:7,name:'Horizonte Abissal',r0:3650,r1:ARENA_R,rewardMult:3.7,diffMult:3.65,spawnCap:120,spawnMs:290,ground:'#361b2e',ring:'#45223b',accent:'#fb7185',boss:'Soberano Primordial',bossColor:'#f45b78',mobs:['wyrm','espectro','abissal'],desc:'Borda externa extrema com maiores recompensas (3.7x).'}
];

function radialDist(x,y){return Math.hypot(x-CX,y-CY)}
function districtAt(x,y){
  const r=radialDist(x,y);
  for(let i=0;i<districts.length;i++){
    const d=districts[i];
    if(r>=d.r0 && (r<d.r1 || i===districts.length-1))return d;
  }
  return districts[districts.length-1];
}

function insideWorld(x,y,pad=0){return radialDist(x,y)<=MAX_WORLD_R-pad}
function clampToWorld(x,y,pad=16){
  const dx=x-CX,dy=y-CY,d=Math.hypot(dx,dy)||1,maxR=Math.max(10,MAX_WORLD_R-pad);
  if(d<=maxR)return{x,y};
  return{x:CX+dx/d*maxR,y:CY+dy/d*maxR};
}

// Áudio sintetizado via Web Audio API com proteção contra bloqueio de autoplay
let audioCtx=null;
function ensureAudio(){
  try{
    if(!audioCtx){
      const AC=window.AudioContext||window.webkitAudioContext;
      if(AC)audioCtx=new AC();
    }
    if(audioCtx && audioCtx.state==='suspended')audioCtx.resume().catch(()=>{});
  }catch(_){}
}
function playTone(freq,dur,type='sine',vol=0.05,slide=0){
  try{
    if(!audioCtx||audioCtx.state!=='running')return;
    const t=audioCtx.currentTime,osc=audioCtx.createOscillator(),gain=audioCtx.createGain();
    osc.type=type;
    osc.frequency.setValueAtTime(freq,t);
    if(slide)osc.frequency.exponentialRampToValueAtTime(Math.max(40,freq+slide),t+dur);
    gain.gain.setValueAtTime(vol,t);
    gain.gain.exponentialRampToValueAtTime(0.0008,t+dur);
    osc.connect(gain);gain.connect(audioCtx.destination);
    osc.start(t);osc.stop(t+dur);
  }catch(_){}
}

// Todas as habilidades ativas começam bloqueadas e só podem ser liberadas na loja (aba SKILLS)
const unlockedSkills={drone:false,shield:false,heal:false,dash:false,pulse:false};
const skillLevels={drone:1,shield:1,heal:1,dash:1,pulse:1};

const player={
  x:CX+35,y:CY+18,r:14,hp:100,maxHp:100,shield:0,maxShield:100,
  speed:212,angle:0,xp:0,level:1,money:0,trophies:0,
  damage:1,inv:0,radTick:0,magnet:160,
  drone:false,droneAngle:0,rotorAngle:0,droneLv:1,
  helicopter:false,heliLv:1,soldierLv:1
};

// Ciclo dinâmico de tempo (Dia, Crepúsculo, Noite, Amanhecer) e clima (Limpo, Neblina, Chuva, Tempestade)
const TIME_PHASES=[
  {id:'day',label:'Dia',icon:'☀️',darkness:0.0,tint:'rgba(255,232,175,0.04)'},
  {id:'dusk',label:'Crepúsculo',icon:'🌅',darkness:0.24,tint:'rgba(235,112,72,0.13)'},
  {id:'night',label:'Noite',icon:'🌙',darkness:0.48,tint:'rgba(24,42,95,0.18)'},
  {id:'dawn',label:'Amanhecer',icon:'🌄',darkness:0.16,tint:'rgba(148,185,245,0.08)'}
];
const WEATHERS=[
  {id:'clear',label:'Limpo',icon:'🌤️',fog:0.0,rain:0},
  {id:'fog',label:'Neblina',icon:'🌫️',fog:0.35,rain:0},
  {id:'rain',label:'Chuva',icon:'🌧️',fog:0.12,rain:62},
  {id:'storm',label:'Tempestade',icon:'⛈️',fog:0.24,rain:110}
];

let envClock=0,phaseIndex=0,weatherIndex=0,fogAlpha=0,rainDrops=[],lightningAlpha=0,lightningTimer=7;
function initRain(){
  rainDrops=[];
  for(let i=0;i<120;i++){
    rainDrops.push({x:rand(0,W),y:rand(0,H),len:rand(10,21),spd:rand(430,680),drift:rand(-125,-65)});
  }
}
initRain();

function cycleEnvironment(fromEvent=false){
  phaseIndex=(phaseIndex+1)%TIME_PHASES.length;
  weatherIndex=(weatherIndex+1)%WEATHERS.length;
  const p=TIME_PHASES[phaseIndex],w=WEATHERS[weatherIndex];
  if(fromEvent){
    notify(`${p.icon} ${p.label} · ${w.icon} ${w.label}${p.id==='night'?' — Inimigos mais fortes!':''}`);
  }
}
function currentPhase(){return TIME_PHASES[phaseIndex]}
function currentWeather(){return WEATHERS[weatherIndex]}
function isNight(){return currentPhase().id==='night'}
function isDarkOrStorm(){return currentPhase().id==='night' || currentPhase().id==='dusk' || currentWeather().id==='storm'}

let camera={x:CX-W/2,y:CY-H/2},keys={},stick={x:0,y:0,active:false},aimStick={x:0,y:0,active:false};
let pointerAim={active:false,x:W/2,y:H/2,down:false};
let autoAimAssist=true;
let buildings=[],trees=[],enemies=[],bullets=[],pickups=[],terminals=[],crates=[],anomalies=[],particles=[],floatTexts=[],soldiers=[],structures=[];
let playing=false,gameOver=false,fireHeld=false,last=0,lastShot=0,lastSpawn=0,toastTimer=0;
let weaponIndex=0,eventActive=false,enemyId=0,shopTab='upgrades';

const weapons=[
  {name:'Pistola',damage:25,rate:330,range:265,color:'#ffd36d',owned:true,level:1},
  {name:'Rifle',damage:19,rate:135,range:290,color:'#72caff',owned:false,level:1},
  {name:'Escopeta',damage:16,rate:570,range:210,color:'#ffad75',owned:false,level:1},
  {name:'Energia',damage:44,rate:445,range:310,color:'#c58bff',owned:false,level:1}
];

function isPaused(){return !playing || gameOver || document.getElementById('modal').style.display==='flex'}

function notify(t){
  const e=document.getElementById('toast');
  e.textContent=t;e.style.display='block';
  clearTimeout(toastTimer);
  toastTimer=setTimeout(()=>e.style.display='none',1900);
}

function addFloat(x,y,text,color='#fff',scale=1){
  floatTexts.push({x,y,text,color,scale,life:0.85,maxLife:0.85});
}

function addBurst(x,y,color,count=7){
  for(let i=0;i<count;i++){
    const a=rand(0,Math.PI*2),sp=rand(40,155);
    particles.push({x,y,vx:Math.cos(a)*sp,vy:Math.sin(a)*sp,life:rand(0.18,0.36),color,r:rand(2.2,4.2)});
  }
}

function buildingAt(x,y,r=0){
  return buildings.some(b=>x+r>b.x && x-r<b.x+b.w && y+r>b.y && y-r<b.y+b.h);
}

function freeSpot(minFromPlayer=0,targetDistrict=null,allowRad=false){
  const maxR=allowRad?MAX_WORLD_R-45:ARENA_R-65;
  for(let i=0;i<280;i++){
    let x,y;
    if(targetDistrict){
      const a=rand(0,Math.PI*2);
      const rad=rand(Math.max(24,targetDistrict.r0+22),Math.min(maxR,targetDistrict.r1-22));
      x=CX+Math.cos(a)*rad;
      y=CY+Math.sin(a)*rad;
    }else{
      const a=rand(0,Math.PI*2),rad=rand(50,maxR);
      x=CX+Math.cos(a)*rad;y=CY+Math.sin(a)*rad;
    }
    if(insideWorld(x,y,28) && !buildingAt(x,y,24) && dist({x,y},player)>=minFromPlayer){
      return{x,y};
    }
  }
  return clampToWorld(player.x+rand(-220,220),player.y+rand(-220,220),40);
}

function addStructure(x,y,type){
  const c=clampToWorld(x,y,70);
  structures.push({x:c.x,y:c.y,type});
}

function makeWorld(){
  buildings=[];trees=[];terminals=[];crates=[];anomalies=[];structures=[];

  for(let dIdx=0;dIdx<districts.length;dIdx++){
    const d=districts[dIdx];
    const midR=(d.r0+d.r1)*0.5;
    const span=Math.max(90,d.r1-d.r0);
    const count=Math.min(36,8+dIdx*4);
    for(let i=0;i<count;i++){
      const baseAngle=(i/count)*Math.PI*2 + (dIdx%2)*0.16;
      const deg=Math.abs(Math.sin(baseAngle*2));
      if(deg<0.24)continue;
      const bx=CX+Math.cos(baseAngle)*midR;
      const by=CY+Math.sin(baseAngle)*midR;
      const bw=clamp(span*0.26,46,104),bh=clamp(span*0.26,46,104);
      const x=bx-bw/2,y=by-bh/2;
      if(dist({x:bx,y:by},{x:CX,y:CY})>95 && radialDist(bx,by)<=ARENA_R-bw && dist({x:bx,y:by},player)>120){
        buildings.push({x,y,w:bw,h:bh,height:rand(12,24),dId:d.id});
      }
    }

    const actCount=2+dIdx*2;
    for(let aIdx=0;aIdx<actCount;aIdx++){
      const ang=(aIdx/actCount)*Math.PI*2 + dIdx*0.45;
      const rad=clamp(midR+rand(-span*0.22,span*0.22),d.r0+26,d.r1-26);
      const pos=clampToWorld(CX+Math.cos(ang)*rad,CY+Math.sin(ang)*rad,45);
      if(!buildingAt(pos.x,pos.y,24)){
        terminals.push({x:pos.x,y:pos.y,active:false,dId:d.id});
      }
      const cPos=clampToWorld(CX+Math.cos(ang+0.35)*rad,CY+Math.sin(ang+0.35)*rad,40);
      if(!buildingAt(cPos.x,cPos.y,20)){
        crates.push({x:cPos.x,y:cPos.y,opened:false,dId:d.id,pulse:rand(0,6.28)});
      }
      if(d.id>=2 && aIdx<Math.ceil(d.id*0.75)){
        const fPos=clampToWorld(CX+Math.cos(ang-0.35)*rad,CY+Math.sin(ang-0.35)*rad,55);
        if(!buildingAt(fPos.x,fPos.y,28)){
          anomalies.push({x:fPos.x,y:fPos.y,r:46,cleared:false,dId:d.id,pulse:rand(0,6.28)});
        }
      }
    }

    if(dIdx>0 && dIdx%2===0){
      const sAng=dIdx*1.1;
      addStructure(CX+Math.cos(sAng)*midR,CY+Math.sin(sAng)*midR,dIdx===2?'hospital':'shelter');
    }
  }

  for(let i=0;i<560;i++){
    const p=freeSpot(55,null,true);
    trees.push({...p,r:rand(10,17)});
  }

  addStructure(CX-42,CY-42,'base');
}

const MOB_DATA={
  infectado:{hp:46,speed:60,r:13,dmg:8,xp:13,coins:11,color:'#83a66c',kind:'zombie'},
  corredor:{hp:36,speed:115,r:10,dmg:7,xp:18,coins:15,color:'#d4b66a',kind:'zombie'},
  bruto:{hp:160,speed:42,r:20,dmg:17,xp:40,coins:28,color:'#a75d59',kind:'zombie'},
  mutante:{hp:112,speed:80,r:16,dmg:14,xp:32,coins:24,color:'#7fbd83',kind:'zombie'},
  elite:{hp:215,speed:82,r:17,dmg:16,xp:58,coins:40,color:'#b78aff',kind:'zombie'},
  sombrio:{hp:150,speed:118,r:13,dmg:18,xp:70,coins:46,color:'#657cbb',kind:'zombie'},
  demonio:{hp:135,speed:88,r:16,dmg:16,xp:52,coins:36,color:'#d65b4d',kind:'demon'},
  anjo:{hp:170,speed:90,r:15,dmg:15,xp:60,coins:42,color:'#e5d38a',kind:'angel'},
  arcanjo:{hp:250,speed:94,r:19,dmg:21,xp:90,coins:60,color:'#a78bff',kind:'angel'},
  abissal:{hp:295,speed:102,r:20,dmg:25,xp:120,coins:78,color:'#9a61c9',kind:'abyss'},
  wyrm:{hp:275,speed:110,r:18,dmg:24,xp:140,coins:94,color:'#38d9c0',kind:'wyrm'},
  golem:{hp:385,speed:52,r:23,dmg:29,xp:155,coins:104,color:'#8fa3b0',kind:'golem'},
  sentinela:{hp:245,speed:96,r:16,dmg:23,xp:145,coins:98,color:'#60a5fa',kind:'sentinel'},
  espectro:{hp:260,speed:120,r:15,dmg:27,xp:180,coins:122,color:'#f472b6',kind:'spectre'}
};

function spawnEnemy(forceType,customPos=null,isBoss=false,customDistrict=null,allowRad=false){
  const d=customDistrict||districtAt(player.x,player.y);
  const pool=d.mobs;
  const type=forceType||pool[Math.floor(Math.random()*pool.length)];
  const b=MOB_DATA[type]||MOB_DATA.infectado;
  const lvScale=1+(player.level-1)*0.06;
  const diff=d.diffMult;
  const rMult=d.rewardMult;
  const nightBuff=isNight()?1.25:(isDarkOrStorm()?1.12:1.0);

  if(isBoss){
    const pos=customPos||freeSpot(240,d,allowRad);
    const bossHp=(920+player.level*85)*diff*0.82*nightBuff;
    enemies.push({
      id:++enemyId,x:pos.x,y:pos.y,r:44,hp:bossHp,maxHp:bossHp,
      speed:(38+d.id*3.5)*(isNight()?1.2:1),damage:Math.round((22+d.id*3.5)*diff*0.65*nightBuff),
      xp:Math.round(250*rMult),coins:Math.round(170*rMult),
      color:d.bossColor,type:d.boss,kind:'boss',boss:true,
      aggro:true,alertRange:620,hit:0,attack:0,dId:d.id
    });
    return;
  }

  const pos=customPos||freeSpot(150,d,allowRad);
  enemies.push({
    id:++enemyId,x:pos.x,y:pos.y,r:b.r,
    hp:Math.round(b.hp*lvScale*diff*nightBuff),
    maxHp:Math.round(b.hp*lvScale*diff*nightBuff),
    speed:(b.speed+d.id*3.5)*(isNight()?1.22:(isDarkOrStorm()?1.1:1)),
    damage:Math.round(b.dmg*(0.75+diff*0.48)*nightBuff),
    xp:Math.round(b.xp*rMult),
    coins:Math.round(b.coins*rMult),
    color:b.color,type,kind:b.kind,boss:false,
    aggro:false,alertRange:(isNight()?350:285),hit:0,attack:0,dId:d.id
  });
}

function nearestEnemy(radius=290,fromAngle=null){
  let best=null,bestScore=Infinity;
  for(const e of enemies){
    if(e.hp<=0)continue;
    const d=dist(player,e);
    if(d>radius)continue;
    let score=d;
    if(fromAngle!==null){
      const ea=Math.atan2(e.y-player.y,e.x-player.x);
      let diff=Math.abs(Math.atan2(Math.sin(ea-fromAngle),Math.cos(ea-fromAngle)));
      if(diff>0.85)continue;
      score=d*(1+diff*1.2);
    }
    if(score<bestScore){bestScore=score;best=e;}
  }
  return best;
}

function weaponDmg(w){
  return Math.round(w.damage*player.damage*(1+(w.level-1)*0.18));
}

function districtActivitiesSummary(d){
  const terms=terminals.filter(t=>t.dId===d.id);
  const doneTerms=terms.filter(t=>t.active).length;
  const dCrates=crates.filter(c=>c.dId===d.id);
  const doneCrates=dCrates.filter(c=>c.opened).length;
  const dAnom=anomalies.filter(a=>a.dId===d.id);
  const doneAnom=dAnom.filter(a=>a.cleared).length;
  return {
    done:doneTerms+doneCrates+doneAnom,
    total:terms.length+dCrates.length+dAnom.length
  };
}

function updateUI(){
  const needed=player.level*65;
  document.getElementById('level').textContent=`Nível ${player.level} · XP ${player.xp}/${needed}`;
  document.getElementById('healthFill').style.width=clamp(player.hp/player.maxHp*100,0,100)+'%';
  document.getElementById('healthText').textContent=Math.ceil(player.hp)+' / '+player.maxHp;
  document.getElementById('xpFill').style.width=clamp(player.xp/needed*100,0,100)+'%';
  document.getElementById('shieldFill').style.width=clamp(player.shield/player.maxShield*100,0,100)+'%';
  document.getElementById('money').textContent=`🪙 ${player.money} · 🏆 ${player.trophies}`;
  const droneOn=player.drone && unlockedSkills.drone;
  document.getElementById('allies').textContent='Aliados: '+soldiers.length+(droneOn?' · Drone':'')+(player.helicopter?' · Heli':'');

  const p=currentPhase(),w=currentWeather(),wp=weapons[weaponIndex],d=districtAt(player.x,player.y);
  const buffTag=isNight()?' (+FORÇA)':(isDarkOrStorm()?' (+CLIMA)':'');
  document.getElementById('envStatus').textContent=`${p.icon} ${p.label}${buffTag} · ${w.icon} ${w.label}`;
  document.getElementById('weaponName').textContent=wp.name;
  document.getElementById('weaponSub').textContent=`Nv.${wp.level} · Dano ${weaponDmg(wp)}`;
  document.getElementById('aimBadge').textContent=autoAimAssist?'🎯 AUTO-MIRA: ON':'🎯 MIRA LIVRE';

  const rDist=radialDist(player.x,player.y);
  const inRad=rDist>ARENA_R;
  document.getElementById('district').textContent=inRad
    ?`☢ ZONA RADIOATIVA (+${Math.round(rDist-ARENA_R)}m)`
    :`D${d.id} · ${d.name} · ${d.rewardMult.toFixed(2).replace(/\.00$/,'.0')}x`;

  const act=districtActivitiesSummary(d);
  document.getElementById('activityHud').textContent=`Atividades D${d.id}: ${act.done}/${act.total} · Mobs: ${enemies.length}`;
  document.getElementById('radWarning').style.display=inRad?'block':'none';
  refreshSkillButtons();
}

function refreshSkillButtons(){
  const labels={
    drone:'🤖 Drone',
    shield:'🛡️ Escudo',
    heal:'💚 Curar',
    dash:'💨 Impulso',
    pulse:'⚡ Pulso'
  };
  for(const btn of document.querySelectorAll('#skills button[data-skill]')){
    const sk=btn.dataset.skill;
    btn.textContent=(unlockedSkills[sk]?'':'🔒 ')+labels[sk];
    btn.style.opacity=unlockedSkills[sk]?'1':'0.68';
  }
}

function triggerEvent(level){
  eventActive=true;
  cycleEnvironment(true);
  const d=districtAt(player.x,player.y);
  document.getElementById('eventBanner').style.display='block';
  notify(`EVENTO NÍVEL ${level}! Chefão ${d.boss} apareceu!`);
  const center=clampToWorld(player.x+rand(-150,150),player.y+rand(-150,150),160);
  for(let i=0;i<7;i++){
    const a=i*Math.PI*2/7;
    const gp=clampToWorld(center.x+Math.cos(a)*95,center.y+Math.sin(a)*95,60);
    spawnEnemy(d.mobs[i%d.mobs.length],gp,false,d,true);
  }
  spawnEnemy(d.boss,center,true,d,true);
}

function gainXP(n){
  player.xp+=n;
  let needed=player.level*65;
  while(player.xp>=needed){
    player.xp-=needed;
    player.level++;
    player.maxHp+=8;
    player.hp=Math.min(player.maxHp,player.hp+25);
    player.maxShield+=6;
    playTone(540,0.18,'triangle',0.07,220);
    notify('Nível '+player.level+' alcançado!');
    if(player.level%10===0 && !eventActive)triggerEvent(player.level);
    needed=player.level*65;
  }
  updateUI();
}

function switchWeapon(){
  const owned=weapons.map((w,i)=>w.owned?i:-1).filter(i=>i>=0);
  if(owned.length<2){notify('Compre outra arma na loja');return}
  weaponIndex=owned[(owned.indexOf(weaponIndex)+1)%owned.length];
  playTone(420,0.08,'sine',0.05,120);
  updateUI();
  notify('Arma: '+weapons[weaponIndex].name);
}

function shoot(){
  if(isPaused())return;
  const now=performance.now(),w=weapons[weaponIndex];
  if(now-lastShot<w.rate)return;

  let a=player.angle;
  if(aimStick.active){
    a=Math.atan2(aimStick.y,aimStick.x);
    if(autoAimAssist){
      const assisted=nearestEnemy(w.range+35,a);
      if(assisted)a=Math.atan2(assisted.y-player.y,assisted.x-player.x);
    }
  }else if(pointerAim.active){
    const wx=pointerAim.x+camera.x,wy=pointerAim.y+camera.y;
    a=Math.atan2(wy-player.y,wx-player.x);
    if(autoAimAssist){
      const assisted=nearestEnemy(w.range+35,a);
      if(assisted)a=Math.atan2(assisted.y-player.y,assisted.x-player.x);
    }
  }else if(autoAimAssist){
    const target=nearestEnemy(w.range);
    if(!target)return;
    a=Math.atan2(target.y-player.y,target.x-player.x);
  }

  lastShot=now;
  player.angle=a;
  const dmg=weaponDmg(w);
  playTone(w.name==='Energia'?680:310,0.07,w.name==='Energia'?'sawtooth':'square',0.04,-140);

  if(w.name==='Escopeta'){
    for(let s=-1;s<=1;s++){
      const sa=a+s*0.14;
      bullets.push({x:player.x+Math.cos(sa)*18,y:player.y+Math.sin(sa)*18,vx:Math.cos(sa)*620,vy:Math.sin(sa)*620,damage:dmg,color:w.color,life:w.range/620});
    }
  }else{
    bullets.push({x:player.x+Math.cos(a)*19,y:player.y+Math.sin(a)*19,vx:Math.cos(a)*660,vy:Math.sin(a)*660,damage:dmg,color:w.color,life:w.range/660});
  }
}

function spawnPickup(x,y,type,amount=1){
  const c=clampToWorld(x,y,24);
  pickups.push({x:c.x,y:c.y,type,amount,pulse:rand(0,Math.PI*2)});
}

function collect(dt){
  for(let i=pickups.length-1;i>=0;i--){
    const p=pickups[i],d=dist(player,p);
    p.pulse+=dt*6;
    if(d<player.magnet+80){
      const a=Math.atan2(player.y-p.y,player.x-p.x);
      const spd=350+Math.max(0,(player.magnet+80-d))*3.2;
      p.x+=Math.cos(a)*spd*dt;
      p.y+=Math.sin(a)*spd*dt;
    }
    if(d<34){
      if(p.type==='coin'){
        const val=p.amount||10;
        player.money+=val;
        addFloat(player.x,player.y-18,'+'+val+' 🪙','#ffd86b',0.95);
        playTone(760,0.06,'sine',0.04,180);
      }else if(p.type==='med'){
        const heal=Math.min(player.maxHp-player.hp,28);
        player.hp=Math.min(player.maxHp,player.hp+28);
        addFloat(player.x,player.y-18,'+'+Math.ceil(heal)+' HP','#68f09c',0.95);
      }else if(p.type==='shield'){
        const sh=Math.min(player.maxShield-player.shield,35);
        player.shield=Math.min(player.maxShield,player.shield+35);
        addFloat(player.x,player.y-18,'+'+Math.ceil(sh)+' ESC','#75ddff',0.95);
      }else if(p.type==='crystal'){
        gainXP(22);
        addFloat(player.x,player.y-18,'+22 XP','#c49bff',0.95);
      }
      pickups.splice(i,1);
      updateUI();
    }
  }
}

function skill(s){
  if(isPaused())return;
  if(!unlockedSkills[s]){
    notify('Habilidade bloqueada! Compre na LOJA > SKILLS.');
    return;
  }
  const lvMult=1+(skillLevels[s]-1)*0.2;
  if(s==='drone'){
    player.drone=true;
    player.droneAngle+=1.3;
    addBurst(player.x,player.y,'#67e6e0',6);
    notify('Drone de apoio ativo');
  }else if(s==='shield'){
    const amt=Math.round(65*lvMult);
    player.shield=Math.min(player.maxShield,player.shield+amt);
    addFloat(player.x,player.y-22,'+'+amt+' ESCUDO','#75ddff',1.05);
    notify('Escudo reforçado');
  }else if(s==='heal'){
    const amt=Math.round(42*lvMult);
    player.hp=Math.min(player.maxHp,player.hp+amt);
    addFloat(player.x,player.y-22,'+'+amt+' VIDA','#68f09c',1.05);
    notify('Vida recuperada');
  }else if(s==='dash'){
    const a=player.angle;
    const rawX=player.x+Math.cos(a)*155,rawY=player.y+Math.sin(a)*155;
    const c=clampToWorld(rawX,rawY,22);
    if(!buildingAt(c.x,c.y,player.r)){player.x=c.x;player.y=c.y;}
    player.inv=0.6;
    addBurst(player.x,player.y,'#9beeff',8);
    notify('Impulso!');
  }else if(s==='pulse'){
    let hits=0;
    const pdmg=Math.round(75*player.damage*lvMult);
    for(const e of enemies){
      if(e.hp>0 && dist(player,e)<235){
        e.hp-=pdmg;e.hit=0.22;e.aggro=true;hits++;
        addFloat(e.x,e.y-e.r-8,'-'+pdmg,'#9beeff',1.05);
        addBurst(e.x,e.y,'#75ddff',5);
      }
    }
    notify('Pulso elétrico: '+hits+' atingidos');
  }
  updateUI();
}

function interactNearby(){
  if(isPaused())return;
  let acted=false;

  for(const t of terminals){
    if(!t.active && dist(player,t)<82){
      const d=districts[t.dId-1]||districts[0];
      const reward=Math.round(45*d.rewardMult);
      t.active=true;
      player.money+=reward;
      gainXP(Math.round(35*d.rewardMult));
      addFloat(player.x,player.y-22,'+'+reward+' 🪙','#ffd86b',1.05);
      notify(`Terminal D${t.dId} ativado: +${reward} moedas`);
      acted=true;
      break;
    }
  }

  if(!acted){
    for(const c of crates){
      if(!c.opened && dist(player,c)<74){
        const d=districts[c.dId-1]||districts[0];
        const coins=Math.round(30*d.rewardMult);
        c.opened=true;
        spawnPickup(c.x+rand(-12,12),c.y+rand(-12,12),'coin',coins);
        spawnPickup(c.x+rand(-12,12),c.y+rand(-12,12),'shield',1);
        addFloat(c.x,c.y-18,'SUPRIMENTOS!','#ffe27a',1);
        notify(`Caixa de suprimentos D${c.dId} aberta!`);
        acted=true;
        break;
      }
    }
  }

  if(!acted){
    for(const a of anomalies){
      if(!a.cleared && dist(player,a)<88){
        const d=districts[a.dId-1]||districts[0];
        const bonus=Math.round(85*d.rewardMult);
        a.cleared=true;
        player.money+=bonus;
        gainXP(Math.round(70*d.rewardMult));
        addBurst(a.x,a.y,d.accent,14);
        addFloat(a.x,a.y-24,'FENDA SELADA +'+bonus+' 🪙',d.accent,1.1);
        for(let i=0;i<3;i++){
          const gp=clampToWorld(a.x+rand(-70,70),a.y+rand(-70,70),40);
          spawnEnemy(d.mobs[i%d.mobs.length],gp,false,d,true);
        }
        notify(`Fenda D${a.dId} selada! +${bonus} moedas`);
        acted=true;
        break;
      }
    }
  }

  if(!acted){
    notify('Aproxime-se de um terminal, caixa ou fenda.');
  }
  updateUI();
}

const catalog={
  upgrades:[
    ['Dano reforçado','Aumenta dano de todas as armas em +14%.',100,'coin',()=>{player.damage+=0.14}],
    ['Vida máxima +25','Aumenta vida máxima e cura +25.',120,'coin',()=>{player.maxHp+=25;player.hp=Math.min(player.maxHp,player.hp+25)}],
    ['Escudo máximo +40','Aumenta escudo máximo e recarrega.',75,'coin',()=>{player.maxShield+=40;player.shield=player.maxShield}],
    ['Ímã avançado','Amplia o alcance para puxar drops.',90,'coin',()=>{player.magnet+=65}],
    ['Up arma atual','Aumenta o nível e dano da arma equipada.',140,'coin',()=>{weapons[weaponIndex].level++}],
    ['Rifle','Cadência rápida (Dano base 19).',85,'coin',()=>{weapons[1].owned=true}],
    ['Escopeta','3 tiros espalhados a curta distância (16x3).',135,'coin',()=>{weapons[2].owned=true}],
    ['Arma de energia','Disparo energético forte (Dano base 44).',230,'coin',()=>{weapons[3].owned=true}]
  ],
  skills:[
    ['Desbloquear Drone','Libera o Drone tático de apoio (Tecla 1).',120,'coin',()=>{unlockedSkills.drone=true;skillLevels.drone++;player.drone=true}],
    ['Desbloquear Escudo','Libera recarga rápida de escudo (Tecla 2).',80,'coin',()=>{unlockedSkills.shield=true;skillLevels.shield++}],
    ['Desbloquear Curar','Libera cura imediata em campo (Tecla 3).',90,'coin',()=>{unlockedSkills.heal=true;skillLevels.heal++}],
    ['Desbloquear Impulso','Libera avanço rápido com invulnerabilidade (Tecla 4).',105,'coin',()=>{unlockedSkills.dash=true;skillLevels.dash++}],
    ['Desbloquear Pulso','Libera choque elétrico em área (Tecla 5).',135,'coin',()=>{unlockedSkills.pulse=true;skillLevels.pulse++}]
  ],
  support:[
    ['Drone de combate','Ativa o drone e melhora seu dano.',170,'coin',()=>{unlockedSkills.drone=true;player.drone=true;player.droneLv++}],
    ['Up Drone (+18% dano)','Melhora o poder de fogo do drone.',150,'coin',()=>{unlockedSkills.drone=true;player.drone=true;player.droneLv++}],
    ['Helicóptero de apoio','Sobrevoa a área bombardeando inimigos.',380,'coin',()=>{player.helicopter=true}],
    ['Up Helicóptero','Aumenta o dano aéreo do helicóptero.',220,'coin',()=>{player.helicopter=true;player.heliLv++}],
    ['Recrutar soldado','Soldado aliado acompanha e atira.',190,'coin',()=>{soldiers.push({x:player.x+rand(-35,35),y:player.y+rand(-35,35),cool:0})}],
    ['Up Soldados','Melhora o dano de todos os soldados.',160,'coin',()=>{player.soldierLv++}],
    ['Posto médico','Cria um posto que cura na proximidade.',175,'coin',()=>{addStructure(player.x+75,player.y+45,'hospital')}],
    ['Abrigo seguro','Cria abrigo de apoio tático.',165,'coin',()=>{addStructure(player.x+65,player.y-55,'shelter')}],
    ['Equipe de patrulha','Recruta 3 soldados aliados.',410,'coin',()=>{for(let i=0;i<3;i++)soldiers.push({x:player.x+rand(-55,55),y:player.y+rand(-55,55),cool:0})}]
  ],
  trophy:[
    ['Armadura do campeão','+65 vida máxima e restaura vida.',2,'trophy',()=>{player.maxHp+=65;player.hp=player.maxHp}],
    ['Núcleo do Abismo','+38% de dano geral permanente.',3,'trophy',()=>{player.damage+=0.38}],
    ['Arsenal lendário','+3 níveis na arma equipada.',2,'trophy',()=>{weapons[weaponIndex].level+=3}],
    ['Escudo celestial','+85 escudo máximo e recarrega.',2,'trophy',()=>{player.maxShield+=85;player.shield=player.maxShield}],
    ['Esquadrão de elite','+2 soldados e melhora drone/heli.',3,'trophy',()=>{unlockedSkills.drone=true;player.drone=true;player.droneLv++;player.helicopter=true;player.heliLv++;for(let i=0;i<2;i++)soldiers.push({x:player.x+rand(-45,45),y:player.y+rand(-45,45),cool:0})}]
  ]
};

function openShop(tab=shopTab){
  shopTab=tab;
  document.getElementById('skills').style.display='none';
  fireHeld=false;
  pointerAim.down=false;
  const box=document.getElementById('shopItems');
  box.innerHTML='';
  for(const b of document.querySelectorAll('[data-tab]')){
    b.style.background=b.dataset.tab===tab?'#568b69':'#30483b';
  }
  for(const [name,desc,cost,currency,action] of catalog[tab]){
    const row=document.createElement('div');
    row.className='shopItem';
    const info=document.createElement('div');
    const btn=document.createElement('button');
    info.innerHTML='<b>'+name+'</b><br><span style="color:#b7c9bc">'+desc+'</span><br><b>'+(currency==='coin'?'🪙 ':'🏆 ')+cost+'</b>';
    btn.textContent='COMPRAR';
    const already=(name==='Rifle'&&weapons[1].owned)||(name==='Escopeta'&&weapons[2].owned)||(name==='Arma de energia'&&weapons[3].owned);
    if(already){btn.disabled=true;btn.textContent='ADQUIRIDO'}
    btn.onclick=()=>{
      const funds=currency==='coin'?player.money:player.trophies;
      if(funds<cost){notify(currency==='coin'?'Moedas insuficientes':'Troféus insuficientes');return}
      if(currency==='coin')player.money-=cost;else player.trophies-=cost;
      action();
      playTone(620,0.1,'triangle',0.06,180);
      updateUI();
      notify(name+' adquirido!');
      openShop(tab);
    };
    row.append(info,btn);
    box.append(row);
  }
  const titles={
    upgrades:'Armas e Melhorias (Jogo Pausado)',
    skills:'Habilidades Desbloqueáveis (Jogo Pausado)',
    support:'Apoio e Estruturas (Jogo Pausado)',
    trophy:'Troféus (Jogo Pausado)'
  };
  document.getElementById('panelTitle').textContent=titles[tab]||'Loja (Jogo Pausado)';
  document.getElementById('panelDesc').textContent=`Saldo: 🪙 ${player.money} · 🏆 ${player.trophies}. O jogo fica pausado enquanto o menu está aberto.`;
  document.getElementById('modal').style.display='flex';
}

function openDistricts(){
  document.getElementById('skills').style.display='none';
  fireHeld=false;
  pointerAim.down=false;
  const box=document.getElementById('shopItems');
  box.innerHTML='';
  for(const d of districts){
    const act=districtActivitiesSummary(d);
    const row=document.createElement('div');
    row.className='shopItem';
    row.style.display='block';
    row.innerHTML=`<b>D${d.id} · ${d.name} (${d.rewardMult.toFixed(2).replace(/\.00$/,'.0')}x · Risco ${d.diffMult.toFixed(2)}x)</b><br><span style="color:#b7c9bc">${d.desc}</span><br><span style="color:#c5e8d4">Atividades: ${act.done}/${act.total} · Limite mobs: ${d.spawnCap}</span><br><span style="color:#d7e8dd">Criaturas: ${d.mobs.join(', ')}</span><br><span style="color:#ffd77b">Chefão: ${d.boss}</span>`;
    box.append(row);
  }
  const radRow=document.createElement('div');
  radRow.className='shopItem';
  radRow.style.display='block';
  radRow.innerHTML=`<b>☢ Zona Radioativa Externa (Além de ${ARENA_R}m até ${MAX_WORLD_R}m)</b><br><span style="color:#b7c9bc">Sem parede sólida: você pode avançar para fora, mas recebe dano periódico crescente quanto mais se afasta da borda.</span>`;
  box.append(radRow);
  document.getElementById('panelTitle').textContent='7 Distritos Conectados (Jogo Pausado)';
  document.getElementById('panelDesc').textContent='Do centro (D1) até a borda externa (D7), todos os distritos são conectados por avenidas radiais e anéis.';
  document.getElementById('modal').style.display='flex';
}

function movePlayer(dx,dy,dt){
  let len=Math.hypot(dx,dy);
  if(len>1){dx/=len;dy/=len}
  const nx=dx*player.speed*dt,ny=dy*player.speed*dt;
  const tx=clampToWorld(player.x+nx,player.y,player.r+4);
  if(!buildingAt(tx.x,tx.y,player.r)){player.x=tx.x;player.y=tx.y;}
  const ty=clampToWorld(player.x,player.y+ny,player.r+4);
  if(!buildingAt(ty.x,ty.y,player.r)){player.y=ty.y;}
  if(len>0.1 && !aimStick.active && !pointerAim.active && (!autoAimAssist || !nearestEnemy(weapons[weaponIndex].range))){
    player.angle=Math.atan2(dy,dx);
  }
}

function damagePlayer(n,bypassInv=false){
  if(!bypassInv && player.inv>0)return;
  let rem=n;
  if(player.shield>0){
    const abs=Math.min(player.shield,rem);
    player.shield-=abs;rem-=abs;
  }
  if(rem>0){
    player.hp-=rem;
    addFloat(player.x,player.y-20,'-'+Math.ceil(rem),bypassInv?'#9eff66':'#ff7070',1);
  }
  if(!bypassInv)player.inv=0.25;
}

function update(dt){
  if(isPaused())return;

  // Rotores animados continuamente no drone e helicóptero
  player.rotorAngle+=dt*24;

  for(const c of crates)if(!c.opened)c.pulse+=dt*3;
  for(const a of anomalies)if(!a.cleared)a.pulse+=dt*3.5;

  // Ciclo dinâmico de tempo e clima (Dia, Crepúsculo, Noite, Amanhecer + Limpo, Neblina, Chuva, Tempestade)
  envClock+=dt;
  if(envClock>=26){
    envClock=0;
    cycleEnvironment(false);
  }
  fogAlpha+=(currentWeather().fog-fogAlpha)*Math.min(1,dt*1.5);

  const w=currentWeather();
  if(w.rain>0){
    for(const r of rainDrops){
      r.x+=r.drift*dt;
      r.y+=r.spd*dt;
      if(r.y>H+20 || r.x<-30){
        r.x=rand(0,W+90);
        r.y=rand(-40,-8);
      }
    }
  }
  if(w.id==='storm'){
    lightningTimer-=dt;
    if(lightningTimer<=0){
      lightningTimer=rand(5.5,11);
      lightningAlpha=0.38;
      playTone(110,0.28,'sawtooth',0.04,-55);
    }
  }
  lightningAlpha=Math.max(0,lightningAlpha-dt*1.8);

  let dx=(keys.d||keys.arrowright?1:0)-(keys.a||keys.arrowleft?1:0);
  let dy=(keys.s||keys.arrowdown?1:0)-(keys.w||keys.arrowup?1:0);
  if(stick.active){dx=stick.x;dy=stick.y}
  movePlayer(dx,dy,dt);

  if(aimStick.active){
    player.angle=Math.atan2(aimStick.y,aimStick.x);
    shoot();
  }else if(pointerAim.active){
    const wx=pointerAim.x+camera.x,wy=pointerAim.y+camera.y;
    player.angle=Math.atan2(wy-player.y,wx-player.x);
  }

  if(fireHeld || pointerAim.down || keys[' '])shoot();

  // Zona Radioativa externa transitável além de ARENA_R com dano periódico crescente
  const rDist=radialDist(player.x,player.y);
  if(rDist>ARENA_R){
    const excess=rDist-ARENA_R;
    const radFactor=1+excess/380;
    player.radTick+=dt;
    if(Math.random()<dt*11){
      const a=rand(0,Math.PI*2),rad=rand(18,75);
      particles.push({x:player.x+Math.cos(a)*rad,y:player.y+Math.sin(a)*rad,vx:rand(-20,20),vy:rand(-42,-16),life:0.45,color:'#9eff66',r:rand(2.4,4.4)});
    }
    if(player.radTick>=0.65){
      player.radTick=0;
      const radDmg=Math.max(5,Math.round(5*radFactor));
      damagePlayer(radDmg,true);
    }
  }else{
    player.radTick=0;
  }

  for(const b of bullets){
    b.x+=b.vx*dt;b.y+=b.vy*dt;b.life-=dt;
    if(!insideWorld(b.x,b.y,4) || buildingAt(b.x,b.y,3)){b.life=0;continue;}
    for(const e of enemies){
      if(e.hp>0 && Math.hypot(e.x-b.x,e.y-b.y)<e.r+5){
        const dmg=Math.round(b.damage);
        e.hp-=dmg;e.hit=0.14;e.aggro=true;b.life=0;
        addFloat(e.x+rand(-8,8),e.y-e.r-6,'-'+dmg,e.boss?'#ffd966':'#fff2a6',e.boss?1.15:0.95);
        addBurst(b.x,b.y,b.color,4);
        break;
      }
    }
  }
  bullets=bullets.filter(b=>b.life>0);

  // Buffs noturnos e de clima escuro/tempestade nos inimigos
  const buffSpeedMult=isNight()?1.22:(isDarkOrStorm()?1.1:1.0);
  const buffDmgMult=isNight()?1.25:(isDarkOrStorm()?1.12:1.0);
  const alertRadiusMult=isNight()?1.25:1.05;

  for(const e of enemies){
    if(e.hp<=0)continue;
    const d=dist(player,e);
    if(d<=e.alertRange*alertRadiusMult){
      e.aggro=true;
    }else if(!e.boss && d>e.alertRange*alertRadiusMult*1.65){
      e.aggro=false;
    }

    if(e.aggro){
      if(d>e.r+player.r+5){
        const a=Math.atan2(player.y-e.y,player.x-e.x);
        const spd=e.speed*(e.boss?0.74:1)*buffSpeedMult;
        const stepX=Math.cos(a)*spd*dt,stepY=Math.sin(a)*spd*dt;
        const cx=clampToWorld(e.x+stepX,e.y,e.r);
        if(!buildingAt(cx.x,cx.y,e.r)){e.x=cx.x;e.y=cx.y;}
        const cy=clampToWorld(e.x,e.y+stepY,e.r);
        if(!buildingAt(cy.x,cy.y,e.r)){e.y=cy.y;}
      }else{
        e.attack-=dt;
        if(e.attack<=0){
          damagePlayer(Math.round(e.damage*buffDmgMult));
          e.attack=e.boss?0.62:0.85;
        }
      }
    }
    e.hit=Math.max(0,e.hit-dt);
  }

  for(let i=0;i<soldiers.length;i++){
    const s=soldiers[i],d=dist(player,s);
    if(d>68){
      const a=Math.atan2(player.y-s.y,player.x-s.x);
      const c=clampToWorld(s.x+Math.cos(a)*125*dt,s.y+Math.sin(a)*125*dt,16);
      if(!buildingAt(c.x,c.y,8)){s.x=c.x;s.y=c.y;}
    }
    s.cool-=dt;
    if(s.cool<=0){
      const target=enemies.find(e=>e.hp>0 && dist(s,e)<205);
      if(target){
        const sdmg=Math.round(15*(1+(player.soldierLv-1)*0.22));
        target.hp-=sdmg;target.hit=0.12;target.aggro=true;s.cool=0.7;
        addFloat(target.x,target.y-target.r-8,'-'+sdmg,'#8ef5b0',0.88);
        addBurst(target.x,target.y,'#6bd49a',3);
      }
    }
  }

  if(player.drone && unlockedSkills.drone){
    player.droneAngle+=dt*2.1;
    const target=nearestEnemy(275);
    if(target && Math.random()<dt*2.1){
      const a=Math.atan2(target.y-player.y,target.x-player.x);
      const ddmg=Math.max(6,Math.round(9*(1+(player.droneLv-1)*0.18)));
      bullets.push({x:player.x+Math.cos(a)*36,y:player.y+Math.sin(a)*36,vx:Math.cos(a)*620,vy:Math.sin(a)*620,damage:ddmg,color:'#67e6e0',life:0.42});
    }
  }
  if(player.helicopter){
    player.droneAngle+=dt*1.2;
    const target=nearestEnemy(350);
    if(target && Math.random()<dt*1.6){
      const hdmg=Math.round(18*(1+(player.heliLv-1)*0.28));
      target.hp-=hdmg;target.hit=0.15;target.aggro=true;
      addFloat(target.x,target.y-target.r-10,'-'+hdmg,'#f7dc84',0.95);
      addBurst(target.x,target.y,'#f2d27c',5);
    }
  }

  const dead=enemies.filter(e=>e.hp<=0);
  for(const e of dead){
    gainXP(e.xp);
    addFloat(e.x,e.y-6,'+'+e.xp+' XP','#8cd4ff',0.85);
    if(e.boss){
      player.trophies+=1;
      eventActive=false;
      document.getElementById('eventBanner').style.display='none';
      cycleEnvironment(true);
      playTone(880,0.22,'triangle',0.08,260);
      notify('🏆 CHEFÃO DERROTADO! +1 TROFÉU!');
    }
    spawnPickup(e.x+rand(-10,10),e.y+rand(-10,10),'coin',e.coins);
    if(Math.random()<0.18)spawnPickup(e.x+rand(-14,14),e.y+rand(-14,14),'med',1);
    if(Math.random()<0.14)spawnPickup(e.x+rand(-14,14),e.y+rand(-14,14),'shield',1);
    if(Math.random()<0.16)spawnPickup(e.x+rand(-14,14),e.y+rand(-14,14),'crystal',1);
  }
  enemies=enemies.filter(e=>e.hp>0);

  collect(dt);
  player.inv=Math.max(0,player.inv-dt);

  for(const p of particles){
    p.x+=p.vx*dt;p.y+=p.vy*dt;p.life-=dt;
  }
  particles=particles.filter(p=>p.life>0);

  for(const ft of floatTexts){
    ft.y-=32*dt;ft.life-=dt;
  }
  floatTexts=floatTexts.filter(ft=>ft.life>0);

  const curDist=districtAt(player.x,player.y);
  if(!eventActive && performance.now()-lastSpawn>curDist.spawnMs && enemies.length<curDist.spawnCap){
    spawnEnemy(null,null,false,curDist,rDist>ARENA_R-180);
    lastSpawn=performance.now();
  }

  if(player.hp<=0){
    player.hp=0;gameOver=true;fireHeld=false;pointerAim.down=false;
    document.getElementById('start').style.display='flex';
    document.querySelector('#start h1').textContent='FIM DE JOGO';
    document.querySelectorAll('#startBox p')[1].textContent=`Você alcançou o nível ${player.level}, 🪙 ${player.money} moedas e 🏆 ${player.trophies} troféus.`;
    document.getElementById('play').textContent='RECOMEÇAR';
  }
  updateUI();
}

function drawArena(){
  ctx.fillStyle='#070d0b';
  ctx.fillRect(0,0,WORLD,WORLD);

  // Zona Radioativa externa transitável além de ARENA_R até MAX_WORLD_R
  const radGrad=ctx.createRadialGradient(CX,CY,ARENA_R-80,CX,CY,MAX_WORLD_R);
  radGrad.addColorStop(0,'rgba(98,214,68,0.0)');
  radGrad.addColorStop(0.22,'rgba(116,232,74,0.18)');
  radGrad.addColorStop(0.72,'rgba(214,178,56,0.24)');
  radGrad.addColorStop(1,'rgba(118,225,58,0.46)');
  ctx.beginPath();
  ctx.arc(CX,CY,MAX_WORLD_R,0,Math.PI*2);
  ctx.fillStyle=radGrad;
  ctx.fill();

  // 7 distritos concêntricos conectados
  for(let i=districts.length-1;i>=0;i--){
    const d=districts[i];
    const grad=ctx.createRadialGradient(CX,CY,d.r0,CX,CY,d.r1);
    grad.addColorStop(0,i%2===0?d.ground:d.ring);
    grad.addColorStop(1,i%2===0?d.ring:d.ground);
    ctx.beginPath();
    ctx.arc(CX,CY,d.r1,0,Math.PI*2);
    ctx.fillStyle=grad;
    ctx.fill();

    // Piso RPG 2.5D em camadas de ladrilhos
    ctx.save();
    ctx.beginPath();
    ctx.arc(CX,CY,d.r1,0,Math.PI*2);
    if(d.r0>0){
      ctx.arc(CX,CY,d.r0,0,Math.PI*2,true);
    }
    ctx.clip();

    const tile=84;
    const startX=Math.max(CX-d.r1,Math.floor((camera.x-40)/tile)*tile);
    const endX=Math.min(CX+d.r1,Math.ceil((camera.x+W+40)/tile)*tile);
    const startY=Math.max(CY-d.r1,Math.floor((camera.y-40)/tile)*tile);
    const endY=Math.min(CY+d.r1,Math.ceil((camera.y+H+40)/tile)*tile);

    ctx.strokeStyle='#ffffff0f';
    ctx.lineWidth=1.2;
    for(let gx=startX;gx<=endX;gx+=tile){
      ctx.beginPath();ctx.moveTo(gx,startY);ctx.lineTo(gx,endY);ctx.stroke();
    }
    for(let gy=startY;gy<=endY;gy+=tile){
      ctx.beginPath();ctx.moveTo(startX,gy);ctx.lineTo(endX,gy);ctx.stroke();
    }

    ctx.fillStyle=d.accent+'22';
    for(let gx=startX+tile/2;gx<endX;gx+=tile*2){
      for(let gy=startY+tile/2;gy<endY;gy+=tile*2){
        if(((Math.floor(gx/tile)+Math.floor(gy/tile))%2)===0){
          ctx.beginPath();
          ctx.moveTo(gx,gy-7);ctx.lineTo(gx+7,gy);ctx.lineTo(gx,gy+7);ctx.lineTo(gx-7,gy);
          ctx.closePath();ctx.fill();
        }
      }
    }
    ctx.restore();

    ctx.beginPath();
    ctx.arc(CX,CY,d.r1,0,Math.PI*2);
    ctx.lineWidth=5;
    ctx.strokeStyle=d.accent+'bb';
    ctx.stroke();

    ctx.save();
    ctx.beginPath();
    ctx.arc(CX,CY,d.r1-6,0,Math.PI*2);
    ctx.lineWidth=1.5;
    ctx.setLineDash([14,10]);
    ctx.strokeStyle='#ffffff35';
    ctx.stroke();
    ctx.restore();
  }

  // Avenidas radiais e anéis de conexão entre todos os distritos
  ctx.save();
  ctx.lineCap='round';
  for(let k=0;k<4;k++){
    const a=k*Math.PI/2;
    const x1=CX+Math.cos(a)*36,y1=CY+Math.sin(a)*36;
    const x2=CX+Math.cos(a)*(ARENA_R-26),y2=CY+Math.sin(a)*(ARENA_R-26);
    ctx.strokeStyle='#00000044';
    ctx.lineWidth=52;
    ctx.beginPath();ctx.moveTo(x1,y1);ctx.lineTo(x2,y2);ctx.stroke();

    ctx.strokeStyle='#ffffff1c';
    ctx.lineWidth=40;
    ctx.beginPath();ctx.moveTo(x1,y1);ctx.lineTo(x2,y2);ctx.stroke();

    ctx.setLineDash([28,18]);
    ctx.strokeStyle='#ffe99c42';
    ctx.lineWidth=2.5;
    ctx.beginPath();ctx.moveTo(x1,y1);ctx.lineTo(x2,y2);ctx.stroke();
    ctx.setLineDash([]);
  }
  for(let i=0;i<districts.length-1;i++){
    const connR=districts[i].r1;
    ctx.strokeStyle='#ffffff14';
    ctx.lineWidth=18;
    ctx.beginPath();ctx.arc(CX,CY,connR,0,Math.PI*2);ctx.stroke();
  }
  ctx.restore();

  // Medalhão central
  ctx.save();
  ctx.beginPath();ctx.arc(CX,CY,64,0,Math.PI*2);
  ctx.fillStyle='#ffffff10';ctx.fill();
  ctx.lineWidth=2.5;ctx.strokeStyle='#ffb47888';ctx.stroke();
  ctx.beginPath();ctx.arc(CX,CY,32,0,Math.PI*2);
  ctx.strokeStyle='#ffe29e66';ctx.stroke();
  ctx.restore();

  // Rótulos dos distritos e borda radioativa
  ctx.save();
  ctx.font='bold 14px Arial';
  ctx.textAlign='center';
  for(const d of districts){
    const midR=(d.r0+d.r1)*0.5;
    ctx.fillStyle='#00000077';
    ctx.fillText(`D${d.id} · ${d.name.toUpperCase()} · RISCO ${d.diffMult.toFixed(2)}x`,CX+1.5,CY-midR+9.5);
    ctx.fillStyle=d.accent+'cc';
    ctx.fillText(`D${d.id} · ${d.name.toUpperCase()} · RISCO ${d.diffMult.toFixed(2)}x`,CX,CY-midR+8);
  }
  ctx.fillStyle='#9eff66cc';
  ctx.fillText('☢ ZONA RADIOATIVA (SEM BARREIRA · DANO PROGRESSIVO)',CX,CY-ARENA_R-48);
  ctx.restore();

  ctx.save();
  ctx.beginPath();
  ctx.arc(CX,CY,ARENA_R,0,Math.PI*2);
  ctx.lineWidth=5;
  ctx.setLineDash([22,16]);
  ctx.strokeStyle='#9eff66aa';
  ctx.stroke();
  ctx.restore();
}

function visible(x,y,w,h){
  return x+w>camera.x-75 && y+h>camera.y-75 && x<camera.x+W+75 && y<camera.y+H+75;
}

function drawMobGraphic(e){
  ctx.save();
  ctx.translate(e.x,e.y);

  if(e.aggro || e.boss){
    ctx.strokeStyle=e.boss?'#ffd66b66':'#ff52524a';
    ctx.lineWidth=e.boss?3:1.8;
    ctx.beginPath();
    ctx.ellipse(0,e.r*0.55,e.r*1.18,e.r*0.58,0,0,Math.PI*2);
    ctx.stroke();
  }

  ctx.fillStyle='#00000088';
  ctx.beginPath();
  ctx.ellipse(2,e.r*0.74,e.r*1.08,e.r*0.46,0,0,Math.PI*2);
  ctx.fill();

  // Aura e destaque visual quando fortalecido à noite ou em clima escuro
  if(isDarkOrStorm()){
    ctx.strokeStyle=isNight()?'#ff6b6baa':'#ffaa6688';
    ctx.lineWidth=2.3;
    ctx.beginPath();
    ctx.arc(0,0,e.r+4.5,0,Math.PI*2);
    ctx.stroke();
  }

  const bodyCol=e.hit>0?'#ffffff':e.color;

  if(e.kind==='wyrm'){
    ctx.strokeStyle=bodyCol;ctx.lineWidth=8;ctx.lineCap='round';
    ctx.beginPath();ctx.moveTo(-e.r*1.05,e.r*0.24);ctx.quadraticCurveTo(0,-e.r*0.92,e.r*0.85,0);ctx.stroke();
    ctx.strokeStyle='#ffffff44';ctx.lineWidth=2;
    ctx.beginPath();ctx.moveTo(-e.r*0.8,e.r*0.1);ctx.quadraticCurveTo(0,-e.r*0.65,e.r*0.7,-e.r*0.1);ctx.stroke();
    ctx.fillStyle=bodyCol;ctx.beginPath();ctx.arc(e.r*0.55,0,e.r*0.7,0,Math.PI*2);ctx.fill();
  }else if(e.kind==='golem'){
    ctx.fillStyle=bodyCol;
    ctx.beginPath();ctx.roundRect(-e.r,-e.r,e.r*2,e.r*2,7);ctx.fill();
    ctx.strokeStyle='#1f2937';ctx.lineWidth=2.8;ctx.stroke();
    ctx.fillStyle='#ffffff2a';ctx.fillRect(-e.r+4,-e.r+4,e.r*1.25,5);
    ctx.strokeStyle='#67e6e077';ctx.lineWidth=1.8;
    ctx.beginPath();ctx.moveTo(-e.r*0.4,-e.r*0.2);ctx.lineTo(0,e.r*0.35);ctx.lineTo(e.r*0.4,-e.r*0.2);ctx.stroke();
  }else if(e.kind==='sentinel'){
    ctx.fillStyle=bodyCol;
    ctx.beginPath();
    ctx.moveTo(0,-e.r*1.08);ctx.lineTo(e.r*1.05,0);ctx.lineTo(0,e.r*1.08);ctx.lineTo(-e.r*1.05,0);ctx.closePath();
    ctx.fill();
    ctx.strokeStyle='#e0f2fe';ctx.lineWidth=1.8;ctx.stroke();
    ctx.fillStyle='#bae6fd88';
    ctx.beginPath();ctx.arc(0,0,e.r*0.34,0,Math.PI*2);ctx.fill();
  }else if(e.kind==='spectre'){
    ctx.fillStyle=bodyCol;
    ctx.beginPath();
    ctx.arc(0,-e.r*0.22,e.r*0.95,Math.PI,0);
    ctx.lineTo(e.r*0.95,e.r*0.84);
    ctx.lineTo(e.r*0.35,e.r*0.48);
    ctx.lineTo(0,e.r*0.86);
    ctx.lineTo(-e.r*0.35,e.r*0.48);
    ctx.lineTo(-e.r*0.95,e.r*0.84);
    ctx.closePath();ctx.fill();
    ctx.strokeStyle='#fbcfe888';ctx.lineWidth=1.5;ctx.stroke();
  }else{
    const grad=ctx.createRadialGradient(-e.r*0.28,-e.r*0.32,2,0,0,e.r);
    grad.addColorStop(0,'#ffffff38');
    grad.addColorStop(0.25,bodyCol);
    grad.addColorStop(1,'#00000044');
    ctx.fillStyle=grad;
    ctx.beginPath();ctx.arc(0,0,e.r,0,Math.PI*2);ctx.fill();
    ctx.strokeStyle='#00000055';ctx.lineWidth=1.6;ctx.stroke();
  }

  if(e.kind==='demon'||e.kind==='abyss'||e.boss){
    ctx.fillStyle=bodyCol;
    ctx.beginPath();
    ctx.moveTo(-e.r*0.55,-e.r*0.5);ctx.lineTo(-e.r*0.96,-e.r*1.28);ctx.lineTo(-e.r*0.15,-e.r*0.65);
    ctx.moveTo(e.r*0.55,-e.r*0.5);ctx.lineTo(e.r*0.96,-e.r*1.28);ctx.lineTo(e.r*0.15,-e.r*0.65);
    ctx.fill();
  }
  if(e.kind==='angel'){
    ctx.strokeStyle='#fff4c2';ctx.lineWidth=2.5;
    ctx.beginPath();ctx.ellipse(0,-e.r*0.98,e.r*0.72,e.r*0.24,0,0,Math.PI*2);ctx.stroke();
  }

  ctx.fillStyle=(e.aggro||isDarkOrStorm())?'#ff5252':'#18221b';
  ctx.beginPath();
  ctx.arc(-e.r*0.32,-e.r*0.15,3.1,0,Math.PI*2);
  ctx.arc(e.r*0.32,-e.r*0.15,3.1,0,Math.PI*2);
  ctx.fill();
  if(e.aggro||isDarkOrStorm()){
    ctx.fillStyle='#ffd6d6';
    ctx.beginPath();
    ctx.arc(-e.r*0.36,-e.r*0.2,1.2,0,Math.PI*2);
    ctx.arc(e.r*0.28,-e.r*0.2,1.2,0,Math.PI*2);
    ctx.fill();
  }

  if(e.boss){
    ctx.strokeStyle='#ffd66b';ctx.lineWidth=4;
    ctx.beginPath();ctx.arc(0,0,e.r+6,0,Math.PI*2);ctx.stroke();
    ctx.fillStyle='#000000aa';
    ctx.fillRect(-66,-e.r-31,132,17);
    ctx.fillStyle='#ffe28a';ctx.font='bold 12px Arial';ctx.textAlign='center';
    ctx.fillText('👑 '+e.type,0,-e.r-19);
  }

  ctx.fillStyle='#0c130f';
  ctx.fillRect(-e.r-1,-e.r-10,e.r*2+2,6);
  ctx.strokeStyle='#ffffff28';ctx.lineWidth=1;
  ctx.strokeRect(-e.r-1,-e.r-10,e.r*2+2,6);
  ctx.fillStyle=e.boss?'#ffbe4d':'#eb574f';
  ctx.fillRect(-e.r,-e.r-9,e.r*2*clamp(e.hp/e.maxHp,0,1),4);
  ctx.restore();
}

function drawPickups(){
  for(const p of pickups){
    if(!visible(p.x-22,p.y-22,44,44))continue;
    const bob=Math.sin(p.pulse)*3.2;
    ctx.save();
    ctx.translate(p.x,p.y+bob);
    const halo=ctx.createRadialGradient(0,0,2,0,0,19);
    const baseCol=p.type==='coin'?'#ffd859':p.type==='med'?'#57e391':p.type==='shield'?'#66ccff':'#c694ff';
    halo.addColorStop(0,baseCol+'66');
    halo.addColorStop(1,baseCol+'00');
    ctx.fillStyle=halo;
    ctx.beginPath();ctx.arc(0,0,19,0,Math.PI*2);ctx.fill();

    ctx.fillStyle=p.type==='coin'?'#f7cb45':p.type==='med'?'#45d483':p.type==='shield'?'#52c4ff':'#b67dff';
    ctx.strokeStyle='#ffffffcc';ctx.lineWidth=1.8;
    ctx.beginPath();ctx.arc(0,0,11.5,0,Math.PI*2);ctx.fill();ctx.stroke();

    ctx.fillStyle='#ffffff88';
    ctx.beginPath();ctx.arc(-3.5,-3.5,3.2,0,Math.PI*2);ctx.fill();

    ctx.fillStyle='#101913';ctx.font='bold 12px Arial';ctx.textAlign='center';ctx.textBaseline='middle';
    const label=p.type==='coin'?'¢':p.type==='med'?'+':p.type==='shield'?'🛡':'◆';
    ctx.fillText(label,0,0.5);
    ctx.restore();
  }
}

function drawWorld(){
  ctx.save();
  ctx.translate(-camera.x,-camera.y);
  drawArena();

  // Prédios 2.5D extrudados com telhados, janelas e sombras
  for(const b of buildings){
    if(!visible(b.x,b.y,b.w,b.h))continue;
    const zone=districts[b.dId-1]||districts[0];
    const lift=b.height||14;
    ctx.fillStyle='#070c0acc';
    ctx.fillRect(b.x+9,b.y+11,b.w,b.h);

    ctx.fillStyle=zone.ground;
    ctx.fillRect(b.x,b.y+b.h-lift*0.45,b.w,lift*0.45);
    ctx.strokeStyle=zone.accent+'66';ctx.lineWidth=1.5;
    ctx.strokeRect(b.x,b.y+b.h-lift*0.45,b.w,lift*0.45);

    ctx.fillStyle=zone.ring;
    ctx.fillRect(b.x,b.y-lift*0.45,b.w,b.h);
    ctx.strokeStyle=zone.accent+'cc';
    ctx.lineWidth=2.4;
    ctx.strokeRect(b.x,b.y-lift*0.45,b.w,b.h);

    ctx.fillStyle='#131c17';
    ctx.fillRect(b.x+8,b.y-lift*0.45+8,b.w-16,b.h-16);
    ctx.strokeStyle='#ffffff28';
    ctx.lineWidth=1.2;
    ctx.strokeRect(b.x+8,b.y-lift*0.45+8,b.w-16,b.h-16);

    ctx.fillStyle=isNight()?'#ffe89cb8':'#9ec2b244';
    for(let wy=b.y-lift*0.45+15;wy<b.y-lift*0.45+b.h-16;wy+=15){
      for(let wx=b.x+15;wx<b.x+b.w-16;wx+=17){
        ctx.fillRect(wx,wy,6.5,5.5);
      }
    }
  }

  for(const a of anomalies){
    if(a.cleared || !visible(a.x-a.r-20,a.y-a.r-20,a.r*2+40,a.r*2+40))continue;
    const z=districts[a.dId-1]||districts[0];
    const wave=Math.sin(a.pulse)*5;
    ctx.save();
    ctx.strokeStyle=z.accent+'99';
    ctx.lineWidth=2.6;
    ctx.setLineDash([12,8]);
    ctx.beginPath();ctx.arc(a.x,a.y,a.r+wave,0,Math.PI*2);ctx.stroke();
    ctx.setLineDash([]);

    const vortex=ctx.createRadialGradient(a.x,a.y,3,a.x,a.y,a.r*0.55);
    vortex.addColorStop(0,'#ffffffaa');
    vortex.addColorStop(0.45,z.accent+'66');
    vortex.addColorStop(1,z.accent+'14');
    ctx.fillStyle=vortex;
    ctx.beginPath();ctx.arc(a.x,a.y,a.r*0.52,0,Math.PI*2);ctx.fill();

    ctx.strokeStyle='#ffffffcc';ctx.lineWidth=2;
    ctx.beginPath();ctx.arc(a.x,a.y,18+Math.sin(a.pulse)*2.5,0,Math.PI*2);ctx.stroke();
    ctx.fillStyle='#fff';ctx.font='bold 10.5px Arial';ctx.textAlign='center';
    ctx.fillText(`✦ FENDA D${a.dId}`,a.x,a.y-27);
    ctx.restore();
  }

  for(const c of crates){
    if(c.opened || !visible(c.x-26,c.y-26,52,52))continue;
    const bob=Math.sin(c.pulse)*2.2;
    ctx.save();
    ctx.translate(c.x,c.y+bob);
    ctx.fillStyle='#00000077';ctx.fillRect(-10,-8,24,20);
    ctx.fillStyle='#c9933b';ctx.fillRect(-12,-12,24,20);
    ctx.strokeStyle='#ffe799';ctx.lineWidth=1.8;ctx.strokeRect(-12,-12,24,20);
    ctx.strokeStyle='#6e4716';ctx.lineWidth=1.5;
    ctx.beginPath();ctx.moveTo(-12,-2);ctx.lineTo(12,-2);ctx.moveTo(0,-12);ctx.lineTo(0,8);ctx.stroke();
    ctx.fillStyle='#fff3b8';ctx.fillRect(-2.5,-4.5,5,5);
    ctx.restore();
  }

  // Árvores e folhagens detalhadas com sombra e destaque luminoso
  for(const t of trees){
    if(!visible(t.x-24,t.y-24,48,48))continue;
    const z=districtAt(t.x,t.y);
    ctx.fillStyle='#00000055';ctx.beginPath();ctx.arc(t.x+3.5,t.y+4.5,t.r,0,Math.PI*2);ctx.fill();
    ctx.fillStyle='#332519';ctx.fillRect(t.x-3.5,t.y,7,14);
    ctx.fillStyle=z.accent+'99';
    ctx.beginPath();ctx.arc(t.x,t.y-2,t.r,0,Math.PI*2);ctx.fill();
    ctx.fillStyle=z.accent+'dd';
    ctx.beginPath();ctx.arc(t.x-t.r*0.22,t.y-t.r*0.38,t.r*0.66,0,Math.PI*2);ctx.fill();
  }

  for(const s of structures){
    if(!visible(s.x-40,s.y-40,80,80))continue;
    const col={base:'#4e8294',hospital:'#78e3b2',shelter:'#d6b15c'}[s.type]||'#5a7d72';
    ctx.fillStyle='#0c1411aa';ctx.fillRect(s.x-25,s.y-19,54,44);
    ctx.fillStyle=col;ctx.fillRect(s.x-28,s.y-24,56,38);
    ctx.strokeStyle='#ffffff77';ctx.lineWidth=1.6;ctx.strokeRect(s.x-28,s.y-24,56,38);
    ctx.fillStyle='#00000088';ctx.fillRect(s.x-30,s.y-41,60,14);
    ctx.fillStyle='#f4fbf6';ctx.font='bold 9.5px Arial';ctx.textAlign='center';
    ctx.fillText({base:'BASE',hospital:'+POSTO',shelter:'ABRIGO'}[s.type]||'APOIO',s.x,s.y-31);
  }

  for(const t of terminals){
    if(!visible(t.x-24,t.y-24,48,48))continue;
    ctx.fillStyle='#121c17';ctx.fillRect(t.x-11,t.y-14,22,28);
    ctx.strokeStyle='#ffffff44';ctx.lineWidth=1.2;ctx.strokeRect(t.x-11,t.y-14,22,28);
    ctx.fillStyle=t.active?'#f2ce65':'#55e3a8';
    ctx.fillRect(t.x-7,t.y-10,14,10);
  }

  drawPickups();

  for(const e of enemies){
    if(e.hp>0 && visible(e.x-e.r-20,e.y-e.r-20,e.r*2+40,e.r*2+40)){
      drawMobGraphic(e);
    }
  }

  for(const s of soldiers){
    ctx.fillStyle='#00000066';ctx.beginPath();ctx.arc(s.x+2,s.y+4,9,0,Math.PI*2);ctx.fill();
    ctx.fillStyle='#67e09d';ctx.beginPath();ctx.arc(s.x,s.y,9,0,Math.PI*2);ctx.fill();
    ctx.strokeStyle='#ffffffcc';ctx.lineWidth=1.6;ctx.stroke();
    ctx.fillStyle='#1d3528';ctx.beginPath();ctx.arc(s.x,s.y-2,4,0,Math.PI*2);ctx.fill();
  }

  for(const b of bullets){
    ctx.fillStyle=b.color+'66';ctx.beginPath();ctx.arc(b.x,b.y,8,0,Math.PI*2);ctx.fill();
    ctx.fillStyle=b.color;ctx.beginPath();ctx.arc(b.x,b.y,4.4,0,Math.PI*2);ctx.fill();
    ctx.fillStyle='#ffffff';ctx.beginPath();ctx.arc(b.x,b.y,1.9,0,Math.PI*2);ctx.fill();
  }

  for(const p of particles){
    ctx.globalAlpha=clamp(p.life*3,0,1);
    ctx.fillStyle=p.color;ctx.beginPath();ctx.arc(p.x,p.y,p.r,0,Math.PI*2);ctx.fill();
  }
  ctx.globalAlpha=1;

  // Drone de ataque e helicóptero de apoio com rotores girando continuamente
  if(player.drone && unlockedSkills.drone){
    const dx=player.x+Math.cos(player.droneAngle)*36,dy=player.y+Math.sin(player.droneAngle)*36;
    ctx.save();
    ctx.translate(dx,dy);
    ctx.fillStyle='#00000055';ctx.beginPath();ctx.ellipse(0,11,10,4,0,0,Math.PI*2);ctx.fill();
    ctx.fillStyle='#18313a';ctx.beginPath();ctx.arc(0,0,9,0,Math.PI*2);ctx.fill();
    ctx.strokeStyle='#67e6e0';ctx.lineWidth=2.5;ctx.stroke();
    ctx.save();
    ctx.rotate(player.rotorAngle);
    ctx.strokeStyle='#d6ffff';ctx.lineWidth=2.2;
    ctx.beginPath();ctx.moveTo(-12,0);ctx.lineTo(12,0);ctx.moveTo(0,-12);ctx.lineTo(0,12);ctx.stroke();
    ctx.restore();
    ctx.restore();
  }
  if(player.helicopter){
    const hx=player.x+Math.cos(player.droneAngle)*70,hy=player.y+Math.sin(player.droneAngle)*70-26;
    ctx.save();
    ctx.translate(hx,hy);
    ctx.fillStyle='#00000055';ctx.beginPath();ctx.ellipse(0,26,18,6,0,0,Math.PI*2);ctx.fill();
    ctx.fillStyle='#e5c45d';ctx.beginPath();ctx.roundRect(-15,-6,30,12,5);ctx.fill();
    ctx.strokeStyle='#fff3c4';ctx.lineWidth=1.5;ctx.stroke();
    ctx.fillStyle='#75d4ff';ctx.fillRect(6,-4,7,5);
    const span=Math.cos(player.rotorAngle)*25;
    ctx.strokeStyle='#ffffffdd';ctx.lineWidth=2.5;
    ctx.beginPath();ctx.moveTo(-span,-8);ctx.lineTo(span,-8);ctx.stroke();
    ctx.restore();
  }

  // Jogador e mira/arma
  ctx.strokeStyle='#92f5b855';ctx.lineWidth=1.8;
  ctx.beginPath();ctx.arc(player.x,player.y,19,0,Math.PI*2);ctx.stroke();

  ctx.save();
  ctx.translate(player.x,player.y);
  ctx.rotate(player.angle);
  ctx.fillStyle='#0008';ctx.beginPath();ctx.ellipse(2,12,14,6,0,0,Math.PI*2);ctx.fill();
  ctx.fillStyle='#2f5278';ctx.beginPath();ctx.roundRect(-9,-10,19,20,5);ctx.fill();
  ctx.strokeStyle='#9bd0ffbb';ctx.lineWidth=1.6;ctx.stroke();
  ctx.fillStyle='#dce9e2';ctx.beginPath();ctx.arc(0,-7,7.5,0,Math.PI*2);ctx.fill();
  ctx.fillStyle='#75e8ff';ctx.fillRect(2,-9.5,5,3);
  ctx.fillStyle='#eef7f0';ctx.fillRect(6,-3,16,5.5);
  ctx.fillStyle=weapons[weaponIndex].color;ctx.fillRect(19,-2.5,4.5,4.5);
  ctx.restore();

  if(player.shield>0){
    ctx.strokeStyle='#5bcfff99';ctx.lineWidth=2.5;
    ctx.beginPath();ctx.arc(player.x,player.y,22,0,Math.PI*2);ctx.stroke();
  }

  for(const ft of floatTexts){
    ctx.save();
    ctx.globalAlpha=clamp(ft.life/ft.maxLife,0,1);
    ctx.font=`bold ${Math.round(13*ft.scale)}px Arial`;
    ctx.textAlign='center';
    ctx.fillStyle='#000c';
    ctx.fillText(ft.text,ft.x+1.5,ft.y+1.5);
    ctx.fillStyle=ft.color;
    ctx.fillText(ft.text,ft.x,ft.y);
    ctx.restore();
  }

  ctx.restore();
}

function drawAtmosphere(){
  const p=currentPhase();
  if(p.darkness>0){
    ctx.save();
    const px=player.x-camera.x,py=player.y-camera.y;
    const grad=ctx.createRadialGradient(px,py,45,px,py,Math.max(W,H)*0.65);
    grad.addColorStop(0,'rgba(8,14,26,0.05)');
    grad.addColorStop(1,`rgba(8,14,26,${p.darkness})`);
    ctx.fillStyle=grad;
    ctx.fillRect(0,0,W,H);
    ctx.restore();
  }

  if(p.tint){
    ctx.save();
    ctx.fillStyle=p.tint;
    ctx.fillRect(0,0,W,H);
    ctx.restore();
  }

  if(fogAlpha>0.01){
    ctx.save();
    ctx.fillStyle=`rgba(195,214,210,${fogAlpha*0.65})`;
    ctx.fillRect(0,0,W,H);
    ctx.restore();
  }

  const w=currentWeather();
  if(w.rain>0){
    ctx.save();
    ctx.strokeStyle=w.id==='storm'?'rgba(190,225,255,0.45)':'rgba(170,210,245,0.3)';
    ctx.lineWidth=1.4;
    ctx.beginPath();
    for(let i=0;i<w.rain;i++){
      const r=rainDrops[i];
      ctx.moveTo(r.x,r.y);
      ctx.lineTo(r.x+r.drift*0.03,r.y+r.len);
    }
    ctx.stroke();
    ctx.restore();
  }

  if(lightningAlpha>0.01){
    ctx.save();
    ctx.fillStyle=`rgba(225,240,255,${lightningAlpha})`;
    ctx.fillRect(0,0,W,H);
    ctx.restore();
  }
}

function drawRadar(){
  const rw=radar.width,rh=radar.height,cx=rw/2,cy=rh/2,maxR=rw*0.46;
  rctx.clearRect(0,0,rw,rh);
  rctx.fillStyle='#0d1713';rctx.fillRect(0,0,rw,rh);

  rctx.beginPath();
  rctx.arc(cx,cy,maxR,0,Math.PI*2);
  rctx.fillStyle='#59c43738';
  rctx.fill();

  for(let i=districts.length-1;i>=0;i--){
    const d=districts[i];
    rctx.beginPath();
    rctx.arc(cx,cy,(d.r1/MAX_WORLD_R)*maxR,0,Math.PI*2);
    rctx.fillStyle=i%2===0?d.ground:d.ring;
    rctx.fill();
    rctx.strokeStyle=d.accent+'77';rctx.lineWidth=1;rctx.stroke();
  }

  rctx.beginPath();
  rctx.arc(cx,cy,(ARENA_R/MAX_WORLD_R)*maxR,0,Math.PI*2);
  rctx.strokeStyle='#9eff66aa';rctx.lineWidth=1;rctx.stroke();

  for(const p of pickups){
    const px=cx+((p.x-CX)/MAX_WORLD_R)*maxR;
    const py=cy+((p.y-CY)/MAX_WORLD_R)*maxR;
    rctx.fillStyle='#ffe26a';rctx.fillRect(px-1,py-1,2.2,2.2);
  }
  for(const e of enemies){
    if(e.hp<=0)continue;
    const ex=cx+((e.x-CX)/MAX_WORLD_R)*maxR;
    const ey=cy+((e.y-CY)/MAX_WORLD_R)*maxR;
    rctx.fillStyle=e.boss?'#ffd05c':'#ff5c5c';
    rctx.fillRect(ex-1.5,ey-1.5,e.boss?4:2.4,e.boss?4:2.4);
  }

  const plx=cx+((player.x-CX)/MAX_WORLD_R)*maxR;
  const ply=cy+((player.y-CY)/MAX_WORLD_R)*maxR;
  rctx.fillStyle='#ffffff';
  rctx.beginPath();rctx.arc(plx,ply,3,0,Math.PI*2);rctx.fill();
}

function render(){
  camera.x=clamp(player.x-W/2,0,Math.max(0,WORLD-W));
  camera.y=clamp(player.y-H/2,0,Math.max(0,WORLD-H));
  ctx.clearRect(0,0,W,H);
  drawWorld();
  drawAtmosphere();
  drawRadar();
}

function loop(t){
  const dt=Math.min((t-last)/1000||0,0.035);
  last=t;
  update(dt);
  render();
  requestAnimationFrame(loop);
}

makeWorld();
for(let i=0;i<40;i++)spawnEnemy();
for(let i=0;i<30;i++){
  const p=freeSpot(40,null,false);
  spawnPickup(p.x,p.y,'coin',12);
}
updateUI();
requestAnimationFrame(loop);

// Controles desktop (WASD/Setas, mira/clique do mouse e atalhos numéricos/teclas)
addEventListener('keydown',e=>{
  const k=e.key.toLowerCase();
  keys[k]=true;
  if(k==='q')switchWeapon();
  if(k==='e')interactNearby();
  if(k==='f'){
    autoAimAssist=!autoAimAssist;
    updateUI();
    notify(autoAimAssist?'Auto-mira ativada':'Mira livre ativada');
  }
  if(e.key==='1')skill('drone');
  if(e.key==='2')skill('shield');
  if(e.key==='3')skill('heal');
  if(e.key==='4')skill('dash');
  if(e.key==='5')skill('pulse');
});
addEventListener('keyup',e=>{keys[e.key.toLowerCase()]=false});

canvas.addEventListener('pointermove',e=>{
  if(e.pointerType==='mouse'){
    pointerAim.active=true;
    pointerAim.x=e.clientX;
    pointerAim.y=e.clientY;
  }
});
canvas.addEventListener('pointerdown',e=>{
  if(e.pointerType==='mouse' && e.button===0 && !isPaused()){
    ensureAudio();
    pointerAim.active=true;
    pointerAim.down=true;
    pointerAim.x=e.clientX;
    pointerAim.y=e.clientY;
    shoot();
  }
});
addEventListener('pointerup',e=>{
  if(e.pointerType==='mouse' && e.button===0)pointerAim.down=false;
});

const playBtn=document.getElementById('play');
function startGame(ev){
  if(ev)ev.preventDefault();
  ensureAudio();
  playTone(520,0.12,'triangle',0.06,180);
  if(gameOver){
    location.reload();
    return;
  }
  playing=true;
  document.getElementById('start').style.display='none';
  updateUI();
}
playBtn.addEventListener('click',startGame);
playBtn.addEventListener('pointerup',startGame);

document.getElementById('aimToggle').onclick=()=>{
  ensureAudio();
  autoAimAssist=!autoAimAssist;
  updateUI();
  notify(autoAimAssist?'Auto-mira ativada':'Mira livre ativada');
};
document.getElementById('swap').onclick=()=>{ensureAudio();switchWeapon()};
document.getElementById('skill').onclick=()=>{
  ensureAudio();
  refreshSkillButtons();
  const s=document.getElementById('skills');
  s.style.display=s.style.display==='block'?'none':'block';
};
document.getElementById('shopButton').onclick=()=>{ensureAudio();openShop()};
document.getElementById('mapButton').onclick=()=>{ensureAudio();openDistricts()};
document.getElementById('baseButton').onclick=()=>{
  ensureAudio();
  if(isPaused())return;
  const near=structures.filter(s=>['base','hospital','shelter'].includes(s.type)).sort((a,b)=>dist(player,a)-dist(player,b))[0];
  if(near && dist(player,near)<180){
    player.hp=Math.min(player.maxHp,player.hp+35);
    player.shield=Math.min(player.maxShield,player.shield+25);
    addFloat(player.x,player.y-22,'+35 HP / +25 ESC','#68f09c',1);
    notify('Apoio recebido na base!');
  }else{
    interactNearby();
  }
};

document.getElementById('closePanel').onclick=()=>{document.getElementById('modal').style.display='none'};
document.getElementById('modal').onclick=e=>{if(e.target.id==='modal')e.currentTarget.style.display='none'};
document.querySelectorAll('[data-tab]').forEach(b=>{b.onclick=()=>openShop(b.dataset.tab)});
document.querySelectorAll('[data-skill]').forEach(b=>{
  b.onclick=()=>{
    ensureAudio();
    skill(b.dataset.skill);
    document.getElementById('skills').style.display='none';
  };
});

const fire=document.getElementById('fire');
fire.onpointerdown=e=>{
  e.preventDefault();ensureAudio();fireHeld=true;
  try{fire.setPointerCapture(e.pointerId)}catch(_){}
};
fire.onpointerup=()=>{fireHeld=false};
fire.onpointercancel=()=>{fireHeld=false};

function bindStick(el,nub,state,maxTravel){
  function move(e){
    const r=el.getBoundingClientRect();
    let x=e.clientX-(r.left+r.height/2);
    let y=e.clientY-(r.top+r.height/2);
    const m=Math.hypot(x,y);
    if(m>maxTravel){x=x/m*maxTravel;y=y/m*maxTravel}
    state.x=x/maxTravel;
    state.y=y/maxTravel;
    nub.style.transform=`translate(${x}px,${y}px)`;
  }
  function reset(){
    state.active=false;state.x=0;state.y=0;
    nub.style.transform='translate(0,0)';
  }
  el.onpointerdown=e=>{
    e.preventDefault();ensureAudio();state.active=true;
    try{el.setPointerCapture(e.pointerId)}catch(_){}
    move(e);
  };
  el.onpointermove=e=>{if(state.active)move(e)};
  el.onpointerup=reset;
  el.onpointercancel=reset;
}

bindStick(document.getElementById('stick'),document.getElementById('nub'),stick,36);
bindStick(document.getElementById('aimStick'),document.getElementById('aimNub'),aimStick,22);
})();
</script>
</body>
</html>
