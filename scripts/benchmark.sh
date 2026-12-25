#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
command -v jmeter >/dev/null
command -v docker >/dev/null
# Optional argument: a single concurrency level (10, 50, 100, 200).
levels=("${1:-10}")
if [ "$#" -eq 0 ];then levels=(10 50 100 200);fi
stamp=$(date +%Y%m%d-%H%M%S)
for threads in "${levels[@]}";do
 case "$threads" in
  10) ramp=5;duration=60;;
  50) ramp=10;duration=120;;
  100) ramp=15;duration=180;;
  200) ramp=20;duration=240;;
  *) echo "Invalid level";exit 1;;
 esac
 for target in spring:8080 express:3000 laravel:8000;do
  IFS=: read -r api port <<< "$target"
  curl -fsS "http://localhost:$port/api/products" >/dev/null
  for mode in get write;do
   bash scripts/reset_db.sh
   dir="results/$stamp/$api-$threads-$mode";mkdir -p "$dir"
   plan=jmeter/testplan.jmx
   [ "$mode" = get ] || plan=jmeter/testplan-write.jmx
   echo "timestamp;container;cpu;memory;net_io;block_io" > "$dir/stats.csv"
   jmeter -n -t "$plan" -Jhost=localhost -Jport="$port" -Jthreads="$threads" -Jramp="$ramp" -Jduration="$duration" -Jjmeter.save.saveservice.output_format=csv -l "$dir/results.jtl" -j "$dir/jmeter.log" -e -o "$dir/report" &
   pid=$!
   while kill -0 "$pid" 2>/dev/null;do
    ts=$(date -Iseconds)
    docker stats --no-stream --format "$ts;{{.Name}};{{.CPUPerc}};{{.MemUsage}};{{.NetIO}};{{.BlockIO}}" spring_app express_app laravel_app mysql_lab >> "$dir/stats.csv"
    sleep 5
   done
   wait "$pid"
   docker logs "${api}_app" > "$dir/container.log" 2>&1
   # Give the machine a short cooldown between tests.
   sleep 10
  done
 done
done
python3 scripts/summarize.py "results/$stamp"
