## Compare the gene counts of three SRP170963 samples with the coverage of
## their BigWig files over the reduced exons of each gene, for every gene.
## This showed that, for each sample, the counts are exact for chr1 and chr10
## to chr14 but many genes are wrong on the chromosomes that come later in
## alphabetical order, including chrM.
## See https://github.com/LieberInstitute/recount3/issues/62
library("recount3")
library("rtracklayer")
library("GenomicRanges")

options(timeout = 3600)
gs <- tempfile(fileext = ".gz")
download.file(
    locate_url("SRP170963", "data_sources/sra", type = "gene", organism = "mouse"),
    gs,
    mode = "wb"
)
g <- read.delim(gs, comment.char = "#", check.names = FALSE, row.names = 1)

exons <- import(locate_url_ann("exon", "mouse"))
genes <- import(locate_url_ann("gene", "mouse"))
rex <- unlist(reduce(split(exons, exons$gene_id)))
gid <- names(rex)

res <- list()
for (s in c("SRR8249400", "SRR8249477", "SRR8249300")) {
    f <- tempfile(fileext = ".bw")
    download.file(locate_url(
        "SRP170963", "data_sources/sra",
        type = "bw", organism = "mouse", sample = s
    ), f, mode = "wb")
    cov <- import(f, as = "RleList")

    ## BigWig coverage over the reduced exons of each gene
    keep <- as.character(seqnames(rex)) %in% names(cov)
    v <- numeric(length(rex))
    rl <- split(ranges(rex[keep]), as.character(seqnames(rex[keep])))
    for (chr in names(rl)) {
        v[keep][as.character(seqnames(rex[keep])) == chr] <-
            viewSums(Views(cov[[chr]], rl[[chr]]))
    }
    bw <- tapply(v, gid, sum)

    d <- data.frame(gene = rownames(g), sums = g[[s]], bw = as.numeric(bw[rownames(g)]))
    d$diff <- d$sums - d$bw
    bad <- abs(d$diff) > 0.5
    m <- match(d$gene, genes$gene_id)
    d$chr <- as.character(seqnames(genes))[m]
    d$type <- genes$gene_type[m]
    cat("\n", s, ": genes", nrow(d), " mismatched", sum(bad), " excess", sum(d$diff), "\n")
    ## Number of wrong genes per chromosome
    print(table(d$chr[bad]))
    print(head(d[bad, ][order(-abs(d$diff[bad])), ], 8))
    res[[s]] <- d
}
