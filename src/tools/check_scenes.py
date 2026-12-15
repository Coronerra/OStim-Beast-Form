"""Check OStim scenes under the given mod folders: every navigation target exists and every animation event is registered."""
import json,glob,re,sys,os,collections
roots=sys.argv[1:]
ev=set(); scenes={}
for r in roots:
    for f in glob.glob(r+'/**/FNIS_*_List.txt',recursive=True):
        for line in open(f,encoding='utf-8',errors='replace'):
            m=re.match(r'\s*\w+\s+(?:-\S+\s+)?(\S+)\s+\S+\.hkx',line,re.I)
            if m: ev.add(m.group(1).lower())
    for f in glob.glob(r+'/**/SKSE/Plugins/OStim/scenes/**/*.json',recursive=True):
        scenes[os.path.splitext(os.path.basename(f))[0].lower()]=f
bad=collections.Counter(); ex=collections.defaultdict(set)
for sid,f in scenes.items():
    d=json.load(open(f,encoding='utf-8-sig'))
    for nv in d.get('navigations',[]):
        for k in ('origin','destination'):
            if k in nv and nv[k].lower() not in scenes: bad['missing '+k]+=1; ex['missing '+k].add(nv[k])
    if 'destination' in d and d['destination'].lower() not in scenes: bad['missing transition dest']+=1; ex['missing transition dest'].add(d['destination'])
    for s in d.get('speeds',[]):
        for i in range(len(d['actors'])):
            if (s['animation']+'_'+str(i)).lower() not in ev: bad['unregistered event']+=1; ex['unregistered event'].add(s['animation']+'_'+str(i))
print(len(scenes),'scenes,',len(ev),'events'); 
for k,v in bad.items(): print(k,v,sorted(ex[k])[:12])
if not bad: print('all links and events resolve')
