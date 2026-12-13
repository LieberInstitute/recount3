#!/bin/bash
## Run 04_check_projects.R in parallel for all the human and mouse projects,
## after running 02_project_lists.R and 03_chrM_bed.R in this directory.
## Each organism's projects are split in chunks that run in parallel, and the
## results go to checks/<organism>/chunk_*.tsv.
## Usage: bash 05_run_checks.sh <number of chunks per organism>
N=${1:-12}
for organism in human mouse; do
    if [ "$organism" = "human" ]; then ann=G026; else ann=M023; fi
    mkdir -p checks/$organism
    awk -v n=$N -v d=checks/$organism '{print > sprintf("%s/chunk_%02d", d, (NR-1)%n)}' projects_$organism.tsv
    for f in checks/$organism/chunk_??; do
        Rscript 04_check_projects.R $organism $ann chrM_$organism.bed $f.tsv $f > $f.log 2>&1 &
    done
done
wait

## Check again the projects whose check failed (NA), which were due to network
## errors when running many chunks at once. With fewer chunks, most of them
## work. Those that still fail have no BigWig files on the recount3 servers.
for organism in human mouse; do
    if [ "$organism" = "human" ]; then ann=G026; else ann=M023; fi
    cat checks/$organism/chunk_??.tsv | awk -F'\t' '$2 == "NA" {print $1}' | sort -u > checks/$organism/failed.txt
    awk -F'\t' 'NR == FNR {f[$1] = 1; next} ($1 in f)' checks/$organism/failed.txt projects_$organism.tsv > checks/$organism/retry
    Rscript 04_check_projects.R $organism $ann chrM_$organism.bed checks/$organism/retry.tsv checks/$organism/retry > checks/$organism/retry.log 2>&1 &
done
wait
