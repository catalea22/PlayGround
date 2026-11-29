(()=>{
'use strict';
const canvas=document.querySelector('#game'),ctx=canvas.getContext('2d',{alpha:false});ctx.imageSmoothingEnabled=false;
const $=s=>document.querySelector(s),clamp=(n,a,b)=>Math.max(a,Math.min(b,n)),randSeed=n=>{let x=(n*9301+49297)%233280;return()=>{x=(x*9301+49297)%233280;return x/233280}};
const biomes=[
 {name:'PYLLI I SHTËPISË',sky:['#355961','#9aaf83'],far:'#526d57',near:'#314e42',ground:'#645944',grass:'#97a967',accent:'#e9c66c',kind:'forest'},
 {name:'LUGINA E KËRPUDHAVE',sky:['#554e71','#cf8c83'],far:'#66506c',near:'#784d64',ground:'#664955',grass:'#d58b7d',accent:'#ffe08b',kind:'mushroom'},
 {name:'KËNETA E HËNËS',sky:['#284d5d','#80a995'],far:'#365b5d',near:'#3c6560',ground:'#465a50',grass:'#83b887',accent:'#9ff4d5',kind:'swamp'},
 {name:'MALET E KRISTALIT',sky:['#3c5578','#a7bcca'],far:'#607b96',near:'#455f77',ground:'#565d68',grass:'#b0d1d1',accent:'#b9f4f3',kind:'ice'},
 {name:'SHKRETËTIRA E XIXËLLONJAVE',sky:['#674e56','#e5a56d'],far:'#875e53',near:'#9b6853',ground:'#79583f',grass:'#d5a361',accent:'#ffe093',kind:'desert'},
 {name:'KALAJA E DRAGONIT',sky:['#352f4a','#a45155'],far:'#564050',near:'#5c3943',ground:'#514149',grass:'#a45b54',accent:'#ffcf76',kind:'castle'}
];
const catalog=[
 {id:'dress',name:'Fustani i agimit',desc:'Një ngjyrë e re për Elara-n.',price:24,color:'#c86f84',icon:'✿'},
 {id:'moonstaff',name:'Shkopi i hënës',desc:'Magjia jote shkëlqen në blu.',price:30,color:'#77dce5',icon:'☾'},
 {id:'clover',name:'Manteli i tërfilit',desc:'Fat i mirë në çdo hap.',price:42,color:'#79b582',icon:'♣'},
 {id:'melissa',name:'Shamia e Melissa-s',desc:'Një kujtim për motrën tënde.',price:38,color:'#dcae72',icon:'♡'},
 {id:'heart',name:'Zemër e artë',desc:'Shton një zemër maksimale.',price:55,color:'#f27d85',icon:'♥'},
 {id:'charm',name:'Hajmalia e yllit',desc:'Një mburojë e vogël magjike.',price:68,color:'#dbc3ff',icon:'✦'}
];
const saved=(()=>{try{return JSON.parse(localStorage.getItem('motrat-save')||'{}')}catch{return {}}})();
const state={screen:'menu',level:saved.level||1,coins:saved.coins||0,lives:5,maxLives:saved.maxLives||5,owned:saved.owned||[],dress:saved.dress||'#e4ae72',staff:saved.staff||'#f2cf73',collected:{},dead:{},checkpoint:0,magic:0,gameTime:0,muted:false};
let world=null,player=null,camera=0,keys={},touch={},lastTime=0,uiMessageTimer=0,levelTimer=0,projectiles=[],effects=[],dialogueQueue=[],currentNpc=null,quest=null,boss=null,interactTarget=null,gameStarted=false;
function save(){try{localStorage.setItem('motrat-save',JSON.stringify({level:state.level,coins:state.coins,maxLives:state.maxLives,owned:state.owned,dress:state.dress,staff:state.staff}))}catch{}}
function levelData(n){let biome=Math.min(5,Math.floor((n-1)/5)),rng=randSeed(n*131),width=2100+Math.min(n,20)*22,platforms=[],coins=[],enemies=[],hazards=[],notes=[],questItems=[],secret=null;
 for(let x=225,i=0;x<width-160;x+=185+Math.floor(rng()*75),i++){let y=197-Math.floor(rng()*27);platforms.push({x,y,w:54+Math.floor(rng()*45),h:9,move:i%6===3,baseX:x,phase:rng()*6});if(i%2===0)coins.push({x:x+23,y:y-15,id:`c${n}-${i}`,got:false});}
 let cnt=Math.min(3+Math.floor(n/4),11);for(let i=0;i<cnt;i++){let x=380+i*(width-650)/Math.max(1,cnt-1)+rng()*38,type;
 const pools=[['mushroom','bat'],['mushroom','bat','thorn'],['bat','ghost','thorn'],['ghost','thorn','golem'],['golem','wisp','ghost'],['dragonling','golem','wisp']];let pool=pools[biome];type=pool[Math.floor(rng()*pool.length)];enemies.push({id:`e${n}-${i}`,x,y:218,type,hp:type==='golem'?3:type==='dragonling'?3:2,dir:i%2?1:-1,phase:rng()*5,attack:1+rng()*2,alive:true});}
 for(let x=510;x<width-180;x+=310+Math.floor(rng()*80)){if(rng()>.57)hazards.push({x,w:22+Math.floor(rng()*18),type:'spikes'});}
 let npc=null,sideQuest=false;if(n%5===1||n===1){npc={x:250,y:218,name:n===1?'Mira':'Arta',talked:false};sideQuest=true;for(let i=0;i<3;i++)questItems.push({x:520+i*94,y:210,id:`q${n}-${i}`,got:false});}
 if(n===1)notes.push({x:88,y:207,title:'Udhëzime për Elara',body:'Lëviz me ◀ ▶ ose A / D. Kërce me SPACE, ↑ ose butonin KËRCE. Gjuaj magji me Z / X. Ndërro fuqinë me C. Afrohu dhe shtyp E (ose butonin ✋) për të folur, lexuar shënime dhe hapur thesaret.'});
 for(let i=0;i<2;i++)if(rng()>.25){const lines=['Motrat nuk e humbin kurrë njëra-tjetrën, edhe kur nata fsheh rrugën.','Një zemër e guximshme mund të ndriçojë pyllin më të errët.','Melissa më mësoi se mirësia është magjia më e fortë.'];notes.push({x:750+i*490,y:207,title:'Shënim i udhëtimit',body:`“${lines[Math.floor(rng()*lines.length)]}” — Elara`});}
 let secretLevel=n%5===0||n%3===0;if(secretLevel)secret={x:Math.floor(width*.62),y:216,found:false};
 return{n,biome,width,platforms,coins,enemies,hazards,notes,questItems,npc,sideQuest,secret,gateX:width-85,decorSeed:n};}
function startLevel(n,checkpoint=0){state.level=clamp(n,1,50);world=levelData(state.level);world.coins=world.coins.map(c=>({...c,got:!!state.collected[c.id]}));world.enemies=world.enemies.map(e=>({...e,alive:!state.dead[e.id]}));player={x:checkpoint||43,y:199,vx:0,vy:0,w:14,h:23,dir:1,hp:state.maxLives,ground:false,invuln:0,anim:0,shootCd:0,checkpoint:checkpoint||43,gotNote:false};camera=0;projectiles=[];effects=[];boss=state.level===50?{x:world.gateX-175,y:153,hp:18,max:18,attack:1,phase:0,flash:0}:null;quest=world.sideQuest?{accepted:false,done:false,count:0,need:3}:null;state.checkpoint=checkpoint||43;state.screen='game';$('#title-screen').classList.add('hidden');$('#pause-screen').classList.add('hidden');$('#hud').classList.remove('hidden');$('#level-label').textContent=`NIVELI ${String(state.level).padStart(2,'0')}`;$('#biome-label').textContent=biomes[world.biome].name;gameStarted=true;save();showBanner();if(state.level===1&&!saved.tutorial){saved.tutorial=true;try{localStorage.setItem('motrat-save',JSON.stringify({...saved,tutorial:true}))}catch{};setTimeout(()=>showNote(world.notes[0]),1100);}updateHud();}
function showBanner(){let b=$('#level-banner');$('#banner-title').textContent=state.level===50?'Kështjella e Dragoit':biomes[world.biome].name;b.classList.remove('hidden');setTimeout(()=>b.classList.add('hidden'),1000);}
function updateHud(){$('#hearts').textContent='♥'.repeat(player?player.hp:state.maxLives)+'♡'.repeat(Math.max(0,state.maxLives-(player?player.hp:state.maxLives)));$('#coin-count').textContent=state.coins;}
function showMessage(s){let m=$('#message');m.textContent=s;m.classList.remove('hidden');uiMessageTimer=2.2;}
function showNote(note){if(!note)return;state.screen='note';$('#note-title').textContent=note.title;$('#note-body').textContent=note.body;$('#note-modal').classList.remove('hidden');}
function openPanel(type){const box=$('#panel-content');let html='';if(type==='story')html=`<div class="panel-kicker">PËR MOTRAT QË NUK DORËZOHEN</div><h2>Një premtim nën yje</h2><p>Elara është 25 vjeçe dhe motra e saj, Melissa, është 28. Ato u rritën në një kasolle të vogël druri në zemër të pyllit, ku çdo mbrëmje ndanin histori pranë zjarrit.</p><div class="story-quote">“Nëse humbasim njëra-tjetrën, ndiq dritën time.”</div><p>Kur dragoi i hijes e rrëmbeu Melissa-n drejt kështjellës së largët, Elara mori shkopin e vjetër të nënës dhe u nis pas saj. Në rrugë, çdo zemër e ndihmuar do t'i kujtojë se shtëpia është më shumë se një vend.</p><p style="color:#e5c777">50 nivele · 6 toka magjike · një motër që të pret.</p>`;else if(type==='help')html=`<div class="panel-kicker">UDHËZUESI I ELARA-S</div><h2>Si luhet</h2><p>Ec nëpër tokat magjike, kërce mbi pengesa dhe gjuaj armiqtë me shkopin tënd. Mblidh monedha, zbulo dyer sekrete dhe ndihmo banorët.</p><div class="help-row"><span>Lëviz</span><span class="keycap">A / D &nbsp; ose &nbsp; ◀ ▶</span></div><div class="help-row"><span>Kërce</span><span class="keycap">SPACE / ↑</span></div><div class="help-row"><span>Gjuaj magji</span><span class="keycap">Z / X</span></div><div class="help-row"><span>Ndërro magjinë</span><span class="keycap">C</span></div><div class="help-row"><span>Ndërvepro</span><span class="keycap">E</span></div><p>Kontrollet me prekje shfaqen gjatë lojës. Arrit te porta e ndritshme për të kaluar nivelin. Në nivelin e fundit mposht dragoin!</p>`;else html=`<div class="panel-kicker">TREGU I FSHATIT</div><h2>Dyqani i magjive</h2><p>Monedha jote: <span class="shop-coins">◉ ${state.coins}</span></p><div class="shop-grid">${catalog.map(item=>itemHtml(item)).join('')}</div>`;box.innerHTML=html;$('#panel').classList.remove('hidden');$('#panel').dataset.type=type;if(type==='shop')wireShop();}
function itemHtml(item){let owned=state.owned.includes(item.id);return `<div class="shop-item"><strong><span style="color:${item.color}">${item.icon}</span> ${item.name}</strong><p>${item.desc}</p><button class="${owned?'owned':''}" data-buy="${item.id}" ${owned?'disabled':''}>${owned?'E jotja':'◉ '+item.price+' · Bli'}</button></div>`;}
function wireShop(){document.querySelectorAll('[data-buy]').forEach(btn=>btn.onclick=()=>buyItem(btn.dataset.buy));}
function buyItem(id){let item=catalog.find(i=>i.id===id);if(!item||state.owned.includes(id))return;if(state.coins<item.price){showMessage('Nuk ke ende mjaft monedha!');return;}state.coins-=item.price;state.owned.push(id);if(id==='dress')state.dress=item.color;if(id==='moonstaff')state.staff=item.color;if(id==='clover')state.dress=item.color;if(id==='heart'){state.maxLives=Math.min(8,state.maxLives+1);if(player){player.hp=Math.min(state.maxLives,player.hp+1);}}save();updateHud();openPanel('shop');showMessage(`${item.name} u ble! ✨`);}
$('#play-btn').onclick=()=>startLevel(1);$('#continue-btn').onclick=()=>startLevel(saved.level||1);document.querySelectorAll('[data-panel]').forEach(b=>b.onclick=()=>openPanel(b.dataset.panel));$('#panel-close').onclick=()=>$('#panel').classList.add('hidden');
$('#pause-btn').onclick=()=>pauseGame();$('#resume-btn').onclick=()=>resumeGame();$('#pause-menu-btn').onclick=()=>{state.screen='menu';$('#pause-screen').classList.add('hidden');$('#hud').classList.add('hidden');$('#title-screen').classList.remove('hidden');};
function pauseGame(){if(state.screen!=='game')return;state.screen='pause';$('#pause-screen').classList.remove('hidden');}
function resumeGame(){if(state.screen==='pause'){state.screen='game';$('#pause-screen').classList.add('hidden');}}
$('#note-btn').onclick=()=>{let note=world?.notes.find(n=>Math.abs(n.x-player.x)<65);if(note)showNote(note);else showMessage('Afrohu te një shënim për ta lexuar.');};$('#note-close').onclick=$('#note-ok').onclick=()=>{$('#note-modal').classList.add('hidden');if(state.screen==='note')state.screen='game';};
$('#dialogue-next').onclick=()=>nextDialogue();
function say(speaker,text){$('#speaker').textContent=speaker;$('#dialogue-text').textContent=text;$('#dialogue').classList.remove('hidden');state.screen='dialogue';}
function nextDialogue(){if(dialogueQueue.length){let d=dialogueQueue.shift();$('#speaker').textContent=d[0];$('#dialogue-text').textContent=d[1];return;}$('#dialogue').classList.add('hidden');if(state.screen==='dialogue')state.screen='game';}
function openShop(){openPanel('shop');state.screen='shop';}
function interact(){if(!player||state.screen!=='game')return;
 let note=world.notes.find(n=>!n.read&&Math.abs(n.x-player.x)<32);if(note){note.read=true;showNote(note);return;}
 if(world.secret&&!world.secret.found&&Math.abs(world.secret.x-player.x)<38){world.secret.found=true;state.coins+=24;let item=catalog.find(i=>!state.owned.includes(i.id));if(item){state.owned.push(item.id);if(item.id==='dress'||item.id==='clover')state.dress=item.color;if(item.id==='moonstaff')state.staff=item.color;showMessage(`Dhomë sekrete! ${item.name} dhe 24 monedha!`);}else showMessage('Dhomë sekrete! Gjete 24 monedha!');effects.push({x:world.secret.x,y:185,t:0,type:'burst'});save();updateHud();return;}
 if(world.npc&&Math.abs(world.npc.x-player.x)<48){let name=world.npc.name;if(!quest.accepted){quest.accepted=true;say(name,'A mund të më ndihmosh të mbledh tri karota të arta pranë shtegut? Po përgatis supë për fëmijët e fshatit.');}else if(quest.count<quest.need){say(name,`Ke gjetur ${quest.count} nga ${quest.need} karota. Janë afër, pranë shkëmbinjve!`);}else if(!quest.done){quest.done=true;state.coins+=24;save();updateHud();say(name,'Të falënderoj me gjithë zemër! Kjo do t’i ushqejë të gjithë. Merre këtë shpërblim dhe mos harro: mirësia është magji.');}else{openShop();}return;}
 if(world.npc&&Math.abs(world.npc.x-player.x)<75){openShop();return;}
 showMessage('Nuk ka asgjë për të ndërvepruar këtu.');}
function usePower(){state.magic=(state.magic+1)%2;showMessage(state.magic===0?'Magjia e yllit ✦':'Magjia e hënës ☾');}
function fire(){if(!player||state.screen!=='game'||player.shootCd>0)return;player.shootCd=.28;let speed=235*player.dir;projectiles.push({x:player.x+player.w/2+player.dir*8,y:player.y+10,vx:speed,vy:0,owner:'player',type:state.magic?'moon':'star',life:2,damage:state.magic?2:1});effects.push({x:player.x+player.w/2+player.dir*11,y:player.y+9,t:0,type:'spark',color:state.magic?'#82dafa':'#ffe38b'});}
function pressAction(name){if(name==='left'||name==='right')touch[name]=true;else if(name==='jump'){touch.jump=true;}else if(name==='shoot')fire();else if(name==='power')usePower();else if(name==='interact')interact();}
function releaseAction(name){touch[name]=false;}
window.addEventListener('keydown',e=>{let k=e.key.toLowerCase();if([' ','arrowleft','arrowright','arrowup','arrowdown'].includes(k))e.preventDefault();keys[k]=true;if(k==='escape'||k==='p'){if(state.screen==='game')pauseGame();else if(state.screen==='pause')resumeGame();}if(k==='z'||k==='x')fire();if(k==='c')usePower();if(k==='e')interact();if(k==='enter'&&state.screen==='menu')startLevel(saved.level||1);});window.addEventListener('keyup',e=>keys[e.key.toLowerCase()]=false);
document.querySelectorAll('[data-control]').forEach(btn=>{let name=btn.dataset.control;btn.addEventListener('pointerdown',e=>{e.preventDefault();btn.setPointerCapture(e.pointerId);pressAction(name);});btn.addEventListener('pointerup',e=>{e.preventDefault();releaseAction(name);});btn.addEventListener('pointercancel',()=>releaseAction(name));});
function addInteractButton(){let b=document.createElement('button');b.id='interact-btn';b.setAttribute('aria-label','Ndërvepro');b.innerHTML='<span>✋</span><small>FOL</small>';b.className='interact-btn';b.style.display='none';$('.action-pad').prepend(b);b.addEventListener('pointerdown',e=>{e.preventDefault();interact();});}
addInteractButton();
function updateInteract(){let btn=$('#interact-btn');let targets=[];if(world.npc&&Math.abs(world.npc.x-player.x)<75)targets.push(world.npc);let n=world.notes.find(n=>!n.read&&Math.abs(n.x-player.x)<48);if(n)targets.push(n);if(world.secret&&!world.secret.found&&Math.abs(world.secret.x-player.x)<50)targets.push(world.secret);let active=targets.length>0;btn.style.display=active?'grid':'none';if(active){btn.innerHTML=world.secret&&!world.secret.found&&Math.abs(world.secret.x-player.x)<50?'<span>✧</span><small>HAP</small>':'<span>✋</span><small>FOL</small>';}}
function update(dt){if(!world||!player)return;state.gameTime+=dt;if(uiMessageTimer>0){uiMessageTimer-=dt;if(uiMessageTimer<=0)$('#message').classList.add('hidden');}
 for(let p of world.platforms)if(p.move)p.x=p.baseX+Math.sin(state.gameTime*1.1+p.phase)*25;
 player.anim+=dt;player.invuln=Math.max(0,player.invuln-dt);player.shootCd=Math.max(0,player.shootCd-dt);
 let left=keys.a||keys.arrowleft||touch.left,right=keys.d||keys.arrowright||touch.right,jump=keys[' ']||keys.arrowup||keys.w||touch.jump;
 let dx=(right?1:0)-(left?1:0);player.vx=dx*112;if(dx)player.dir=dx;
 if(jump&&!player.jumpHeld&&player.ground){player.vy=-250;player.ground=false;effects.push({x:player.x+6,y:player.y+22,t:0,type:'dust'});}player.jumpHeld=jump;
 if((keys.z||keys.x)&&player.shootCd<=0)fire();
 player.x+=player.vx*dt;player.x=clamp(player.x,0,world.width-player.w);let oldY=player.y;player.y+=player.vy*dt;player.vy=Math.min(340,player.vy+620*dt);player.ground=false;
 let floor=232;for(let h of world.hazards)if(player.x+player.w>h.x&&player.x<h.x+h.w&&oldY+player.h<=floor+4) {floor=260;}
 if(player.y+player.h>=floor&&player.vy>=0){player.y=floor-player.h;player.vy=0;player.ground=true;}
 for(let p of world.platforms){if(player.x+player.w>p.x&&player.x<p.x+p.w&&oldY+player.h<=p.y+5&&player.y+player.h>=p.y&&player.vy>=0){player.y=p.y-player.h;player.vy=0;player.ground=true;if(p.move)player.x+=Math.cos(state.gameTime*1.1+p.phase)*27*dt;}}
 if(player.y>310){hurt(99);}
 camera=clamp(player.x-155,0,world.width-480);
 for(let c of world.coins){if(!c.got&&Math.abs(player.x+7-c.x)<15&&Math.abs(player.y+10-c.y)<22){c.got=true;state.collected[c.id]=true;state.coins++;effects.push({x:c.x,y:c.y,t:0,type:'coin'});updateHud();save();}}
 for(let q of world.questItems){if(!q.got&&Math.abs(player.x+7-q.x)<16){q.got=true;if(quest?.accepted&&!quest.done){quest.count++;showMessage(`Karotë e artë ${quest.count}/${quest.need}`);}effects.push({x:q.x,y:q.y,t:0,type:'coin',color:'#f9a65f'});}}
 for(let n of world.notes)if(!n.read&&Math.abs(player.x-n.x)<24&&Math.abs(player.y-n.y)<32)n.glow=true;
 for(let e of world.enemies){if(!e.alive)continue;e.phase+=dt;e.attack-=dt;let speed= e.type==='ghost'?30:e.type==='golem'?16:e.type==='dragonling'?40:27;
 if(e.type==='ghost'){let target=player.x+player.dir*25;e.x+=Math.sign(target-e.x)*speed*dt;if(Math.floor(e.phase*2)%4===2)e.invisible=true;else e.invisible=false;if(e.attack<=0&&!e.invisible&&Math.abs(e.x-player.x)<60){hurt(1);e.attack=1.1;}}
 else {e.x+=e.dir*speed*dt;if(Math.abs(e.x-player.x)>145)e.dir=Math.sign(player.x-e.x);if(e.x<80||e.x>world.width-110)e.dir*=-1;}
 if(e.type==='bat'||e.type==='wisp'||e.type==='thorn'||e.type==='mushroom'||e.type==='dragonling'){e.y= e.type==='bat'||e.type==='wisp'?198+Math.sin(e.phase*2)*16:218;}
 if(e.attack<=0&&Math.abs(e.x-player.x)<300){e.attack=e.type==='bat'?1.5:e.type==='mushroom'?.95:e.type==='thorn'?1.7:e.type==='dragonling'?1.05:2.2;
 if(e.type==='mushroom'||e.type==='thorn'){for(let a=-1;a<=1;a++){projectiles.push({x:e.x+7,y:e.y+5,vx:Math.sign(player.x-e.x)*70+a*42,vy:-70-Math.abs(a)*12,owner:'enemy',type:'thorn',life:2.7,gravity:110,damage:1});}}
 else if(e.type==='bat'){projectiles.push({x:e.x+7,y:e.y+7,vx:Math.sign(player.x-e.x)*130,vy:(player.y-e.y)*.65,owner:'enemy',type:'laser',life:2,damage:1});projectiles.push({x:e.x+7,y:e.y+10,vx:0,vy:94,owner:'enemy',type:'rock',life:1.8,gravity:80,damage:1});}
 else if(e.type==='dragonling'||e.type==='wisp')projectiles.push({x:e.x+7,y:e.y+9,vx:Math.sign(player.x-e.x)*125,vy:(player.y-e.y)*.45,owner:'enemy',type:'orb',life:2,damage:1});
 }
 if(!e.invisible&&Math.abs(player.x-e.x)<17&&Math.abs(player.y-e.y)<22&&player.invuln<=0)hurt(1);
 }
 if(boss&&boss.hp>0){boss.phase+=dt;boss.attack-=dt;boss.flash=Math.max(0,boss.flash-dt);boss.y=142+Math.sin(boss.phase*2)*13;if(boss.attack<=0){boss.attack=1.25;let mode=Math.floor(boss.phase/1.3)%3;if(mode===0){for(let i=-1;i<=1;i++)projectiles.push({x:boss.x,y:boss.y+18,vx:-120,vy:i*65,owner:'enemy',type:'fire',life:3,damage:1,gravity:i===0?0:20});}else if(mode===1){for(let i=0;i<3;i++)projectiles.push({x:boss.x-20-i*23,y:92,vx:-20,vy:100+i*15,owner:'enemy',type:'rock',life:2,gravity:35,damage:1});}else projectiles.push({x:boss.x-20,y:220,vx:-165,vy:0,owner:'enemy',type:'wave',life:2,damage:1});}
 if(Math.abs(player.x-boss.x)<34&&Math.abs(player.y-boss.y)<38&&player.invuln<=0)hurt(1);
 }
 for(let p of projectiles){p.x+=p.vx*dt;p.y+=p.vy*dt;if(p.gravity)p.vy+=p.gravity*dt;p.life-=dt;if(p.owner==='player'){if(boss&&boss.hp>0&&Math.abs(p.x-boss.x)<28&&Math.abs(p.y-boss.y)<38){boss.hp-=p.damage;boss.flash=.15;p.life=0;effects.push({x:p.x,y:p.y,t:0,type:'hit'});if(boss.hp<=0){effects.push({x:boss.x,y:boss.y,t:0,type:'burst'});showMessage('Dragoiu u mposht! Porta është e hapur!');}}for(let e of world.enemies)if(e.alive&&Math.abs(p.x-e.x)<13&&Math.abs(p.y-e.y)<17){e.hp--;p.life=0;effects.push({x:e.x,y:e.y,t:0,type:'hit'});if(e.hp<=0){e.alive=false;state.dead[e.id]=true;state.coins+=2;updateHud();save();}}}else if(Math.abs(p.x-player.x-7)<11&&Math.abs(p.y-player.y-10)<12&&player.invuln<=0){hurt(p.damage||1);p.life=0;}}
 projectiles=projectiles.filter(p=>p.life>0&&p.x>-camera-40&&p.x<camera+520&&p.y<300);
 if(world.secret&&!world.secret.found){world.secret.y=210+Math.sin(state.gameTime*2)*3;}
 if(player.x>state.checkpoint+470){state.checkpoint=Math.floor(player.x/470)*470;player.checkpoint=state.checkpoint;showMessage('Pika e kontrollit u ruajt ✦');}
 updateInteract();for(let fx of effects)fx.t+=dt;effects=effects.filter(f=>f.t<.7);
 if(player.x>world.gateX&&(!boss||boss.hp<=0)){if(state.level>=50){finishGame();}else startLevel(state.level+1);}
}
function hurt(dmg){if(!player||player.invuln>0)return;if(dmg>=99){player.hp=0;}else player.hp-=dmg;player.invuln=1.15;player.vy=-110;player.vx=-player.dir*55;updateHud();if(player.hp<=0){player.hp=state.maxLives;player.x=state.checkpoint;player.y=180;player.vx=0;player.vy=0;player.invuln=1.8;showMessage('U rrëzove, por monedhat dhe përparimi yt ruhen!');}else showMessage('Kujdes! Zemrat e tua po pakësohen.');}
function finishGame(){state.screen='ending';$('#hud').classList.add('hidden');state.level=50;save();$('#speaker').textContent='Melissa';$('#dialogue-text').textContent='Elara! E dija se do të vije. Ti nuk më shpëtove vetëm mua — na kujtove të gjithëve se dashuria është më e fortë se frika. Le të kthehemi në shtëpi, motër.';$('#dialogue').classList.remove('hidden');$('#dialogue-next').onclick=()=>{$('#dialogue').classList.add('hidden');state.screen='menu';$('#title-screen').classList.remove('hidden');};}
function R(x,y,w,h,c){ctx.fillStyle=c;ctx.fillRect(Math.round(x),Math.round(y),Math.round(w),Math.round(h));}
function text(s,x,y,size,color='#fff',align='left'){ctx.font=`${size}px monospace`;ctx.textAlign=align;ctx.fillStyle=color;ctx.fillText(s,Math.round(x),Math.round(y));ctx.textAlign='left';}
function drawBackground(){let bio=biomes[world?.biome||0],g=ctx.createLinearGradient(0,0,0,270);g.addColorStop(0,bio.sky[0]);g.addColorStop(1,bio.sky[1]);ctx.fillStyle=g;ctx.fillRect(0,0,480,270);let t=state.gameTime;
 // distant moon and drifting cloud shapes
 R(382,34,18,18,bio.accent+'55');R(387,29,18,18,bio.accent+'77');R(393,30,12,16,bio.sky[0]);
 for(let i=0;i<5;i++){let x=((i*137-t*(5+i%2))%570+570)%570-45,y=33+(i%3)*22;R(x,y,28,5,'#f3e5bf18');R(x+7,y-4,17,5,'#f3e5bf18');}
 // layered ridgelines
 for(let layer=0;layer<2;layer++){let par=layer?.28:.12,base=180+layer*25,col=layer?bio.near:bio.far;for(let i=-1;i<8;i++){let x=i*100-(camera*par%100),h=37+((i*37+world?.n*9||4)%41);R(x,base-h,55,h+70,col);R(x+15,base-h-12,25,15,col);R(x+25,base-h-21,8,10,col);if(bio.kind==='forest'){R(x+68,base-h+15,8,32,col);R(x+59,base-h+8,26,9,col);R(x+63,base-h,19,8,col);}else if(bio.kind==='ice'){R(x+24,base-h,7,24,'#c6e1d880');R(x+19,base-h+21,17,4,'#c6e1d880');}else if(bio.kind==='mushroom'){R(x+62,base-h+11,8,25,col);R(x+54,base-h+5,23,10,bio.accent+'99');}}
 }
 // glimmers
 for(let i=0;i<22;i++){let x=(i*79+Math.floor(t*(10+i%4))-camera*.4)%490,y=56+(i*47)%130;if(Math.sin(t*2+i)>-.15){R(x,y,2,2,bio.accent+'aa');}}
 // ground and water gaps
 R(0,232,480,38,bio.ground);let from=Math.floor(camera/64)*64;for(let wx=from;wx<camera+520;wx+=38){let sx=wx-camera;let shade=((Math.floor(wx/38)%2)===0)?'#ffffff0c':'#00000012';R(sx,235,18,4,bio.grass);R(sx+7,241,20,2,shade);R(sx,250,10,3,shade);}
 if(world){for(let h of world.hazards){let x=h.x-camera;if(x>-50&&x<500){R(x,230,h.w,40,'#203c40');R(x,236,h.w,34,'#315a60');for(let j=0;j<h.w;j+=8)R(x+j,233+Math.sin(t*3+j)*2,4,2,'#83d3c4');}}
 for(let p of world.platforms){let x=p.x-camera;if(x>-90&&x<510){R(x,p.y,p.w,p.h,bio.ground);R(x,p.y,p.w,3,bio.grass);R(x+5,p.y+5,p.w-9,2,'#ffffff16');if(p.move){R(x+p.w/2-5,p.y-4,10,3,bio.accent);}}}
 for(let h of world.hazards){let x=h.x-camera;if(x>-40&&x<500)for(let j=0;j<h.w;j+=8){R(x+j,222,4,8,'#e1bd7c');R(x+j+2,222,2,8,'#4c4542');}}
 drawWorldDecor(bio);
 }
}
function drawWorldDecor(bio){let t=state.gameTime;for(let i=0;i<Math.ceil(480/160)+2;i++){let wx=Math.floor(camera/160)*160+i*160,sx=wx-camera;let seed=((wx*17+world.n*23)%101+101)%101;if(bio.kind==='forest'){let ht=26+seed%25;R(sx+26,232-ht,8,ht,'#483f35');R(sx+13,232-ht-14,35,22,seed%2?'#42694f':'#547552');R(sx+17,232-ht-23,26,15,'#68865a');R(sx+22,232-ht-29,16,8,'#789260');R(sx+12,232-ht-5,8,8,'#eab16c');}else if(bio.kind==='mushroom'){let h=12+seed%17;R(sx+32,232-h,7,h,'#e3b1a0');R(sx+24,232-h-5,24,7,seed%2?'#d57f76':'#edb75f');R(sx+28,232-h-7,4,3,'#f8e9c3');}else if(bio.kind==='swamp'){R(sx+31,213,3,19,'#9cc19a');R(sx+27,213,12,4,'#9cc19a');R(sx+38,219,9,3,'#b8d8a2');R(sx+12,232,25,2,'#74aa9e');}else if(bio.kind==='ice'){R(sx+25,232-30-seed%18,5,30,'#a8c7d0');R(sx+20,202-seed%18,15,4,'#d7e9e3');R(sx+31,209,3,10,'#7f9ca9');}else if(bio.kind==='desert'){R(sx+24,232-19,13,19,'#58825a');R(sx+27,201,7,13,'#719357');R(sx+9,220,10,10,'#cc8752');}else{R(sx+16,207,42,25,'#4b4146');R(sx+19,200,36,8,'#6c4a4b');R(sx+30,212,12,20,'#25272c');R(sx+31,214,3,7,'#e9c368');}}
 for(let i=0;i<3;i++){let x=((i*211+t*(20+i*4))%(world.width+40))-camera;if(x>-20&&x<500){let y=228+Math.sin(t*8+i)*1;R(x,y,8,4,'#e4d7b4');R(x+5,y-3,4,4,'#e4d7b4');R(x+7,y-4,2,3,'#d3a9a0');R(x+2,y+4,2,2,'#796756');}}
}
function drawPlayer(){if(!player)return;let x=Math.round(player.x-camera),y=Math.round(player.y),run=Math.abs(player.vx)>1,step=run?Math.sin(player.anim*15)*2:Math.sin(player.anim*3)*1,flash=player.invuln>0&&Math.floor(player.invuln*12)%2===0;if(flash)return;
 // short brown hair and face
 R(x+3,y+1+step,9,7,'#754a36');R(x+2,y+4+step,3,5,'#603b30');R(x+4,y+4+step,8,7,'#f1c49b');R(x+10,y+6+step,2,2,'#302b32');R(x+8,y+9+step,3,1,'#b66f69');
 // dress, sleeves, legs
 R(x+3,y+11+step,9,7,state.dress);R(x+1,y+12+step,3,5,'#e8c19c');R(x+11,y+12+step,3,5,'#e8c19c');R(x+2,y+17+step,12,3,state.dress);R(x+4,y+20+step,3,3,'#704d42');R(x+10,y+20-step,3,3,'#704d42');
 // headband + tiny bow
 R(x+3,y+3+step,8,2,'#d9b866');R(x+2,y+2+step,3,3,'#e78a91');
 // staff with animated star
 let sx=x+(player.dir>0?14:-2),sy=y+8+Math.sin(player.anim*5)*1;R(sx,sy,2,15,'#b78655');R(sx-1,sy-3,4,4,state.staff);if(Math.sin(state.gameTime*8)>0)R(sx-2,sy-5,2,2,'#fff0aa');}
function drawEnemy(e){let x=Math.round(e.x-camera),y=Math.round(e.y),bob=Math.round(Math.sin(e.phase*5)*2);if(x<-30||x>510||e.invisible)return;
 if(e.type==='mushroom'||e.type==='thorn'){let cap=e.type==='thorn'?'#d07857':'#d99d65';R(x+2,y+9+bob,12,10,'#85775c');R(x+4,y+7+bob,8,5,'#f0d6a5');R(x,y+3+bob,16,6,cap);R(x+2,y+bob,4,4,cap);R(x+10,y+2+bob,3,3,'#f4e4c4');R(x+4,y+12+bob,2,2,'#342c31');R(x+10,y+12+bob,2,2,'#342c31');if(e.type==='thorn'){R(x+5,y-2+bob,2,5,'#ece8b2');R(x+11,y-1+bob,2,4,'#ece8b2');}}
 else if(e.type==='bat'||e.type==='wisp'){let c=e.type==='wisp'?'#9b9be0':'#574f74';let wing=Math.sin(e.phase*14)>0?4:0;R(x+4,y+5+bob,9,10,c);R(x+1-wing,y+3+bob,6+wing,5,'#77759c');R(x+11,y+3+bob,5+wing,5,'#77759c');R(x+6,y+9+bob,2,2,'#ffe58f');R(x+10,y+9+bob,2,2,'#ffe58f');R(x+5,y+15+bob,2,3,c);R(x+11,y+15+bob,2,3,c);}
 else if(e.type==='ghost'){R(x+3,y+3+bob,11,15,'#deddf2');R(x+1,y+8+bob,4,7,'#c9cbe7');R(x+12,y+7+bob,4,8,'#c9cbe7');R(x+5,y+8+bob,2,3,'#514f7c');R(x+10,y+8+bob,2,3,'#514f7c');R(x+7,y+13+bob,3,2,'#a16e9d');}
 else if(e.type==='golem'){R(x+2,y+4+bob,13,15,'#827c71');R(x+4,y+1+bob,9,6,'#a19680');R(x+5,y+8+bob,2,3,'#e9ad67');R(x+10,y+8+bob,2,3,'#e9ad67');R(x,y+10+bob,4,8,'#69655f');R(x+14,y+11+bob,4,7,'#69655f');R(x+5,y+17+bob,4,4,'#605c58');R(x+11,y+17+bob,4,4,'#605c58');}
 else{R(x+2,y+5+bob,13,12,'#b7695d');R(x+5,y+2+bob,8,7,'#d49271');R(x+4,y+4+bob,2,5,'#793e43');R(x+11,y+4+bob,2,5,'#793e43');R(x+6,y+8+bob,2,2,'#ffec9c');R(x+11,y+8+bob,2,2,'#ffec9c');R(x+4,y+17+bob,3,4,'#694348');R(x+12,y+17+bob,3,4,'#694348');R(x+7,y-1+bob,4,5,'#f0bc78');}
 if(e.hp>1){R(x+2,y-6,13,2,'#343333');R(x+2,y-6,13*e.hp/(e.type==='golem'||e.type==='dragonling'?3:2),2,'#f07e73');}}
function drawNpc(){if(!world?.npc)return;let x=world.npc.x-camera,y=210;if(x<-30||x>510)return;R(x+3,y+3,10,9,'#866147');R(x+4,y+1,8,7,'#e9bd91');R(x+3,y,9,4,'#ad755e');R(x+2,y+10,12,9,'#6c9b79');R(x+4,y+19,3,3,'#4b443b');R(x+10,y+19,3,3,'#4b443b');R(x+5,y+5,2,2,'#3b3735');R(x+10,y+5,2,2,'#3b3735');if(Math.sin(state.gameTime*4)>0){R(x+8,y-10,2,4,'#f1d178');R(x+5,y-7,8,2,'#f1d178');}}
function drawObjects(){let bio=biomes[world?.biome||0];if(world){for(let c of world.coins){if(c.got)continue;let x=c.x-camera,y=c.y+Math.sin(state.gameTime*5+c.x)*2;if(x>-20&&x<500){R(x-4,y-5,8,10,'#b67b43');R(x-3,y-5,6,9,'#f1c65e');R(x-1,y-3,2,5,'#fff0a5');}}
 for(let q of world.questItems){if(q.got)continue;let x=q.x-camera;if(x>-20&&x<500){R(x-3,216,7,9,'#e59e48');R(x-1,211,4,5,'#5d9c58');R(x+2,209,3,3,'#80b568');}}
 for(let n of world.notes){if(n.read)continue;let x=n.x-camera;if(x>-20&&x<500){R(x-5,210,11,13,'#e9d9a8');R(x-3,213,7,1,'#968456');R(x-3,216,6,1,'#968456');R(x-2,208,5,2,'#b09357');if(n.glow){R(x-1,195,3,3,'#fff0a2');R(x-5,198,2,2,'#ffe081');}}}
 if(world.secret&&!world.secret.found){let x=world.secret.x-camera,y=world.secret.y;R(x-9,y-22,18,24,'#312b51');R(x-6,y-19,12,19,'#9b74c8');R(x-3,y-15,6,13,'#ecddff');R(x-11,y-24,22,3,bio.accent);if(Math.sin(state.gameTime*5)>0){R(x-14,y-28,3,3,'#fff3b2');R(x+12,y-17,3,3,'#fff3b2');}}
 // warm cabin at the start; it recedes as the quest begins
 if(state.level===1){let x=75-camera;if(x>-100&&x<500){R(x-11,203,52,29,'#795a43');R(x-16,197,62,7,'#a27a55');R(x-10,190,17,8,'#a27a55');R(x+6,211,12,21,'#453a39');R(x-8,207,9,9,'#d99e5d');R(x-8,208,7,7,'#f4cb75');R(x-8,229,50,3,'#9b7855');}}
 // gate
 let gx=world.gateX-camera;if(gx>-50&&gx<520){R(gx-8,192,8,40,'#4c4a4b');R(gx+24,192,8,40,'#4c4a4b');R(gx-12,186,48,8,'#b68b55');R(gx-3,198,30,34,'#382d43');R(gx+2,202,20,25,boss&&boss.hp>0?'#572d3b':'#9b80d2');R(gx+7,207,10,16,boss&&boss.hp>0?'#b8534f':'#e4d9ff');if(!boss||boss.hp<=0){R(gx+4,200+Math.sin(state.gameTime*4)*2,16,2,'#fff0b4');}}
 if(world.npc)drawNpc();for(let e of world.enemies)if(e.alive)drawEnemy(e);if(boss&&boss.hp>0)drawBoss();drawPlayer();
 for(let p of projectiles){let x=p.x-camera;if(x<-20||x>500)continue;if(p.type==='laser'){R(x-3,p.y-2,8,4,'#f082a4');R(x-1,p.y-1,4,2,'#ffe3c3');}else if(p.type==='rock'){R(x-4,p.y-4,8,8,'#6f6471');R(x-2,p.y-6,4,3,'#948291');}else if(p.type==='thorn'){R(x-2,p.y-5,4,9,'#9fcb75');R(x-4,p.y-1,8,2,'#d2dd89');}else if(p.type==='fire'){R(x-4,p.y-5,9,10,'#f48354');R(x-2,p.y-3,5,6,'#ffd77c');}else if(p.type==='wave'){R(x-9,p.y-5,18,6,'#ee8257');R(x-5,p.y-9,10,5,'#ffca73');}else{R(x-5,p.y-4,10,8,p.type==='moon'?'#78d9ed':'#f4d86c');R(x-2,p.y-2,4,4,'#fff4c2');}}
 for(let fx of effects){let x=fx.x-camera,y=fx.y;if(fx.type==='spark'){R(x-3,y-3,6,6,fx.color||'#fff1a0');}else if(fx.type==='hit'){R(x-5,y-5,3,3,'#fff3bd');R(x+3,y-2,3,3,'#ed9c83');}else if(fx.type==='coin'||fx.type==='burst'){for(let i=0;i<5;i++){let a=i*1.25+fx.t*8;R(x+Math.cos(a)*fx.t*35,y+Math.sin(a)*fx.t*35,3,3,fx.color||'#ffeb8f');}}else{R(x-5,y+fx.t*16,4,2,'#d9d4b8aa');R(x+3,y+fx.t*12,4,2,'#d9d4b8aa');}}
 if(boss&&boss.hp>0){R(160,47,160,8,'#312c38');R(161,48,158*boss.hp/boss.max,6,'#df6e65');text('DRAGONI I HIJES',240,43,7,'#fff0cb','center');}
 }
}
function drawBoss(){let x=boss.x-camera,y=boss.y;if(x<-100||x>550)return;let c=boss.flash?'#fff1c8':'#8c4c56';R(x-26,y+8,54,30,c);R(x-15,y,31,20,'#a75b5d');R(x-19,y-11,25,17,'#b96c63');R(x-21,y-17,7,13,'#d89b6e');R(x-6,y-18,7,13,'#d89b6e');R(x-14,y-6,4,4,'#ffd778');R(x+1,y-6,4,4,'#ffd778');R(x+6,y-1,8,5,'#633b43');let flap=Math.sin(boss.phase*7)*6;R(x-44,y+7+flap,24,7,'#633d54');R(x-48,y-5+flap,10,15,'#895368');R(x+21,y+7-flap,24,7,'#633d54');R(x+32,y-5-flap,10,15,'#895368');R(x-23,y+32,9,7,'#553b43');R(x+13,y+32,9,7,'#553b43');R(x+23,y+17,18,4,'#77454c');R(x+39,y+15,7,3,'#d79865');}
function render(){ctx.clearRect(0,0,480,270);drawBackground();if(world)drawObjects();else{let home=levelData(1);world=home;camera=0;drawObjects();world=null;}}
function frame(now){let dt=Math.min(.033,(now-lastTime)/1000||0);lastTime=now;if(state.screen==='game')update(dt);render();requestAnimationFrame(frame);}
state.gameTime=0;requestAnimationFrame(frame);
})();
