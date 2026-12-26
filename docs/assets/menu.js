const b=document.querySelector('.menu'),l=document.getElementById('links');
const set=o=>{l.classList.toggle('open',o);b.setAttribute('aria-expanded',o);b.textContent=o?'Close':'Menu'};
b.onclick=()=>set(!l.classList.contains('open'));
document.addEventListener('keydown',e=>{if(e.key==='Escape'&&l.classList.contains('open')){set(false);b.focus()}});
