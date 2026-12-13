## Make a BED file with the reduced exons of each chrM gene, for the
## annotations used by 04_check_projects.R: G026 for human and M023 for mouse.
## The coverage over these regions matches the recount3 gene counts exactly
## for the genes that are not affected.
library("recount3")
library("rtracklayer")
library("GenomicRanges")

for (organism in c("human", "mouse")) {
    exons <- import(locate_url_ann("exon", organism))
    exons <- exons[seqnames(exons) == "chrM"]
    r <- unlist(reduce(split(exons, exons$gene_id)))
    d <- data.frame(chr = "chrM", start = start(r) - 1, end = end(r), gene = names(r))
    write.table(d[order(d$start), ], paste0("chrM_", organism, ".bed"),
        sep = "\t", quote = FALSE, row.names = FALSE, col.names = FALSE
    )
}
## Both files have 37 regions, one per chrM gene
