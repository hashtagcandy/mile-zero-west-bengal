import csv,glob,json,re,math,collections
from pathlib import Path
zones={'3e4c':'Kolkata & southern delta','e233':'Hooghly, Nadia & northern suburbs','d2eb':'Western uplands & Bardhaman','d99b':'Medinipur & coast','5857':'Eastern border & Bangladesh north','f2aa':'Eastern delta & Bangladesh south'}
anchors="""Kolkata 22.56 88.35
Howrah 22.59 88.31
Salt-Lake 22.59 88.42
New-Town 22.58 88.47
Jadavpur 22.50 88.37
Dum-Dum 22.65 88.42
Barasat 22.72 88.48
Barrackpore 22.76 88.37
Serampore 22.75 88.34
Chandannagar 22.86 88.37
Bandel 22.93 88.38
Kalyani 22.98 88.43
Nabadwip 23.41 88.37
Krishnanagar 23.40 88.50
Ranaghat 23.18 88.57
Bongaon 23.04 88.83
Basirhat 22.66 88.86
Kakdwip 21.88 88.19
Canning 22.31 88.66
Baruipur 22.36 88.43
Diamond-Harbour 22.19 88.19
Sagar 21.68 88.07
Gosaba 22.16 88.81
Digha 21.63 87.51
Contai 21.78 87.75
Haldia 22.06 88.07
Tamluk 22.30 87.92
Kolaghat 22.43 87.87
Kharagpur 22.34 87.32
Medinipur 22.42 87.32
Ghatal 22.66 87.73
Arambagh 22.88 87.78
Bardhaman 23.24 87.86
Bishnupur 23.07 87.32
Bankura 23.23 87.07
Durgapur 23.54 87.30
Bolpur 23.67 87.69
Satkhira 22.72 89.07
Mujibnagar 23.65 88.60
Jashore 23.16 89.21
Shyamnagar-BD 22.33 89.10"""
towns=[(n.replace('-',' '),float(a),float(b)) for n,a,b in (s.split() for s in anchors.splitlines())]
cats={
'Shopping':'mall department_store shopping_centre',
'Heritage':'museum historic monument memorial archaeological_site palace castle fort ruins heritage artwork gallery',
'Faith':'temple mosque church cathedral monastery shrine place_of_worship',
'Visitor':'attraction viewpoint zoo aquarium theme_park planetarium theatre cinema arts_centre exhibition_centre',
'Green & sport':'park stadium nature_reserve garden sports_centre golf_course beach pitch',
'Transport':'station terminal bus_station ferry_terminal aerodrome airport harbour',
'Civic & campus':'university college hospital townhall courthouse public government library',
'Industry':'power_plant factory industrial works',
'Water':'lake reservoir river water wetland'}
def classify(n,k,typ):
 if re.search('bridge|setu|সেতু',n) and typ!='stop':return 'Bridges'
 if re.search(r'\bmall\b|shopping (complex|centre)|acropolis$|avani riverside',n):return 'Shopping'
 if re.search(r'\btower[s]?\b|^the 42$|^urbana',n):return 'Skyline'
 for cat,terms in cats.items():
  if typ in terms.split():return cat
 if re.search('temple|mandir|masjid|church|মন্দির|মসজিদ',n):return 'Faith'
 if re.search('museum|rajbari|rajbati|palace|memorial',n):return 'Heritage'
 if re.search('stadium|beach|maidan|eco park',n):return 'Green & sport'
 if re.search('university|high court|secretariat',n):return 'Civic & campus'
 if re.search('airport|railway station|junction|bus stand|ferry ghat|jetty',n):return 'Transport'
 if re.search('refinery|steel plant|power station|dockyard',n):return 'Industry'
 return 'Other'
brief={'Shopping':'Model entrance canopy, glazing and parapet','Heritage':'Match roof profile, arches and primary material','Faith':'Trace shrine roof, spires and gate','Visitor':'Recreate signature silhouette and public entrance','Green & sport':'Keep open ground, trace perimeter and entrances','Transport':'Map platforms, approach and arrival canopy','Industry':'Match chimneys, tanks and gantries','Civic & campus':'Model street frontage, gates and main block','Water':'Trace shoreline and identify visible ghats','Bridges':'Survey deck alignment, piers and clearance','Skyline':'Match height, tower spacing and crown','Other':'Check significance and location'}
heroes='''Victoria Memorial|The 42|Science City|Birla Planetarium|South City Mall|Quest Mall|Urbana Tower|Howrah Bridge|Rabindra Setu|^Maidan$|Vidyasagar Setu|Eden Gardens|Salt Lake Stadium|Yuba Bharati|Indian Museum|Marble Palace|Writers.? Building|St.? Paul.s Cathedral|Shaheed Minar|Prinsep Ghat|Kalighat Temple|Dakshineswar|Belur Math|Howrah Junction|Sealdah$|Biswa Bangla Gate|Eco Park|Mother.s Wax|Nicco Park|Acropolis$|Mani Square|Avani Riverside|City Centre [12]|Axis Mall|Lake Mall|Diamond Plaza|Forum Mall|Junction Mall|Metropolis Mall|New Market$|Victoria Memorial Hall|Fort William|Alipore Zoo|Nabanna$|Metropolitan Building|Netaji Subhas Chandra Bose International Airport|Bandel Church|Imambara|Chandannagar Museum|Denmark Tavern|108 Shiva Temple|Bardhaman Rajbati|Curzon Gate|Rasmancha|Jor-Bangla|Jor Mandir|Bankura District Museum|Durgapur Barrage|Gitanjali Rail Museum|Gangani Tourist|Mahishadal Rajbari|Digha Science|IIT Kharagpur|Moghalmari|Phulbag Palace|Mandarmani Beach|Digha Beach|Haldia Refinery|City Center Mall Haldia|Mujibnagar Monument|Jahajghata Naval Fort|Satkhira Kendrio|Atkabar Sriti|Furfura Sharif|Krishnanagar Raj|Mayapur|Bakkhali Beach|Kapil Muni|Sajnekhali|Henry.s Island|Hazarduari|Bishnupur Museum|Digha Jagannath|Nakhoda Mosque|Tajpur Beach|Raj Bhavan|Calcutta High Court|Vivekananda Setu|Nivedita Setu'''
priority=re.compile(heroes,re.I)
models={'72330588','1700476602','1061077708','224050200','240360112','1274170648','851976558','851976562','851976566','851976568','851976572','851976574'}
cov={p:json.load(open(p+'12.json'))['coverage'] for p in zones}
features={}
for p in zones:
 for line in open(p+'12.txt',encoding='utf8'):
  if not line.strip():continue
  k,i,n,typ,a,b,w,h=line.strip().split('|')
  a,b,w,h=map(float,(a,b,w,h))
  if not any(x<=b<=u and y<=a<=v for x,y,u,v in cov[p]):continue
  key=(k,i.split(':')[0],n)
  if key in features and features[key][0]>=w+h:continue
  features[key]=(w+h,p,a,b,typ)
rows=[];used=collections.defaultdict(list)
for (k,i,n),(_,p,a,b,t) in sorted(features.items(),key=lambda x:(x[0][1] not in models,x[0][0]!='buildings',-x[1][0])):
 name=n.casefold().strip()
 cat=classify(name,k,t)
 model=i in models and k=='buildings'
 hero=priority.search(n) and t not in ('stop','tram_stop','subway_entrance','bus_stop','atm','bank','ticket') and len(n)<70
 if cat=='Other' and (hero or n in ('Burirdabri','Taki Government High School')):cat='Visitor'
 if cat=='Other' and not model:continue
 if t in ('stop','tram_stop','subway_entrance','bus_stop') and cat!='Transport':continue
 if any((a-y)**2+((b-x)*.92)**2<.0013**2 for y,x in used[name]):continue
 used[name].append((a,b))
 town=min(towns,key=lambda v:(a-v[1])**2+((b-v[2])*.92)**2)[0]
 rank='01' if model or hero else '02' if cat in ('Shopping','Visitor','Heritage','Bridges','Skyline') or t in ('stadium','university','airport') else '03'
 job=brief[cat]
 if name=='maidan':job='Preserve grassland and sight lines. Add paths, railings and field edges'
 if name in ('rabindra setu','howrah bridge'):job='Survey a single crossing. Tapered cantilever trusses and overhead bracing'
 if model:job='Check appearance from road and at tile transitions'
 rows.append([rank,n,cat,town,zones[p],round(a,6),round(b,6),'Prototype' if model else 'Review',job,k,i,t,p])
exec(Path('priority12.py').read_text(encoding='utf8'))
rows.sort(key=lambda r:(r[0],r[4],r[3],r[1]))
fields=['Priority','Place','Group','Nearest reference town','Map sector','Latitude','Longitude','Stage','Next work','Source layer','EarthNG ID','Tag','Pack']
def save(file,records):
 with open(file,'w',encoding='utf-8-sig',newline='') as f:
  w=csv.writer(f);w.writerow(records[0])
  for row in records[1:]:w.writerow(["'"+v if isinstance(v,str) and v.startswith(('=','+','@','-')) else v for v in row])
save('Landmarks12.csv',[fields]+rows)
save('FirstPass12.csv',[fields]+[r for r in rows if r[0]=='01'])
save('NamedFeatures12.csv',[['Layer','ID','Name','Pack','Lat','Lon','Tag']]+[[k,i,n,p,a,b,t] for (k,i,n),(_,p,a,b,t) in features.items()])
print(len(features),len(rows),collections.Counter(r[0] for r in rows),collections.Counter(r[12] for r in rows),sum(r[7]=='Prototype' for r in rows))
print([r[1] for r in rows if r[0]=='01' and r[12]!='3e4c'][:50])
if Path('atlas12.template').exists():
 Path('Landmarks12.html').write_text(Path('atlas12.template').read_text(encoding='utf8').replace('/*DATA*/',json.dumps([rows,cov,zones]).replace('<','\\u003c')),encoding='utf8')

