"""The 3D models of Lumber Empire.  Blender -b --factory-startup -P tools/build_models.py"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE + '/../addons/bt_engine/tools')
from models_common import *
BARK, WOOD, PALE, STEEL, GLASS, CREAM = '#7d5233', '#b9784a', '#e2b47a', '#cdd5da', '#9fdcf2', '#fff1d6'
bit(); cloud(); slab(); disc(); star(); pine(); bush(flower='#ff9ab8'); bush('berries', flower='#e8442e'); rock(); grass(); flower(); flower('flower2', '#ffd24a', '#e8783a'); lamp()

# ---- the life of a tree ----
def crown(m, balls, leaf, s=1.0, y0=0.0):
    for i, (x, y, z, r) in enumerate(balls): m.ball((r * s, r * .86 * s, r * s), (x * s, y * s + y0, z * s), leaf, n=3, lumps=.17, seed=i + 3, joint=sway(.7, .4))
m = Model('sapling'); m.ball((.22, .07, .22), (0, .01, 0), '#8a5a36', lumps=.2); m.tube([(0, 0, 0), (.01, .18, 0), (0, .36, 0)], [.028, .022, .014], '#6fae44', joint=sway(2))
for a, y, l in ((.4, .2, .15), (3.5, .26, .15), (1.9, .34, .13), (5.1, .36, .12)): m.ball((l, .025, l * .55), (math.cos(a) * l, y + .05, math.sin(a) * l), ('#7cc24a', '#a8e062'), r=(0, -math.degrees(a), 24), joint=sway(2))
m = Model('young'); m.tube([(0, 0, 0), (.02, .4, 0), (0, .75, 0)], [.085, .06, .045], BARK); crown(m, ((0, 1.0, 0, .36), (.22, .84, .08, .24), (-.22, .86, .06, .25), (0, .82, .22, .22), (.02, .84, -.22, .23)), ('#4f963c', '#a2d058'))
m = Model('grown'); m.tube([(0, 0, 0), (.05, .5, 0), (-.03, 1.05, .02), (0, 1.5, 0)], [.2, .13, .11, .08], BARK); [m.tube([(0, .03, 0), (math.cos(a) * .22, .04, math.sin(a) * .22), (math.cos(a) * .36, -.02, math.sin(a) * .36)], [.09, .06, .02], BARK, n=6) for a in (.3, 1.6, 2.9, 4.1, 5.3)]
m.tube([(0, .95, 0), (.3, 1.25, .05)], [.06, .04], BARK); m.tube([(0, 1.05, 0), (-.32, 1.35, .05)], [.06, .04], BARK)
crown(m, ((0, 2.0, 0, .58), (.45, 1.68, .1, .42), (-.45, 1.72, .12, .44), (.05, 1.62, .46, .42), (-.05, 1.66, -.46, .44), (.3, 1.95, -.25, .38), (-.28, 2.02, .24, .38)), ('#2f7a30', '#78b84a'))
m = Model('old'); m.tube([(0, 0, 0), (.06, .6, 0), (-.04, 1.3, .03), (.02, 1.9, 0)], [.36, .24, .2, .13], '#6b452b'); [m.tube([(0, .1, 0), (math.cos(a) * .36, .08, math.sin(a) * .36), (math.cos(a) * .64, -.03, math.sin(a) * .64)], [.15, .09, .02], '#6b452b', n=6) for a in (.1, 1.2, 2.3, 3.3, 4.4, 5.4)]
for a, y in ((.2, 1.2), (2.3, 1.35), (4.3, 1.25)): m.tube([(0, y, 0), (math.cos(a) * .4, y + .25, math.sin(a) * .4), (math.cos(a) * .75, y + .55, math.sin(a) * .75)], [.11, .08, .05], '#6b452b')
crown(m, ((0, 2.75, 0, .68), (.68, 2.15, .15, .55), (-.66, 2.2, .2, .57), (.12, 2.1, .7, .54), (-.1, 2.15, -.7, .56), (.5, 2.55, -.4, .48), (-.48, 2.6, .36, .48), (.45, 2.5, .48, .42), (-.5, 2.5, -.45, .44)), ('#1f5c33', '#5aa04a'))
m.ball((.11, .15, .05), (.0, .95, .2), '#3a2418'); [m.ball(.05, (.6 * math.cos(i * 2.4), 2.2 + .35 * math.sin(i), .62 * math.sin(i * 2.4)), '#ffd24a', n=1, mat=GLOW) for i in range(7)]
for i in range(4): a = i * 1.6 + .5; m.cyl(.035, .1, (.4 * math.cos(a), 0, .4 * math.sin(a)), CREAM, n=7); m.ball((.08, .06, .08), (.4 * math.cos(a), .11, .4 * math.sin(a)), '#e8442e', cut=0.0)
m = Model('stump'); m.cyl(.22, .24, (0, 0, 0), BARK, top=.18, n=14); m.cyl(.165, .03, (0, .23, 0), PALE, n=14, bevel=.01); m.ring(.1, .008, (0, .262, 0), '#b9834e', r=(90, 0, 0), n=14, m=5); m.ring(.05, .008, (0, .262, 0), '#b9834e', r=(90, 0, 0), n=10, m=5); [m.tube([(0, .05, 0), (math.cos(a) * .3, -.02, math.sin(a) * .3)], [.08, .02], BARK, n=6) for a in (.3, 1.9, 3.3, 4.8)]
m = Model('log', ground=False, ao=.6); m.cyl(.15, 1.1, (-.55, 0, 0), BARK, n=14, r=(0, 0, -90)); [m.cyl(.125, .03, (x, 0, 0), PALE, n=14, r=(0, 0, -90), bevel=.005) for x in (-.57, .54)]; [m.ring(.07, .007, (x, 0, 0), '#b9834e', r=(0, 90, 0), n=12, m=5) for x in (-.575, .575)]
m = Model('chip', ground=False, ao=0); m.box((.16, .03, .08), (0, 0, 0), PALE, bevel=.005)
m = Model('leaf', ground=False, ao=0); m.ball((.09, .012, .05), (0, 0, 0), '#8fd058', n=1)

# ---- the team ----
def axe(m): m.cyl(.028, .75, (.42, .3, .3), '#a86a3c', n=8, r=(30, 0, 0), joint=HAND); m.box((.05, .17, .26), (.42, .84, .66), STEEL, bevel=.02, r=(30, 0, 0), mat=METAL, joint=HAND)
def can(m): m.cyl(.13, .22, (.44, .34, .3), '#3f9fd0', top=.11, n=14, joint=HAND, mat=SHINY); m.tube([(.44, .4, .4), (.44, .52, .56)], [.035, .025], '#3f9fd0', joint=HAND); m.ring(.1, .018, (.44, .58, .28), '#2b7aa8', n=14, m=6, r=(0, 90, 0), joint=HAND)
def saw(m): m.box((.03, .16, .6), (.42, .42, .42), STEEL, bevel=.01, joint=HAND, mat=METAL); m.box((.06, .2, .12), (.42, .4, .14), '#e8783a', bevel=.03, joint=HAND)
biped('bear', 'bear', '#d0503c', '#3f5570', hat=helmet('#ffc83a'), hold=axe); biped('otter', 'otter', '#e8a62c', '#4a5a40', hat=helmet('#ffc83a'), hold=axe)
biped('rabbit', 'rabbit', '#5fae5a', '#5a6a9a', hat=straw, hold=can); biped('fox', 'fox', '#4a86c8', '#4a4f66', hat=cap('#e8a62c'), hold=saw); biped('dog', 'dog', '#8a5ab8', '#3f4560', apron='#e2b47a'); biped('goat', 'goat', '#3f9a86', '#4f4664', scarf='#ffd24a')
m, hy, hz = quad('deer', '#c98a4b', '#f6e4c8', long=.8, tall=.85, fat=.25, legs=.05, head=.2, neck=.42)
[m.ball((.16, .05, .08), (.24 * k, hy + .1, hz - .05), '#c98a4b', r=(0, 0, 25 * k)) for k in (-1, 1)]; [m.tube([(.08 * k, hy + .15, hz - .04), (.2 * k, hy + .42, hz - .1), (.3 * k, hy + .55, hz)], [.03, .025, .01], '#8c6a44') for k in (-1, 1)]; [m.tube([(.17 * k, hy + .36, hz - .08), (.1 * k, hy + .55, hz)], [.022, .008], '#8c6a44') for k in (-1, 1)]; m.ball(.07, (0, .98, -.5), '#ffffff', joint=tail(.4, 0, -.45))
m, hy, hz = quad('elephant', '#9aa6b8', '#b4bfce', long=1.5, tall=1.15, fat=.58, legs=.17, head=.42, neck=.35, muzzle=.1)
[m.ball((.4, .42, .07), (.5 * k, hy + .05, hz - .1), '#9aa6b8', r=(0, 22 * k, 0), joint=wing(k, .2, hy)) for k in (-1, 1)]; m.tube([(0, hy - .05, hz + .35), (0, hy - .4, hz + .58), (0, hy - .9, hz + .56), (0, hy - 1.05, hz + .74)], [.17, .13, .09, .07], '#9aa6b8', joint=tail(.25, 0, hz + .3)); [m.tube([(.2 * k, hy - .22, hz + .3), (.22 * k, hy - .42, hz + .55)], [.05, .015], CREAM) for k in (-1, 1)]
m = Model('squirrel'); m.blob([((0, .2, 0), (.11, .16, .12), '#c8642c'), ((0, .2, .07), (.07, .12, .07), CREAM), ((0, .4, .06), (.1, .09, .11), '#c8642c'), ((0, .22, -.16), (.07, .14, .07), '#e0783a'), ((0, .42, -.2), (.1, .14, .09), '#e0783a')], voxel=.03); m.eyes(.06, .42, .14, .02); [m.cyl(.03, .08, (.06 * k, .46, .04), '#c8642c', top=.005, n=6) for k in (-1, 1)]
m = Model('bird', ground=False); m.ball((.09, .08, .17), (0, 0, 0), '#3f8fe0'); m.ball((.075, .07, .08), (0, .05, .15), '#3f8fe0'); m.ball((.07, .05, .1), (0, -.04, .05), CREAM); m.cyl(.025, .07, (0, .04, .22), '#f0a830', top=.003, n=6, r=(90, 0, 0)); [m.ball((.19, .015, .09), (.2 * k, .03, 0), '#2b6fc0', joint=wing(k, .05, .03)) for k in (-1, 1)]; m.ball((.05, .012, .1), (0, .01, -.2), '#2b6fc0')
m = Model('bee', ground=False, ao=.2); m.ball((.05, .05, .08), (0, 0, 0), '#ffc62e'); m.ball((.052, .052, .02), (0, 0, -.02), '#3a2a18'); [m.ball((.06, .008, .035), (.05 * k, .05, 0), '#ffffff', joint=wing(k, 0, .04)) for k in (-1, 1)]
m = Model('hive'); [m.cyl(.03, .5, (x, 0, z), WOOD, n=6) for x in (-.18, .18) for z in (-.15, .15)]; m.box((.5, .26, .44), (0, .46, 0), '#ffd24a', bevel=.04); m.box((.5, .24, .44), (0, .74, 0), '#ffffff', bevel=.04); m.box((.6, .07, .54), (0, .99, 0), '#e8783a', bevel=.03); m.box((.24, .04, .03), (0, .52, .22), '#3a2418', bevel=.01)

# ---- the works: one building for each step of the company ----
def win(m, x, y, z, w=.3, h=.34): m.box((w + .1, h + .1, .06), (x, y - .05, z), CREAM, bevel=.02); m.box((w, h, .09), (x, y, z), GLASS, bevel=.01, mat=WINDOW)
m = Model('camp'); m.roof((1.3, 1.0, 1.3), (0, .02, 0), ('#e8a62c', '#f6cf6a')); m.poly([(-.22, 0), (.22, 0), (0, .62)], .05, (0, .02, .48), '#7a4a2c', r=(-32, 0, 0)); m.cyl(.03, .5, (.9, 0, .5), WOOD, n=6); [m.ball((.06, .13, .06), (.95 + x, .14, .1 + z), '#ff9a2a', mat=GLOW, n=1) for x, z in ((0, 0), (.07, .05), (-.06, .05))]; [m.cyl(.04, .4, (.95 - .2 * math.cos(a), .03, .1 - .2 * math.sin(a)), BARK, n=6, r=(0, -math.degrees(a), -80)) for a in (.3, 2.4, 4.4)]
m = Model('mill'); [m.cyl(.07, 1.3, (x, 0, z), WOOD, n=8) for x in (-1.1, 1.1) for z in (-.65, .65)]; m.roof((2.3, .6, 1.5), (0, 1.25, 0), '#c8523a', over=.12); m.box((2.1, .1, .6), (0, .5, 0), WOOD, bevel=.02); [m.box((.1, .5, .5), (x, 0, 0), BARK, bevel=.02) for x in (-.8, .8)]; m.cyl(.34, .03, (.1, .55, -.015), STEEL, n=28, r=(90, 0, 0), bevel=0, mat=METAL, joint=turnz(.1, .55, 9)); [m.box((.07, .07, .03), (.1 + .35 * math.cos(a), .52 + .35 * math.sin(a), 0), STEEL, r=(0, 0, math.degrees(a)), bevel=0, mat=METAL, joint=turnz(.1, .55, 9)) for a in [i * math.tau / 14 for i in range(14)]]
m = Model('shop'); m.box((1.9, 1.0, 1.3), (0, 0, 0), PALE, bevel=.04); [m.box((1.94, .03, 1.34), (0, .22 + i * .2, 0), '#c8905a', bevel=0) for i in range(4)]; m.roof((1.9, .65, 1.3), (0, 1.0, 0), '#3f8a6a', over=.16); m.box((.5, .74, .1), (-.5, 0, .64), BARK, bevel=.03); win(m, .35, .4, .65, .7, .36); m.cyl(.11, .75, (.6, 1.15, -.3), '#b8553c', n=10); m.box((.9, .26, .06), (0, 1.1, .72), '#ffd24a', bevel=.03)
m = Model('factory'); m.box((2.6, 1.15, 1.5), (0, 0, 0), '#d88a58', bevel=.04); m.box((2.66, .18, 1.56), (0, 0, 0), '#8a7a6c', bevel=.03)
for i in range(3): m.poly([(-.43, 0), (.43, 0), (.43, .5)], 1.5, (-.87 + i * .87, 1.12, 0), '#4a7fa8'); m.box((.03, .34, 1.2), (-.42 + i * .87, 1.17, 0), GLASS, bevel=0, mat=WINDOW); win(m, -.87 + i * .87, .45, .76, .46, .4) if i != 1 else m.box((.7, .85, .1), (0, 0, .74), BARK, bevel=.03)
[m.cyl(.13, 1.0, (x, 1.3, -.5), '#e8dcc6', top=.1, n=12) for x in (-.9, .7)]; m.cyl(.1, .2, (1.5, 0, .5), '#5fae5a', n=10)
m = Model('office'); m.box((1.7, 2.1, 1.3), (0, 0, 0), PALE, bevel=.05); [m.box((1.76, .08, 1.36), (0, y, 0), WOOD, bevel=.02) for y in (.66, 1.34, 2.04)]
for y in (.9, 1.56): [win(m, x, y - .12, .66, .32, .36) for x in (-.5, 0, .5)]
win(m, -.45, .2, .66, .4, .36); m.box((.44, .58, .1), (.4, 0, .64), '#3f7a5a', bevel=.03); m.box((1.9, .1, 1.5), (0, 2.12, 0), '#3f8a6a', bevel=.03); [m.ball((.2, .13, .2), (x, 2.28, z), ('#3f8f3a', '#8fce5c'), lumps=.2, joint=sway(.3)) for x in (-.6, 0, .6) for z in (-.4, .4)]; m.tube([(0, 2.2, 0), (0, 2.9, 0)], .03, WOOD); m.poly([(0, 0), (.5, .15), (0, .3)], .02, (.02, 2.6, 0), '#e8442e', joint=sway(1, 2.4))
# ---- the goods, which ride on the belt ----
def good(n): return Model('g_' + n, ao=.7)
m = good('planks'); [m.box((.5, .05, .11), (0, .055 * (i // 3), -.12 + .12 * (i % 3)), (PALE, '#eec592')[i % 2], bevel=.01) for i in range(9)]
m = good('crate'); m.box((.36, .34, .36), (0, 0, 0), PALE, bevel=.02); [m.box((.4, .05, .4), (0, y, 0), WOOD, bevel=.01) for y in (0, .29)]; [m.box((.05, .34, .05), (x, 0, z), WOOD, bevel=.01) for x in (-.175, .175) for z in (-.175, .175)]
m = good('chair'); m.box((.3, .05, .3), (0, .22, 0), PALE, bevel=.015); [m.box((.04, .22, .04), (x, 0, z), WOOD, bevel=.01) for x in (-.12, .12) for z in (-.12, .12)]; [m.box((.04, .34, .04), (x, .25, -.13), WOOD, bevel=.01) for x in (-.12, .12)]; [m.box((.26, .06, .03), (0, y, -.13), PALE, bevel=.01) for y in (.36, .48)]
m = good('table'); m.box((.56, .05, .36), (0, .28, 0), PALE, bevel=.02); [m.cyl(.025, .28, (x, 0, z), WOOD, n=8) for x in (-.22, .22) for z in (-.13, .13)]; m.cyl(.04, .09, (0, .33, 0), '#3f9fd0', n=8); m.ball(.06, (0, .46, 0), '#ff8fb0', n=1)
m = good('cabin'); m.box((.5, .3, .4), (0, 0, 0), WOOD, bevel=.02); [m.cyl(.035, .54, (-.27, .05 + i * .08, .2), BARK, n=8, r=(0, 0, -90)) for i in range(4)]; m.roof((.5, .24, .4), (0, .3, 0), '#c8523a', over=.06); m.box((.12, .2, .04), (0, 0, .22), '#5a3a22', bevel=.01)
m = good('tower'); [m.box((.42 - i * .07, .22, .42 - i * .07), (0, i * .24, 0), (PALE, '#eec592')[i % 2], bevel=.02) for i in range(4)]; [m.box((.36 - i * .07, .11, .44 - i * .07), (0, .06 + i * .24, 0), GLASS, bevel=.01, mat=WINDOW) for i in range(4)]; m.ball((.13, .09, .13), (0, .98, 0), ('#3f8f3a', '#8fce5c'), lumps=.2)
m = Model('belt'); m.box((3.4, .1, .62), (0, .3, 0), '#4a4f5c', bevel=.04); [m.cyl(.06, .66, (x, .33, -.33), STEEL, n=10, r=(90, 0, 0), mat=METAL) for x in (-1.6, 1.6)]; [m.box((.08, .32, .5), (x, 0, 0), '#e8a62c', bevel=.02) for x in (-1.4, 0, 1.4)]
m = Model('truck'); m.box((2.1, .14, .84), (0, .32, 0), '#3a3f4c', bevel=.03); m.box((.66, .78, .84), (.78, .36, 0), '#e8783a', bevel=.1); m.box((.1, .32, .68), (1.08, .74, 0), GLASS, bevel=.02, mat=WINDOW); [m.box((.36, .3, .06), (.8, .74, .41 * k), GLASS, bevel=.02, mat=WINDOW) for k in (-1, 1)]; [m.box((.06, .5, .06), (x, .44, .38 * k), WOOD, bevel=.01) for x in (-.95, -.3, .32) for k in (-1, 1)]
for x in (-.65, .7):
    for k in (-1, 1): m.cyl(.24, .16, (x, .24, .36 * k - .08), '#2b2b33', n=18, r=(90, 0, 0), joint=None); m.cyl(.11, .2, (x, .24, .36 * k - .1), STEEL, n=12, r=(90, 0, 0), mat=METAL)
[m.ball(.07, (1.12, .5, .28 * k), '#fff0b0', mat=GLOW, n=1) for k in (-1, 1)]
m = Model('hill', ao=.3); m.ball((1, .5, 1), (0, 0, 0), ('#5f9e48', '#9ad068'), n=3, lumps=.1, cut=0.0)
m = Model('mount', ao=.4); m.cyl(1, 1.5, (0, 0, 0), ('#6f86a0', '#a8bccc'), top=.06, n=9, bevel=.02); m.cyl(.33, .5, (0, 1.02, 0), '#ffffff', top=.05, n=9, bevel=.02)
m = Model('bridge'); [m.box((.24, .07, .9), (-.72 + i * .24, .2 + .16 * math.cos((i - 3) * .45), 0), PALE, bevel=.02) for i in range(7)]; [m.tube([(-.85, .5, .42 * k), (0, .72, .42 * k), (.85, .5, .42 * k)], .035, WOOD) for k in (-1, 1)]; [m.cyl(.04, .5, (x, .05, .42 * k), WOOD, n=6) for x in (-.8, .8) for k in (-1, 1)]
save(HERE + '/../assets/models.bin')
