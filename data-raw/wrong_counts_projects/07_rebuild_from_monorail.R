## Check that the per-run Monorail outputs of an affected project give the
## correct gene counts. For SRP170963, these are backed up at JHPCE in:
## /dcs04/hansen/data/recount3/mouse_tranche_backups/sra_mouse_v1_3/63/SRP170963
## Each run has an <run>!<project>!grcm38!sra.all.exon_bw_count.zst file,
## made by bamcount, with the coverage sums of 710,078 exon intervals
## (chromosome, start, end, sum) that recount-unify
## (https://github.com/langmead-lab/recount-unify) aggregates into the gene and
## exon count files.
##
## The intervals tile each strand separately, but the file has no strand, so
## intervals from genes on opposite strands can overlap. recount-unify uses
## its own annotation files to assign each interval to its exons and genes.
## This script instead adds up the intervals within the reduced exons of each
## gene, which is only right for the genes that don't overlap other genes.
## For SRR8249400, these 43,719 genes all match the BigWig file, while the
## recount3 gene counts have 3,639 of them wrong.
##
## Usage: Rscript 07_rebuild_from_monorail.R <exon_bw_count.zst> <run>
## with zstd in the PATH.
library("recount3")
library("rtracklayer")
library("GenomicRanges")

options(timeout = 3600)
args <- commandArgs(TRUE)
s <- args[2]

exons <- import(locate_url_ann("exon", "mouse"))
rex <- reduce(split(exons, exons$gene_id))
ul <- unlist(rex)

## recount3 gene counts
gs <- tempfile(fileext = ".gz")
download.file(locate_url("SRP170963", "data_sources/sra", type = "gene", organism = "mouse"), gs, mode = "wb")
g <- data.table::fread(gs, skip = "gene_id", data.table = FALSE)
rownames(g) <- g[[1]]

## Gene counts from the per-run exon coverage sums
x <- data.table::fread(cmd = paste("zstd -dc", shQuote(args[1])),
    header = FALSE, col.names = c("chr", "start", "end", "sum")
)
x <- unique(x)
ov <- findOverlaps(GRanges(x$chr, IRanges(x$start + 1, x$end)), ul, type = "within")
rebuilt <- tapply(x$sum[queryHits(ov)], names(ul)[subjectHits(ov)], sum)

## BigWig coverage over the reduced exons of each gene
bwf <- tempfile(fileext = ".bw")
download.file(locate_url("SRP170963", "data_sources/sra", type = "bw", organism = "mouse", sample = s), bwf, mode = "wb")
cov <- import(bwf, as = "RleList")
keep <- as.character(seqnames(ul)) %in% names(cov)
v <- numeric(length(ul))
rl <- split(ranges(ul[keep]), as.character(seqnames(ul[keep])))
for (chr in names(rl)) {
    v[keep][as.character(seqnames(ul[keep])) == chr] <- viewSums(Views(cov[[chr]], rl[[chr]]))
}
bw <- tapply(v, names(ul), sum)

## Genes whose reduced exons don't overlap other genes on either strand
ul2 <- ul
strand(ul2) <- "*"
solo <- names(which(tapply(countOverlaps(ul2, ul2) == 1, names(ul2), all)))
ids <- Reduce(intersect, list(names(rebuilt), names(bw), rownames(g), solo))
cat(
    "Genes that don't overlap other genes:", length(ids),
    "\n wrong in the rebuilt counts:", sum(abs(rebuilt[ids] - bw[ids]) > 0.5),
    "\n wrong in the recount3 counts:", sum(abs(g[ids, s] - bw[ids]) > 0.5), "\n"
)
