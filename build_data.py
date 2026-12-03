import csv,io,zipfile,json,collections,os
z=zipfile.ZipFile('data/static.zip')
def rows(n): return csv.DictReader(io.TextIOWrapper(z.open(n+'.txt'),encoding='utf-8-sig'))
routes={r['route_id']:r['route_short_name'] for r in rows('routes') if r['agency_id']=='50' and r['route_type']=='0' and r['route_short_name'] in '1 3 4 5 7 9 12 13 15 16 17 18'.split()}
trips={r['trip_id']:{'line':routes[r['route_id']],'headsign':r.get('trip_headsign',''),'service':r['service_id'],'stops':[]} for r in rows('trips') if r['route_id'] in routes}
used=set()
for r in rows('stop_times'):
 t=trips.get(r['trip_id'])
 if t is not None:
  t['stops'].append([int(r['stop_sequence']),r['stop_id'],r['arrival_time'],r['departure_time']]); used.add(r['stop_id'])
for t in trips.values(): t['stops'].sort()
stops={r['stop_id']:[r['stop_name'],float(r['stop_lat']),float(r['stop_lon'])] for r in rows('stops') if r['stop_id'] in used}
patterns=collections.Counter((t['line'],tuple(s[1] for s in t['stops'])) for t in trips.values())
services={t['service'] for t in trips.values()}
obj={'trips':trips,'stops':stops,'patterns':[[l,list(p),n] for (l,p),n in patterns.items()],'calendar':[r for r in rows('calendar') if r['service_id'] in services],'exceptions':[r for r in rows('calendar_dates') if r['service_id'] in services]}
with open('data/koeln.json.part','w') as f: json.dump(obj,f,ensure_ascii=False,separators=(',',':'))
os.replace('data/koeln.json.part','data/koeln.json'); print('trips',len(trips),'stops',len(stops),'patterns',len(patterns),'missing stops',len(used-set(stops)))
