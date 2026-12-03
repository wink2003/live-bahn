import json,time,threading,urllib.request,datetime,os
from zoneinfo import ZoneInfo
from http.server import ThreadingHTTPServer,BaseHTTPRequestHandler
from google.transit import gtfs_realtime_pb2 as g
D=json.load(open('data/koeln.json'))
TZ=ZoneInfo('Europe/Berlin')
state={'vehicles':[],'timestamp':0,'error':'initializing'}
def sec(s):
 h,m,v=map(int,s.split(':'));return h*3600+m*60+v
def refresh():
 global state
 while True:
  try:
   with urllib.request.urlopen('https://realtime.gtfs.de/realtime-free.pb',timeout=25) as r: raw=r.read(30000000)
   f=g.FeedMessage();f.ParseFromString(raw)
   out=[]; now=time.time()
   for e in f.entity:
    if not e.HasField('trip_update'):continue
    u=e.trip_update;t=D['trips'].get(u.trip.trip_id)
    if not t or not u.trip.start_date or u.trip.schedule_relationship==3:continue
    base=datetime.datetime.strptime(u.trip.start_date,'%Y%m%d').replace(tzinfo=TZ).timestamp()
    updates={s.stop_sequence:s for s in u.stop_time_update}
    pts=[];delay=u.delay if u.HasField('delay') else 0
    for seq,sid,a,b in t['stops']:
     if not a or not b:continue
     s=updates.get(seq)
     if s and s.schedule_relationship==1:continue
     arr=base+sec(a)+delay;dep=base+sec(b)+delay
     if s:
      for field,scheduled in [('arrival',a),('departure',b)]:
       if s.HasField(field):
        x=getattr(s,field)
        if x.HasField('time'):v=x.time;delay=v-base-sec(scheduled)
        elif x.HasField('delay'):delay=x.delay;v=base+sec(scheduled)+delay
        else:continue
        if field=='arrival':arr=v
        else:dep=v
     pts.append((sid,arr,max(arr,dep),delay))
    if len(pts)<2 or now<pts[0][1] or now>pts[-1][2]:continue
    for i,p in enumerate(pts[:-1]):
     q=pts[i+1]
     if p[1]<=now<=q[1]:
      frac=max(0,min(1,(now-p[2])/max(1,q[1]-p[2])))
      a,b=D['stops'][p[0]],D['stops'][q[0]]
      out.append({'id':u.trip.trip_id,'line':t['line'],'headsign':t['headsign'],'lat':a[1]+(b[1]-a[1])*frac,'lon':a[2]+(b[2]-a[2])*frac,'next':b[0],'delay':p[3]});break
   state={'vehicles':out,'timestamp':f.header.timestamp,'error':None}
  except Exception as e:state={**state,'error':str(e)}
  time.sleep(20)
class H(BaseHTTPRequestHandler):
 def do_GET(self):
  if self.path=='/':
   b=open('index.html','rb').read();self.send_response(200);self.send_header('Content-Type','text/html; charset=utf-8');self.end_headers();self.wfile.write(b);return
  if self.path=='/api/live': obj=state
  elif self.path=='/api/network':obj={'stops':D['stops'],'patterns':D['patterns']}
  else:self.send_error(404);return
  b=json.dumps(obj,ensure_ascii=False).encode();self.send_response(200);self.send_header('Content-Type','application/json; charset=utf-8');self.send_header('Cache-Control','no-store');self.end_headers();self.wfile.write(b)
if __name__=='__main__':
 threading.Thread(target=refresh,daemon=True).start()
 port=int(os.environ.get('LIVE_BAHN_PORT','18766'))
 ThreadingHTTPServer(('127.0.0.1',port),H).serve_forever()
