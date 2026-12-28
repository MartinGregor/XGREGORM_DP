import re,glob,json,sys,time,urllib.request,urllib.parse,difflib
def parse(f):
    t=open(f,encoding='utf8').read()
    out=[]
    for m in re.finditer(r'@(\w+)\s*\{\s*([^,\s]+)\s*,',t):
        typ,key=m.groups(); i=m.end(); d=1
        while d and i<len(t):
            d+= {'{':1,'}':-1}.get(t[i],0); i+=1
        body=t[m.end():i-1]
        fields={}
        for fm in re.finditer(r'(\w+)\s*=\s*(\{(?:[^{}]|\{[^{}]*\})*\}|"[^"]*"|\d+)',body):
            fields[fm.group(1).lower()]=re.sub(r'[{}"]','',fm.group(2)).strip()
        out.append((typ.lower(),key,fields,f))
    return out
def norm(s): return re.sub(r'[^a-z0-9]','',s.lower())
def cr(url):
    for k in range(6):
        try:
            req=urllib.request.Request(url,headers={'User-Agent':'thesis-bib-check/1.0'})
            return json.load(urllib.request.urlopen(req,timeout=30))
        except urllib.error.HTTPError as e:
            if e.code==429: time.sleep(5*(k+1)); continue
            raise
entries=[]
for f in sorted(glob.glob('appendices/*.bib'))+['bib/prakticka.bib']: entries+=parse(f)
cited=set()
for f in glob.glob('content/**/*.tex',recursive=True)+glob.glob('appendices/*.tex'):
    for m in re.finditer(r'\\cite\{([^}]+)\}',open(f,encoding='utf8').read()):
        cited.update(k.strip() for k in m.group(1).split(','))
keys={e[1] for e in entries}
print('CITOVANE BEZ ZAZNAMU:',sorted(cited-keys))
print('ZAZNAMY NECITOVANE:',len(keys-cited))
res=[]
for typ,key,fl,f in entries:
    if key not in cited: continue
    title=fl.get('title',''); year=fl.get('year',''); doi=fl.get('doi','')
    st=''; info=''
    try:
        if typ in ('techreport','standard','misc') and not doi:
            st='NORMA/WEB'; info=fl.get('institution',fl.get('organization',fl.get('publisher',fl.get('howpublished',''))))[:40]
        else:
            if doi:
                w=cr('https://api.crossref.org/works/'+urllib.parse.quote(doi))['message']
            else:
                q=urllib.parse.urlencode({'query.bibliographic':title+' '+fl.get('author','').split(' and ')[0],'rows':1})
                w=cr('https://api.crossref.org/works?'+q)['message']['items'][0]
            ct=(w.get('title') or [''])[0]; cy=str((w.get('issued',{}).get('date-parts') or [[None]])[0][0])
            r=difflib.SequenceMatcher(None,norm(title),norm(ct)).ratio()
            st='OK' if r>0.85 else ('PODOBNE' if r>0.6 else 'NENAJDENE?')
            if cy and year and cy!=year and st=='OK': st='ROK? '+cy
            info=f'{r:.2f} | {ct[:70]} | {cy} | doi={w.get("DOI","")}'
    except Exception as ex:
        st='CHYBA'; info=str(ex)[:60]
    res.append((st,key,f.split('/')[-1],title[:70],year,info))
    time.sleep(1.2)
for r in sorted(res): print(' | '.join(r))
