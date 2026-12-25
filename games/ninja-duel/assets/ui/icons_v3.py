# (DESIGN 25/12, audit UI 28) One symbol per gesture: the techniques that shared a
# picture with another of the same kit get their own. Same grid and ink as
# generate_icons.py (64 box, black on transparent, 128 px).
import subprocess, os
S='fill="#000"'; L='fill="none" stroke="#000" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"'
def flame(x,y,k):
    return f'<path {S} transform="translate({x} {y}) scale({k})" d="M0 -26 C 3 -14, 14 -10, 14 4 C 14 14, 8 20, 0 20 C -8 20, -14 14, -14 4 C -14 -4, -9 -8, -7 -14 C -4 -7, -2 -5, -1 -5 C -1 -12, -1 -19, 0 -26 Z"/>'
I={
'phoenix': flame(20,40,.62)+flame(44,40,.62)+flame(32,22,.6),
'fireball': f'<circle {S} cx="38" cy="36" r="18"/><path {S} d="M24 26 C 14 24, 8 18, 4 10 C 14 14, 18 14, 22 18 Z M22 40 C 12 42, 6 46, 2 52 C 12 50, 18 48, 24 46 Z M26 32 C 14 32, 8 30, 2 28 C 10 36, 16 38, 24 38 Z"/><circle fill="#fff" cx="42" cy="32" r="6"/>',
'crow': f'<path {S} d="M4 30 C 16 22, 24 20, 30 24 L36 16 L42 20 L38 26 C 46 26, 54 30, 60 38 C 50 34, 42 34, 36 36 L30 46 L26 36 C 18 36, 10 34, 4 30 Z"/><circle fill="#fff" cx="38" cy="21" r="1.8"/>',
'palms64': ''.join(f'<circle {S} cx="{32+24*__import__("math").cos(a*0.7854):.1f}" cy="{32+24*__import__("math").sin(a*0.7854):.1f}" r="4"/>' for a in range(8))+f'<path {S} transform="translate(32 33) scale(.42) translate(-32 -32)" d="M18 60 L16 34 L10 24 C 8 20, 13 17, 16 21 L20 28 L20 8 C 20 4, 26 4, 26 8 L26 26 L28 4 C 28 0, 34 0, 34 4 L33 26 L36 7 C 36 3, 42 3, 42 7 L39 28 L44 13 C 45 9, 51 10, 50 14 L44 40 L40 60 Z"/>',
'coffin': f'<path {S} d="M10 58 C 10 40, 16 30, 22 26 L22 12 C 22 8, 28 8, 28 12 L28 22 L30 8 C 30 4, 36 4, 36 8 L35 22 L38 10 C 38 6, 44 6, 44 10 L42 26 C 48 30, 54 40, 54 58 Z"/><circle fill="#fff" cx="22" cy="46" r="3"/><circle fill="#fff" cx="34" cy="50" r="3"/><circle fill="#fff" cx="44" cy="44" r="2.5"/>',
'dune': f'<path {S} d="M2 54 C 10 30, 22 18, 36 18 C 48 18, 56 26, 58 34 C 52 30, 44 30, 40 36 C 46 36, 52 40, 54 46 C 46 42, 38 44, 34 50 L62 54 Z"/>',
'shield': f'<path {S} d="M32 4 L56 12 C 56 36, 46 52, 32 60 C 18 52, 8 36, 8 12 Z"/><circle fill="#fff" cx="24" cy="24" r="3"/><circle fill="#fff" cx="38" cy="20" r="2.5"/><circle fill="#fff" cx="32" cy="34" r="3"/><circle fill="#fff" cx="42" cy="38" r="2.5"/><circle fill="#fff" cx="24" cy="40" r="2.5"/>',
'kick': f'<path {S} d="M6 58 L14 52 L30 36 L40 22 L56 8 C 60 6, 62 10, 60 14 L50 26 L46 30 L48 34 L36 38 L20 54 L12 60 Z"/><path fill="none" stroke="#000" stroke-width="4" stroke-linecap="round" d="M44 46 L58 52 M38 52 L48 60 M50 40 L62 42"/>',
'clones': f'<circle {S} cx="32" cy="14" r="7"/><path {S} d="M22 40 C 22 26, 26 22, 32 22 C 38 22, 42 26, 42 40 Z"/><circle {S} cx="14" cy="28" r="6"/><path {S} d="M5 52 C 5 40, 9 36, 14 36 C 19 36, 23 40, 23 52 Z"/><circle {S} cx="50" cy="28" r="6"/><path {S} d="M41 52 C 41 40, 45 36, 50 36 C 55 36, 59 40, 59 52 Z"/>',
'blades': f'<path {S} d="M6 16 C 26 10, 46 12, 60 22 C 44 18, 26 18, 6 16 Z"/><path {S} d="M4 34 C 24 28, 44 30, 60 40 C 42 36, 24 36, 4 34 Z"/><path {S} d="M8 52 C 26 46, 44 48, 58 58 C 42 54, 26 54, 8 52 Z"/>',
'slash': f'<path {S} d="M8 58 L52 6 L58 10 L16 62 Z"/><path {S} d="M24 20 L32 26 L26 30 L36 38 L30 40 L40 48 L28 44 L32 40 L22 34 L28 30 L18 24 Z"/>',
}
os.makedirs('icons',exist_ok=True)
for n,s in I.items():
    svg=f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="128" height="128">{s}</svg>'
    open(f'/tmp/icon_{n}.svg','w').write(svg)
    subprocess.run(['rsvg-convert','-w','128','-h','128','-o',f'icons/icon_{n}.png',f'/tmp/icon_{n}.svg'],check=True)
print(list(I))
