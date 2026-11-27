// Deterministic stippling keeps the moon stable across resizes.
const canvas = document.querySelector("#moon");
function drawMoon() {
  const { width, height } = canvas.getBoundingClientRect();
  const scale = Math.min(window.devicePixelRatio || 1, 2);
  canvas.width = Math.round(width * scale);
  canvas.height = Math.round(height * scale);
  const ctx = canvas.getContext("2d");
  ctx.scale(scale, scale);
  const x = width * .54, y = height * .49, r = Math.min(width * .26, height * .34);
  let seed = 519;
  function random() {
    seed = (seed * 16807) % 2147483647;
    return seed / 2147483647;
  }
  for (let i = 0; i < 160; i++) {
    ctx.fillStyle = 'rgba(229,237,238,' + (.12 + random() * .5) + ')';
    ctx.fillRect(random() * width, random() * height, 1 + random(), 1);
  }
  ctx.save();
  ctx.translate(x, y);
  ctx.rotate(-.36);
  function orbit(radius, from=0, to=2*Math.PI) {
    ctx.beginPath();
    ctx.ellipse(0, 0, r * radius, r * radius * .48, 0, from, to);
    ctx.strokeStyle = 'rgba(169,217,214,.5)';
    ctx.lineWidth = .8;
    ctx.stroke();
  }
  orbit(1.74);
  orbit(1.98);
  const glow = ctx.createRadialGradient(0, 0, r * .92, 0, 0, r * 1.4);
  glow.addColorStop(0, '#9be2cd35');
  glow.addColorStop(1, '#9be2cd00');
  ctx.fillStyle = glow;
  ctx.fillRect(-r*1.4,-r*1.4,r*2.8,r*2.8);
  ctx.beginPath();
  ctx.arc(0,0,r,0,2*Math.PI);
  ctx.fillStyle='#272e47';
  ctx.fill();
  ctx.save();
  ctx.clip();
  const craters = Array.from({length:26},()=>[random()*2-1,random()*2-1,.025+random()*.14]);
  for(let dy=-r;dy<r;dy+=2) {
    for(let dx=-r;dx<r;dx+=2) {
      const u=dx/r,v=dy/r,z=Math.sqrt(1-u*u-v*v);
      if(!Number.isFinite(z)) continue;
      const light = Math.max(0,-.68*u-.51*v+.42*z);
      let shade=light;
      for(const [cx,cy,cr] of craters) {
        const d=((u-cx)**2+(v-cy)**2)/(cr*cr);
        if(d<1) shade *= .72 + .28*d;
        else if(d<1.26) shade+=.16 * light;
      }
      shade=Math.min(1,Math.max(0,shade+.04*Math.sin(u*27+Math.sin(v*48))+random()*.29-.16));
      ctx.fillStyle='rgba(188,239,223,'+shade+')';
      ctx.fillRect(dx,dy,2,1.8);
    }
  }
  ctx.restore();
  orbit(1.74,.12,Math.PI-.12);
  ctx.fillStyle='#bdf3db';ctx.beginPath();ctx.arc(r*1.74*Math.cos(2.38),r*1.74*.48*Math.sin(2.38),3,0,Math.PI*2);ctx.fill();
  ctx.restore();
}
new ResizeObserver(drawMoon).observe(canvas);

const el = id => document.getElementById(id);
let repair;
let repairs = 0;
function setSession(active, cancelled = false) {
  clearTimeout(repair);
  repairs = 0;
  const failed = active && el("fail").checked;
  el("phase").textContent = failed ? "尚未确认开启" : active ? "会话进行中" : cancelled ? "已取消会话" : "定时已结束";
  el("timer").textContent = active ? "30:00" : "00:00";
  el("intent").textContent = active ? "防止休眠" : "默认休眠";
  el("actual").textContent = active && !failed ? "防止休眠" : "默认休眠";
  el("fail").disabled = active;
  el("cancel").hidden = !active;
  el("start").disabled = active;
  el("start").textContent = failed ? "等待确认" : active ? "会话已开启" : "重新开启";
  el("drift").disabled = !active || failed;
  el("expire").disabled = !active;
  el("event").textContent = failed ? "写入失败，系统仍允许休眠。你可以取消会话后再试。" : active ? "定时已设好。试着模拟一次外部改写。" : "已释放会话，恢复系统休眠设置。";
}
el("cancel").addEventListener("click", () => setSession(false, true));
el("start").addEventListener("click", () => setSession(true));
el("expire").addEventListener("click", () => setSession(false));
el("drift").addEventListener("click", () => {
  el("actual").textContent = "默认休眠";
  el("drift").disabled = true;
  el("event").textContent = "外部设置发生变化。下一次核对将比较两者。";
  repair = setTimeout(() => {
    el("actual").textContent = "防止休眠";
    el("drift").disabled = false;
    el("event").textContent = "已按会话意图恢复。本次会话共修复 " + (++repairs) + " 次。";
  }, 1800);
});
