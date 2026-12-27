const burger = document.querySelector('.burger');
const nav = document.getElementById('nav');
const setMenu = open => {
  nav.classList.toggle('open', open);
  burger.setAttribute('aria-expanded', open);
};
burger.onclick = () => setMenu(!nav.classList.contains('open'));
nav.onclick = () => setMenu(false);

document.querySelectorAll('[data-open]').forEach(button => button.onclick = () => {
  document.querySelectorAll('dialog[open]').forEach(d => d.close());
  document.getElementById(button.dataset.open).showModal();
});

// click on the dark backdrop closes the pop-up
document.querySelectorAll('dialog').forEach(d => d.onclick = e => { if (e.target === d) d.close(); });

document.querySelectorAll('.eye').forEach(button => button.onclick = () => {
  const input = button.previousElementSibling;
  input.type = input.type === 'password' ? 'text' : 'password';
});

// shortcut: nothing is sent anywhere, connect a backend or form service before real use
document.getElementById('contact').onsubmit = e => {
  e.preventDefault();
  e.target.reset();
  document.getElementById('thanks').showModal();
};
