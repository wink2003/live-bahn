"""Tiny synthetic GTFS static feed used by the tests (no network, no real data)."""
import zipfile


def make_gtfs_zip(path, end_date="20991231", n_trips=2):
    stop_times = "".join(
        f"T{i},08:0{i}:00,08:0{i}:30,A,1\nT{i},08:1{i}:00,08:1{i}:30,B,2\n" for i in range(n_trips)
    )
    trips = "".join(f"R1,T{i},S1,Head{i}\n" for i in range(n_trips))
    files = {
        "agency.txt": "agency_id,agency_name\n50,KVB\n99,Other\n",
        # R1: tram line 1 of agency 50 (kept); R9: other agency (dropped); R2: bus of agency 50 (dropped)
        "routes.txt": "route_id,agency_id,route_short_name,route_type\nR1,50,1,0\nR9,99,9,0\nR2,50,18,3\n",
        "trips.txt": "route_id,trip_id,service_id,trip_headsign\n" + trips + "R9,TX,S1,Other\nR2,TB,S1,Bus\n",
        "stop_times.txt": "trip_id,arrival_time,departure_time,stop_id,stop_sequence\n" + stop_times
        + "TX,09:00:00,09:00:00,C,1\nTB,09:00:00,09:00:00,C,1\n",
        "stops.txt": "stop_id,stop_name,stop_lat,stop_lon\nA,Alpha,50.94,6.95\nB,Beta,50.95,6.96\nC,Unused,50.90,6.90\n",
        "calendar.txt": "service_id,monday,tuesday,wednesday,thursday,friday,saturday,sunday,start_date,end_date\n"
        f"S1,1,1,1,1,1,0,0,20260101,{end_date}\n",
        "calendar_dates.txt": "service_id,date,exception_type\nS1,20261225,2\n",
        "feed_info.txt": "feed_publisher_name,feed_version\ntest,latest-nv-free\n",
    }
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as z:
        for name, body in files.items():
            z.writestr(name, body)
