# dev tool: gives every baked body new acting (terror, wounds, crawling, convulsions) on top of its own captured run
# usage: python3 tools/act.py <raw folder> <out folder> [preview.png] [names...]
import numpy as np, json, sys, os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from act_rig import rig
s,c,pi=np.sin,np.cos,np.pi
def ax(a,d): d=np.radians(d); C,S=c(d),s(d); return np.array({'x':[[1,0,0],[0,C,-S],[0,S,C]],'y':[[C,0,S],[0,1,0],[-S,0,C]],'z':[[C,-S,0],[S,C,0],[0,0,1]]}[a])
def nz(v): v=np.asarray(v,float); return v/np.linalg.norm(v)
def frame(u,h): u=nz(u); h=np.asarray(h,float); h=nz(h-u*(h@u)); return np.stack([u,h,np.cross(u,h)],1)
def orth(M): U,_,V=np.linalg.svd(M); return U@np.diag([1,1,np.linalg.det(U@V)])@V
# pitch x>0 leans forward. sides: L is +x. every clip returns chest turn, head turn, arms, legs (upper direction, lower direction), whole body roll, and which base pose carries it
def flail(p,sd): return [(sd*0.55,0.72+0.45*s(p),0.30+0.55*c(p)),(sd*(-0.1+0.55*s(2*p+0.6)),0.85,0.55*c(2*p))]
CL=[('flail',16,lambda p:dict(base='run',chest=ax('y',16*s(p))@ax('z',9*c(p))@ax('x',15),head=ax('x',-26+8*s(2*p))@ax('z',13*s(2*p+1)),L=flail(p,1),R=flail(p+pi*0.85,-1))),
('back',16,lambda p:dict(base='run',chest=ax('y',34+6*s(p))@ax('x',17),head=ax('y',62+8*s(p))@ax('x',-12),L=[(0.62,0.02+0.15*s(p),-0.78),(0.30,0.50+0.25*s(2*p),-0.75)],R=[(-0.45,-0.35+0.5*s(p),0.62+0.3*s(p)),(0.15,0.75,0.62)])),
('clutch',16,lambda p:dict(base='run',chest=ax('z',10*s(p))@ax('x',30+4*s(2*p)),head=ax('z',9*s(2*p))@ax('x',12),L=[(0.66,0.42,0.52),(-0.74,0.62,-0.05)],R=[(-0.66,0.42,0.52),(0.74,0.62,-0.05)])),
('reach',16,lambda p:dict(base='run',chest=ax('y',10*s(p))@ax('x',21),head=ax('x',-24)@ax('z',8*s(p)),L=[(0.24,0.22+0.22*s(p),0.95),(0.02,0.42+0.4*s(2*p),0.9)],R=[(-0.24,0.22-0.22*s(p),0.95),(-0.02,0.42+0.4*c(2*p),0.9)])),
('wound',16,lambda p:dict(base='run',chest=ax('z',-15+7*s(p))@ax('y',-12)@ax('x',38+6*s(p)),head=ax('x',-20+6*s(2*p))@ax('z',10),L=[(0.32,-0.80,0.30),(-0.80,-0.08,0.50)],R=[(-0.28,-0.85,0.25+0.30*s(p)),(-0.10,-0.92,0.30+0.35*s(p-0.7))],roll=7*s(p),dip=0.05*max(0,s(p)))),
('crawl',16,lambda p:dict(base='rest',chest=ax('z',12*s(p))@ax('x',-20),head=ax('x',-34)@ax('z',14*s(p)),**{k:[np.array((sd*0.35,0.95,0.10))*(1-a)+np.array((sd*0.75,-0.10,0.35))*a,np.array((0.0,1.0,0.22))*(1-a)+np.array((-sd*0.15,0.80,0.55))*a] for k,sd,a in (('L',1,0.5-0.5*c(p)),('R',-1,0.5+0.5*c(p)))},l=[(0.10,-1,0.02+0.10*s(p)),(0.02,-1,-0.10-0.25*max(0,s(p)))],r=[(-0.10,-1,0.02-0.10*s(p)),(-0.02,-1,-0.10-0.25*max(0,-s(p)))])),
('dangle',16,lambda p:dict(base='rest',chest=ax('z',9*s(p))@ax('x',-16+8*s(2*p)),head=ax('x',-30+8*s(p))@ax('z',15*s(2*p)),L=flail(p+1,1),R=[(-0.62,0.10+0.3*s(2*p),0.65),(0.75,0.62,0.12)],l=[(0.10,-0.85,0.62*s(p)),(0.02,-0.80,-0.55-0.40*s(p+1))],r=[(-0.10,-0.85,-0.62*s(p)),(-0.02,-0.80,-0.55+0.40*s(p+1))])),
('double',12,lambda p:dict(base='rest',ground=1,chest=ax('z',5*s(p))@ax('x',50+5*s(2*p)),head=ax('x',-24+8*s(p))@ax('z',9*c(p)),L=[(0.40,-0.72,0.22),(-0.84,-0.10,0.42)],R=[(-0.40,-0.72,0.22),(0.84,-0.02,0.42)],l=[(0.14,-0.86,0.46),(-0.16+0.05*s(p),-0.90,-0.42)],r=[(-0.14,-0.86,0.46),(0.16+0.05*s(p),-0.90,-0.42)])),
('arch',12,lambda p:dict(base='rest',ground=1,chest=ax('z',5*s(p))@ax('x',-40+4*s(2*p)),head=ax('x',-34+7*s(2*p))@ax('z',10*s(p)),L=[(0.88,0.05+0.12*s(p),-0.42),(0.62,0.62+0.2*s(2*p),0.10)],R=[(-0.88,0.05+0.12*c(p),-0.42),(-0.62,0.62+0.2*c(2*p),0.10)],l=[(0.26,-0.92,0.30),(0.02,-0.95,-0.30)],r=[(-0.26,-0.92,0.30),(-0.02,-0.95,-0.30)]))]
ROWS=sum(q[1] for q in CL)
def act(r):
    nm=r['names']; ix={x:i for i,x in enumerate(nm)}; J=r['J']; rest=r['rest']; N0=r['N'][24]; W=r['W']; outP=[]; outN=[]
    up=[z for z in nm if z not in ('pelvis',) and z[0]!='l']
    for name,F,fn in CL:
        for f in range(F):
            d=fn(2*pi*f/F); 
            if d['base']=='run':
                x=f*24.0/F; i=int(x); e=x-i; j=(i+1)%24; R=np.array([orth((1-e)*r['R'][b][i]+e*r['R'][b][j]) for b in range(len(nm))]); piv={}
                t=np.zeros((len(nm),3))
                for b in range(len(nm)): cen=rest[r['own']==b].mean(0) if (r['own']==b).any() else rest.mean(0); t[b]=(1-e)*(r['R'][b][i]@cen+r['t'][b][i])+e*(r['R'][b][j]@cen+r['t'][b][j])-R[b]@cen
            else: # stand them up straight first: hips level, facing forward
                hip=J['lL0']-J['lR0']; hip[1]=0; fw=np.array([hip[2],0,-hip[0]]); yaw=np.degrees(np.arctan2(-fw[0],-fw[2])) if False else np.degrees(np.arctan2(hip[2],hip[0])); Y=ax('y',yaw); cen=(J['lL0']+J['lR0'])/2; R=np.array([Y.copy() for _ in nm]); t=np.array([np.array([0,cen[1],0])-Y@cen for _ in nm])
            at=lambda b,p: R[ix[b]]@p+t[ix[b]]
            def turn(bs,Q,w):
                for b in bs: i=ix[b]; R[i]=Q@R[i]; t[i]=w+Q@(t[i]-w)
            w=at('pelvis',J['chest']); turn(up,d['chest'],w); turn(['head'],d['chest']@d['head']@d['chest'].T,at('chest',J['head']))
            def limb(a,b,h,root,du,df,Q,hinge):
                u0=J[b]-J[a]; f0=J[h]-J[b]; S=at(root,J[a]); du=Q@nz(du); df=Q@nz(df)
                if hinge is None: n0=np.cross(nz(u0),nz(f0)); n1=np.cross(du,df)
                else: n0=n1=np.array([1.0,0,0]); n0=ax('y',-yaw)@n0
                R[ix[a]]=frame(du,n1)@frame(u0,n0).T; t[ix[a]]=S-R[ix[a]]@J[a]; E=at(a,J[b]); R[ix[b]]=frame(df,n1)@frame(f0,n0).T; t[ix[b]]=E-R[ix[b]]@J[b]; H=at(b,J[h]); R[ix[h]]=R[ix[b]].copy(); t[ix[h]]=H-R[ix[h]]@J[h]
            for sd in 'LR':
                if sd in d: limb('a%s0'%sd,'a%s1'%sd,'a%s2'%sd,'chest',d[sd][0],d[sd][1],d['chest'],None)
            for sd,k in (('L','l'),('R','r')):
                if k in d:
                    limb('l%s0'%sd,'l%s1'%sd,'l%s2'%sd,'pelvis',d[k][0],d[k][1],np.eye(3),1)
                    if d.get('ground'): H=at('l%s1'%sd,J['l%s2'%sd]); R[ix['l%s2'%sd]]=ax('y',yaw); t[ix['l%s2'%sd]]=H-R[ix['l%s2'%sd]]@J['l%s2'%sd]
            V=np.einsum('nb,bac,nc->na',W,R,rest)+W@t; M=np.einsum('nb,bac,nc->na',W,R,N0)
            if 'roll' in d: Q=ax('z',d['roll']); V=V@Q.T; M=M@Q.T
            if 'dip' in d: V[:,1]-=d['dip']*np.clip(V[:,1]/0.9,0,1)
            if d.get('ground'): V[:,1]-=np.percentile(V[:,1],0.4)
            outP.append(V); outN.append(M/np.maximum(np.linalg.norm(M,axis=1,keepdims=True),1e-6))
    return np.array(outP),np.array(outN)
def preview(rs,path):
    from PIL import Image,ImageDraw
    cw,ch=150,190; im=Image.new('RGB',(cw*len(CL)*2,ch*len(rs)*2),(38,38,42)); dr=ImageDraw.Draw(im); L=nz((0.4,0.7,0.6))
    for y,(k,r,P,N) in enumerate(rs):
        o=0
        for x,(nm,F,_) in enumerate(CL):
            for z in range(4):
                f=o+[0,F//4,F//2,3*F//4][z]; V=P[f].copy()
                if nm=='crawl': V=V@ax('x',81).T
                el=np.radians(35); yw=ax('y',25); V=V@yw.T; sx=V[:,0]*78; sy=-(V[:,1]*c(el)-V[:,2]*s(el))*78; dep=V[:,1]*s(el)+V[:,2]*c(el); X=(x*2+z%2)*cw+cw/2; Yy=(y*2+z//2)*ch+ch*0.80-(40 if nm=='crawl' else 0); T=r['ix']; q=np.argsort(dep[T].mean(1)); n=np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]]); n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9); sh=np.abs(n@L)
                for i in q: a=T[i]; g=int(60+170*sh[i]); pa=r['part'][a[0]]; dr.polygon([(X+sx[v],Yy+sy[v]) for v in a],fill=[(g,g,g),(g,g*3//4,g*2//3),(g,g//2,g//2),(g//2,g//2,g),(g*2//3,g*2//3,g//2),(g//2,g*2//3,g//2)][pa])
                if z==0: dr.text(((x*2)*cw+4,y*2*ch+3),k+' '+nm,fill=(255,255,0))
            o+=F
    im.save(path)
if __name__=='__main__':
    raw,out=sys.argv[1:3]; I=json.load(open(raw+'info.json')); pv=sys.argv[3] if len(sys.argv)>3 else ''; ks=sys.argv[4:] or sorted(I); rs=[]
    for k in ks:
        r=rig(raw,k,I); P,N=act(r); P.astype(np.float32).tofile(out+k+'.ap'); N.astype(np.float32).tofile(out+k+'.an'); rs.append((k,r,P,N)); print(k,'err %.1f mm'%(r['err'].mean()*1000),P.shape,'range',P.min((0,1)).round(2),P.max((0,1)).round(2))
    if pv: preview(rs,pv)
