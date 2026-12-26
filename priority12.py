targets="""Howrah Bridge|Maidan|Eden Gardens|Indian Museum|Marble Palace|Writers' Building|Saint Paul's Anglican Cathedral|Prinsep Ghat|Dakshineswar Kali Hindu Temple|Howrah Junction Railway Station|Sealdah|Biswa Bangla Gate|Eco Park|Mother's Wax Museum|Nicco Park|Acropolis|Mani Square Mall|Avani Riverside|City Centre 1, Salt Lake|City Centre 2|Axis Mall|Lake Mall|Diamond Plaza|Forum Mall|Junction Mall|Hiland Park Metropolis Mall|Kolkata New market|Alipore Zoo|Chandannagar Museum|Denmark Tavern and Hotel|108 Shiva Temple|Bardhaman Rajbati|Curzon Gate|Rasmancha|Jor-Bangla Temple|Jor Mandir Temples|Bankura District Museum|Gangani Tourist Spot|Mahishadal Rajbari|Digha Science Centre|IIT Kharagpur - Main Building|Moghalmari Archaeological Museum|Phulbag Palace Museum|City Center Mall Haldia|Mujibnagar Monument|Satkhira Kendrio Sahid Minar|Atkabar Sriti Complex|Furfura Sharif|Krishnanagar Rajbari|Mayapur Full Dome Theatre|Sajnekhali Museum|Nakhoda Mosque|Calcutta High Court|Vivekananda Setu|Vivekananda Yuba Bharati Krirangan|Burirdabri|Taki Government High School|Bandel Basilica|Nehru Museum of Science & Technology|Gitanjali Rail Museum|Durgapur Steel Plant|Birla Industrial & Technological Museum|Calcutta Town Hall|Carey Museum|Kalachand Temple|Gumgar|Gariahat Mall|Camac Square|RDB Boulevard|Simpark Mall|Suhatta Shoping Mall|O-Zone Mall|Sundarban Shopping Center|Terminus Mall|Uttarapan Shopping Complex|Suncity Mall|Vardan|Gitanjali Rail Museum|Sajnekhali|Mayapur Gosala|Dakshineswar Skywalk|Jor-Bangla Temple|Ferry to Dakshineswar|Belur Math"""
chosen=set()
for r in sorted(rows,key=lambda r:(r[11] in ('station','water','train_station','pin','platform'),r[9]!='buildings')):
 n=r[1]
 if r[7]=='Prototype':continue
 if r[0]=='01':r[0]='02'
 if n not in targets.split('|') or n in chosen:continue
 if n=='Maidan' and r[11]!='park' or n=='Eco Park' and r[11]!='park' or n=='Sealdah' and r[11]!='train_station':continue
 if n=='Belur Math':
  if r[11]!='ferry_terminal':continue
  r[8]='Ferry marker only. Survey the temple campus separately'
 if n=='Howrah Bridge':r[2]='Bridges'
 if n=='Maidan':r[2]='Green & sport'
 if n=='Vivekananda Yuba Bharati Krirangan':r[2]='Green & sport';r[8]='Salt Lake Stadium. Oval seating bowl, lighting masts and rim'
 if n=='Burirdabri':r[8]='Survey forest landing and watchtower before modelling'
 r[0]='01';chosen.add(n)
