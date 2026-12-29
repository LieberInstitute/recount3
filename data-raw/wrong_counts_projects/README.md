# Projects with wrong gene and exon counts

These scripts find the `recount3` projects whose gene and exon count files
(`gene_sums` and `exon_sums`) have wrong values for many genes, while their
BigWig files are correct. They made the list of projects at
`results/wrong_counts_projects.csv`, which `create_rse_manual()` used to
warn about these projects (from version 1.25.16 to 1.25.25, and from 1.24.13 to
1.24.22) until their files were corrected. See
<https://github.com/LieberInstitute/recount3/issues/62>, reported by
@matthewhirschey.

## What is wrong

For one sample, the gene counts are exact for the first chromosomes in
alphabetical order (like `chr1` and `chr10` to `chr14`), but starting at some
point (like `chr15`, `chr16` or `chr5`), many genes have values that don't
match the BigWig file. `chrM` is always among the affected chromosomes. The
wrong values can make the counts of a sample several times larger than its
coverage: for `SRP170963`, the gene counts add up to 310.5 Gb against 62.1 Gb
of coverage in the `recount_qc` sample metadata. The exon counts are also
wrong. The BigWig files and the `recount_qc` sample metadata are correct.

## How we found them

1. `01_diagnose_SRP170963.R` compares the gene counts of three `SRP170963`
   samples to the coverage of their BigWig files over the reduced exons of
   each gene, which matches the `recount3` gene counts exactly for the genes
   that are not affected. This showed the pattern above.
2. `02_project_lists.R` lists every human and mouse project with
   `available_projects()`.
3. `03_chrM_bed.R` makes a BED file with the reduced exons of each `chrM` gene
   for human and mouse.
4. `04_check_projects.R` compares, for each project, the `chrM` gene counts
   of its first and last samples to the `chrM` coverage of their BigWig files,
   which megadepth (<https://github.com/ChristopherWilks/megadepth>) reads
   from the remote BigWig files. Since `chrM` is always affected, this finds
   the affected projects while reading only a small part of two BigWig files
   per project.
5. `05_run_checks.sh` runs `04_check_projects.R` in parallel for all the
   projects, then again for the projects whose check failed (`NA`), which were
   due to network errors.
6. `06_combine.R` combines the results into `results/human.tsv`,
   `results/mouse.tsv`, and `results/wrong_counts_projects.csv`.

The first 2,522 mouse and 1,109 human projects were checked with an earlier
version of `04_check_projects.R` that read `chrM` from the remote BigWig files
with `rtracklayer::import()`, which was much slower. megadepth gave the same
results for the projects we checked with both.

`07_rebuild_from_monorail.R` is not needed for the list. It checks that the
per-run Monorail outputs (the `all.exon_bw_count.zst` files made by
`bamcount`) for `SRP170963`, which are backed up at JHPCE, give the correct
gene counts. These are the inputs that recount-unify
(<https://github.com/langmead-lab/recount-unify>) aggregates into the gene and
exon count files, so they could be used to fix the affected projects.

## Results

The columns of `results/human.tsv` and `results/mouse.tsv` are:

* `project` and `project_home`: the project.
* `wrong`: the number of `chrM` gene counts that don't match the BigWig files
  over the samples checked, or `NA` if the project couldn't be checked.
* `genes`: the number of `chrM` genes compared per sample (37).
* `samples`: the samples checked (the first and last ones in the gene count
  file), or the error message if the project couldn't be checked.
* `n_samples`: the number of samples in the gene count file.

In December 2026, 1,843 of the 10,116 mouse projects were affected, all of
them SRA projects from the original `recount3` release with IDs ending in 3
(866) or 5 (977). These projects were processed in the mouse tranches 3 and 5
of Monorail, which are defined by the last digit of the project ID, and their
gene count files were made on 2020-05-22. Affected projects had at least 27 of
the 74 `chrM` gene counts (37 genes x 2 samples) wrong, while every other
project had 0 or 1, so projects with more than 4 wrong counts are in the list.
No human project was affected.

Some projects couldn't be checked because they have no BigWig files on the
`recount3` servers: 30 mouse projects (24 of the 28 projects added after the
original release, and 6 projects with IDs ending in 8) and 105 human SRA
projects. The 2 human projects `ANSWER_ALS` and `ANSWER_ALS_V5` couldn't be
checked either because their BigWig files are not where the script expects
them. None of the projects that couldn't be checked are from the mouse
tranches 3 and 5.
