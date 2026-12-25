# dev tool: finds the skeleton hidden in a baked body, from nothing but how its skin moves
import numpy as np, json, sys
PARTS=6
def load(R,k,I):
    n,h=int(I[k][0]),int(I[k][1]); P=np.fromfile(R+k+'.p',np.float32).reshape(h,n,4)[:104,:,:3].astype(float); N=np.fromfile(R+k+'.n',np.float32).reshape(h,n,4)[:104,:,:3].astype(float)
    U=np.fromfile(R+k+'.u',np.float32).reshape(-1,2); part=np.zeros(n,int); part[(U[:,1]+.5).astype(int)]=(U[:,0]+.5).astype(int); ix=np.fromfile(R+k+'.i',np.int32).reshape(-1,3); vid=(U[:,1]+.5).astype(int); return P,N,part,vid[ix]
def rigid(A,B,w=None): # A: n,3 rest; B: F,n,3 -> R (F,3,3), t (F,3)
    w=np.ones(len(A)) if w is None else w; w=w/w.sum(); ca=w@A; cb=np.einsum('n,fnc->fc',w,B); H=np.einsum('n,na,fnb->fab',w,A-ca,B-cb[:,None]); U,_,Vt=np.linalg.svd(H); d=np.sign(np.linalg.det(np.einsum('fab,fbc->fac',U,Vt))); D=np.tile(np.eye(3),(len(B),1,1)); D[:,2,2]=d
    R=np.einsum('fba,fbc,fdc->fad',Vt,D,U); return R,cb-np.einsum('fab,b->fa',R,ca)
def app(R,t,A): return np.einsum('fab,nb->fna',R,A)+t[:,None]
def geo(P,part,ix,q,seed): # distance along the skin from where the limb joins on
    n=P.shape[1]; key=np.round(P[[0,24,40,60,90]].transpose(1,0,2).reshape(n,-1),4); _,wid=np.unique(key,axis=0,return_inverse=True); wid=wid.ravel(); m=wid.max()+1; D=np.full(m,9.0)
    e=np.concatenate([ix[:,[0,1]],ix[:,[1,2]],ix[:,[2,0]]]); L=np.linalg.norm(P[::13][:,e[:,0]]-P[::13][:,e[:,1]],axis=2).mean(0); a=wid[e[:,0]]; b=wid[e[:,1]]; D[wid[seed]]=0
    for _ in range(140):
        D2=D.copy(); np.minimum.at(D2,a,D[b]+L); np.minimum.at(D2,b,D[a]+L)
        if np.allclose(D2,D): break
        D=D2
    return D[wid]
def chain(P,rest,idx,g,cuts,it=25):
    gg=g[idx]; gm=np.where(gg<8,gg,gg[gg<8].max()); gm=gm-min(0.0,gm.min()); lab=np.digitize(gm/gm.max(),cuts); K=len(cuts)+1
    for z in range(it):
        E=[]
        for b in range(K):
            s=idx[lab==b]
            if len(s)<6: E.append(np.full(len(idx),9.0)); continue
            R,t=rigid(rest[s],P[:,s]); E.append(((app(R,t,rest[idx])-P[:,idx])**2).sum(2).mean(0))
        E=np.array(E)+np.array([[0.00002*abs(b-c) for c in lab] for b in range(K)]); new=E.argmin(0)
        if (new==lab).all(): break
        lab=new
    return lab
def rig(R,k,I):
    P,N,part,ix=load(R,k,I); rest=P[24]; n=len(rest); T=np.where(part==0)[0]; B=[]; own=np.zeros(n,int)
    # torso: pelvis low, chest high
    y=rest[T,1]; s=(y-y.min())/(y.max()-y.min()); lab=chain(P,rest,T,np.where(part==0,rest[:,1]-y.min(),0),[0.45]); own[T]=lab
    names=['pelvis','chest','head']; own[part==1]=2
    for q,nm in ((2,'aL'),(3,'aR'),(4,'lL'),(5,'lR')):
        idx=np.where(part==q)[0]; d=np.full(n,9.0); tr=T
        dd=np.sqrt(((rest[idx][:,None]-rest[tr][None])**2).sum(2)).min(1); g=geo(P,part,ix,q,idx[np.argsort(dd)[:14]]); lab=chain(P,rest,idx,g if q<4 else 1.0-rest[:,1],[0.45,0.80] if q<4 else [0.55,0.90]); own[idx]=len(names)+lab; names+=[nm+'0',nm+'1',nm+'2']
    par={'chest':'pelvis','head':'chest'}
    for s_ in 'LR': par['a%s0'%s_]='chest'; par['a%s1'%s_]='a%s0'%s_; par['a%s2'%s_]='a%s1'%s_; par['l%s0'%s_]='pelvis'; par['l%s1'%s_]='l%s0'%s_; par['l%s2'%s_]='l%s1'%s_
    Rm=[];tm=[]
    for b in range(len(names)):
        s=np.where(own==b)[0]
        if len(s)<4: s=np.where(own==names.index(par[names[b]]))[0]
        a,t=rigid(rest[s],P[:,s]); Rm.append(a); tm.append(t)
    Rm=np.array(Rm); tm=np.array(tm); W=np.zeros((n,len(names)))
    adj={b:{b} for b in range(len(names))}
    for c,p in par.items(): i,j=names.index(c),names.index(p); adj[i].add(j); adj[j].add(i)
    pred=np.array([app(Rm[b],tm[b],rest) for b in range(len(names))]) # b,F,n,3
    for v in range(n):
        o=own[v]; best=(((pred[o,:,v]-P[:,v])**2).sum(),o,o,1.0)
        for j in adj[o]-{o}:
            a=pred[o,:,v]-pred[j,:,v]; w=float(np.clip(((P[:,v]-pred[j,:,v])*a).sum()/max((a*a).sum(),1e-9),0,1)); e=((w*pred[o,:,v]+(1-w)*pred[j,:,v]-P[:,v])**2).sum()
            if e<best[0]*0.97: best=(e,o,j,w)
        W[v,best[1]]+=best[3]; W[v,best[2]]+=1-best[3] if best[2]!=best[1] else 0
    J={}
    for c,p in par.items(): # the point both bones agree on in every pose
        i,j=names.index(c),names.index(p); A=(Rm[i]-Rm[j]).reshape(-1,3); y=(tm[j]-tm[i]).reshape(-1); near=(W[:,i]>0.05)&(W[:,j]>0.05); c0=rest[near].mean(0) if near.sum()>3 else (rest[own==i].mean(0)+rest[own==j].mean(0))/2; lam=0.35; J[c]=np.linalg.solve(A.T@A+lam*np.eye(3),A.T@y+lam*c0)
    fit=np.einsum('nb,bfnc->fnc',W,pred); err=np.sqrt(((fit-P)**2).sum(2)); return dict(P=P,N=N,part=part,ix=ix,rest=rest,names=names,par=par,own=own,W=W,R=Rm,t=tm,J=J,err=err)
if __name__=='__main__':
    R=sys.argv[1]; I=json.load(open(R+'info.json'))
    for k in sys.argv[2:]:
        r=rig(R,k,I); print(k,'err mm mean %.1f p95 %.1f max %.0f'%(r['err'].mean()*1000,np.percentile(r['err'],95)*1000,r['err'].max()*1000)); print('  ',{x:list(r['J'][x].round(2)) for x in ('chest','head','aL0','aL1','aL2','aR0','aR1','lL0','lL1','lR1')}); print('  counts',np.bincount(r['own'],minlength=15))
