const menuToggle=document.getElementById('menu-toggle');
const sidebarContent=document.getElementById('sidebar-content');
const menuStorageKey='resido-guide-comptabilite-menu-reduit';
function setMenuCollapsed(collapsed){
  document.body.classList.toggle('menu-collapsed',collapsed);
  sidebarContent.hidden=collapsed;
  menuToggle.setAttribute('aria-expanded',String(!collapsed));
  const label=collapsed?'Déployer le menu':'Réduire le menu';
  menuToggle.setAttribute('aria-label',label);
  menuToggle.title=label;
  menuToggle.textContent=collapsed?'☰':'‹';
}
menuToggle.hidden=false;
try{setMenuCollapsed(localStorage.getItem(menuStorageKey)==='true');}catch{setMenuCollapsed(false);}
menuToggle.addEventListener('click',()=>{
  const collapsed=!document.body.classList.contains('menu-collapsed');
  setMenuCollapsed(collapsed);
  try{localStorage.setItem(menuStorageKey,String(collapsed));}catch{}
});
