import sys
from ink import *
import look, roster
SP=sys.argv[1]; O='../originals/'
rows=[('ember','ember/decks','m_5_0_front'),('rime','rime/rampart','m_1_4_front'),('ruins','ruins/vault','m_0_2_front'),('tide','tide/spiral','m_6_1_front'),('ruins','sovereign','t_sovereign_front')]
s=Img(560,200*len(rows),(0,0,0))
for i,(pl,key,old) in enumerate(rows):
    g=load(O+f'env_{['ruins','rime','dunes','city','bloom','ember','tide','rift'].index(pl)}.png'); 
    c=Img(560,196)
    for y in range(196):
        a=((y+100)*g.w+60)*4; c.p[y*560*4:(y+1)*560*4]=g.p[a:a+560*4]
    s.blit(c,0,i*200)
    a=load(O+old+'.png'); b=look.draw(key)
    s.blit(a,150-a.w//2,i*200+98-a.h//2); s.blit(b,400-b.w//2,i*200+98-b.h//2)
s.save(SP+'/p2.png')
