"""Compute observed metrics from JMeter CSV JTL files. No synthetic results."""
import csv, sys, math
from pathlib import Path
from statistics import mean
root=Path(sys.argv[1])
summary=[]
for f in sorted(root.glob('*/results.jtl')):
    with f.open(encoding='utf-8-sig') as stream:
        rows=list(csv.DictReader(stream))
    if not rows: continue
    times=sorted(int(row['elapsed']) for row in rows)
    start=min(int(row['timeStamp']) for row in rows)
    end=max(int(row['timeStamp'])+int(row['elapsed']) for row in rows)
    rate=len(rows)/max((end-start)/1000,0.001)
    errors=sum(row['success'].lower()!='true' for row in rows)
    api,threads,mode=f.parent.name.split('-')
    # Docker stats are sampled throughout the scenario. Convert memory usage to MiB.
    cpu=[]; mem=[]
    stats=f.parent/'stats.csv'
    if stats.exists():
        with stats.open() as stream:
            for sample in csv.DictReader(stream,delimiter=';'):
                if sample['container']!=api+'_app':continue
                try:
                    cpu.append(float(sample['cpu'].rstrip('%')))
                    val=sample['memory'].split('/')[0].strip()
                    for unit,mult in [('GiB',1024),('MiB',1),('KiB',1/1024),('B',1/1048576)]:
                        if val.endswith(unit):
                            mem.append(float(val[:-len(unit)].strip())*mult);break
                except ValueError:pass
    summary.append(dict(api=api,users=threads,mode=mode,requests=len(rows),avg_ms=round(mean(times),2),p95_ms=times[math.ceil(.95*len(times))-1],throughput_rps=round(rate,2),error_pct=round(errors/len(rows)*100,2),avg_cpu_pct=round(mean(cpu),2) if cpu else '',avg_memory_mib=round(mean(mem),2) if mem else ''))
if not summary:raise SystemExit('No JTL measurements')
out=root/'summary.csv'
with out.open('w',newline='',encoding='utf-8') as stream:
    writer=csv.DictWriter(stream,fieldnames=list(summary[0]));writer.writeheader();writer.writerows(summary)
print(out)
