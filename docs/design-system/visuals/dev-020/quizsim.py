import itertools, random, collections, json
Q=[[["pilot","vanguard"],["scout","engineer"],["medic","envoy"],["envoy","scout"]],
[["vanguard","medic"],["envoy","pilot"],["scout","envoy"],["engineer","medic"]],
[["scout","pilot"],["medic","scout"],["engineer","vanguard"],["envoy","medic"]],
[["pilot","scout"],["engineer","pilot"],["medic","envoy"],["vanguard","engineer"]],
[["envoy","scout"],["engineer","scout"],["medic","pilot"],["envoy","vanguard"]]]
JOBS=["pilot","scout","vanguard","engineer","medic","envoy"]
def run(ans,mode,rng):
    t=collections.Counter()
    for q,a in enumerate(ans):
        m,s=Q[q][a]
        if mode=='R0': t[m]+=2; t[s]+=1
        elif mode=='R1': t[m]+=rng.choice([2,3]); t[s]+=rng.choice([0,1,2])
        elif mode=='R2':
            t[m]+=rng.choice([1,2,3]); t[s]+=rng.choice([0,1,2]); t[rng.choice(JOBS)]+=rng.choice([0,1])
    if mode=='R0':
        p2=collections.Counter(); l2={j:-1 for j in JOBS}
        for q,a in enumerate(ans): p2[Q[q][a][0]]+=1; l2[Q[q][a][0]]=q
        return sorted(JOBS,key=lambda j:(-t[j],-p2[j],-l2[j],JOBS.index(j)))[0]
    best=max(t.values()); top=[j for j in JOBS if t[j]==best]
    return rng.choice(top)
rng=random.Random(1)
allans=list(itertools.product(range(4),repeat=5))
res={}
for mode in ['R0','R1','R2']:
    same=0; dist=collections.Counter(); n=0
    for ans in allans:
        base=run(ans,'R0',rng)
        for _ in range(20):
            j=run(ans,mode,rng); dist[j]+=1; n+=1; same+= (j==base)
    res[mode]={'same_as_R0':round(same/n*100,1),'dist':{j:round(dist[j]/n*100,1) for j in JOBS}}
sample=(3,1,0,2,0) # answers 4,2,1,3,1 (1-based)
for mode in ['R0','R1','R2']:
    c=collections.Counter(run(sample,mode,rng) for _ in range(1000))
    res[mode]['sample']={j:round(c[j]/10,1) for j in JOBS}
# R0 tie share
ties=0
for ans in allans:
    t=collections.Counter()
    for q,a in enumerate(ans): m,s=Q[q][a]; t[m]+=2; t[s]+=1
    b=max(t.values()); ties+= sum(1 for v in t.values() if v==b)>1
res['R0_tie_pct']=round(ties/len(allans)*100,1)
print(json.dumps(res,ensure_ascii=False,indent=1))
