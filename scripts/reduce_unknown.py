import json
from collections import Counter

with open('data/pipeline/unit_pipeline_lookup.json','r',encoding='utf-8') as f:
    p = json.load(f)

EXTRA = {
  # Animais
  'cattle':'Egyptian','cow':'Egyptian','chicken':'Greek','gazelle':'Egyptian',
  'elk':'Norse','goat':'Norse','sheep':'Greek','lion':'Egyptian','tiger':'Egyptian',
  'hyena':'Egyptian','monkey':'Egyptian','hippo':'Egyptian','crocodile':'Egyptian',
  'elephant':'Egyptian','camel':'Egyptian','bear':'Norse','wolf':'Norse','boar':'Norse',
  'deer':'Norse','griffon':'Greek','flying_purple_hippo':'Egyptian',
  # Edifícios
  'fortress':'Greek','academy':'Greek','lumber_camp':'Greek','mining_camp':'Greek',
  'farm':'Greek','market_stall':'Greek','hill_fort':'Norse','lighthouse':'Greek',
}
KEY = {
  'nordic':'Norse','viking':'Norse','rune':'Norse','frost':'Norse','ice':'Norse',
  'snow':'Norse','hellen':'Greek','olympus':'Greek','acropolis':'Greek',
  'pyramid':'Egyptian','sphinx':'Egyptian','obelisk':'Egyptian',
  'orichalcum':'Atlantean','crystal':'Atlantean',
}
SUF = {'_norse':'Norse','_greek':'Greek','_egyptian':'Egyptian','_atlantean':'Atlantean',
       '_nordic':'Norse','_hellen':'Greek','_egypt':'Egyptian','_atlant':'Atlantean'}

fixed=0
for uid,d in p.items():
    if d['culture']!='Unknown': continue
    nl=uid.lower(); m=False
    if nl in EXTRA: d['culture']=EXTRA[nl]; d['pantheon']=EXTRA[nl].lower(); fixed+=1; m=True
    if m: continue
    for suf,c in SUF.items():
        if nl.endswith(suf): d['culture']=c; d['pantheon']=c.lower(); fixed+=1; m=True; break
    if m: continue
    for k,c in KEY.items():
        if k in nl: d['culture']=c; d['pantheon']=c.lower(); fixed+=1; m=True; break

with open('data/pipeline/unit_pipeline_lookup.json','w',encoding='utf-8') as f:
    json.dump(p,f,indent=2,ensure_ascii=False)

print(f'Fixed: {fixed}')
print(Counter(v['culture'] for v in p.values()))