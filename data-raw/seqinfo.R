## Build the table used by recount3 to fill the seqinfo() of the objects made
## by create_rse(). See https://github.com/LieberInstitute/recount3/issues/1
##
## The annotations used by recount3 name the main chromosomes like UCSC does
## (chr1, chrM), but some name the other contigs by their GenBank accession
## (GL000009.2) while the reference genome used for aligning the reads names
## them like UCSC does (chr14_GL000009v2_random). This script finds the length
## of every sequence used by the annotations, the junctions, and the BigWig
## files from NCBI, UCSC, and the header of one BigWig file per organism, which
## also contains the ERCC and SIRV spike-in sequences.
##
## Run it from the root of the recount3 repository, which requires internet
## access, with:
## Rscript -e 'devtools::load_all(); source("data-raw/seqinfo.R")'

library("recount3")
options(recount3_verbose = FALSE)

## Reference genomes. UCSC names first, then the NCBI assembly. For human and
## mouse we use the patch release of the GENCODE annotations, which include
## sequences from the patches.
genomes <- data.frame(
    organism = c("human", "mouse", "rat", "pig", "rabbit"),
    ucsc = c("hg38", "mm10", "rn7", "susScr11", "oryCun2"),
    ncbi = c("GRCh38.p12", "GRCm38.p6", "mRatBN7.2", "Sscrofa11.1", "OryCun2.0")
)

## One BigWig file per organism, to find the sequences of the reference genome
## used for aligning the reads
bigwigs <- c(
    human = locate_url(
        "SRP009615", "data_sources/sra",
        type = "bw", sample = "SRR387777"
    ),
    mouse = locate_url(
        "DRP001299", "data_sources/sra",
        type = "bw", organism = "mouse", sample = "DRR014696"
    ),
    rat = locate_url(
        "SRP037986", "data_sources/sra",
        type = "bw", organism = "rat", sample = "SRX471557"
    ),
    pig = locate_url(
        "ERP143068", "data_sources/sra",
        type = "bw", organism = "pig", sample = "ERX10076298"
    ),
    rabbit = locate_url(
        "ERP108867", "data_sources/sra",
        type = "bw", organism = "rabbit", sample = "ERR2587650"
    )
)
names(bigwigs) <- genomes$organism

seqinfo_table <- do.call(rbind, lapply(seq_len(nrow(genomes)), function(i) {
    organism <- genomes$organism[i]
    message(Sys.time(), " working on ", organism)

    ## Sequences in the alignment reference genome, including ERCC and SIRV
    bw_info <- Seqinfo::seqinfo(rtracklayer::BigWigFile(bigwigs[[organism]]))
    bw_lengths <- Seqinfo::seqlengths(bw_info)

    ## Sequences used by the gene and exon annotations
    ann_seqlevels <- unique(unlist(lapply(
        annotation_options(organism),
        function(annotation) {
            lapply(c("gene", "exon"), function(type) {
                Seqinfo::seqlevels(rtracklayer::import.gff(file_retrieve(
                    locate_url_ann(
                        type = type,
                        organism = organism,
                        annotation = annotation
                    )
                )))
            })
        }
    )))
    seqnames <- union(names(bw_lengths), ann_seqlevels)

    ## Sequence information from UCSC and NCBI
    ucsc <- GenomeInfoDb::getChromInfoFromUCSC(genomes$ucsc[i])
    ncbi <- GenomeInfoDb::getChromInfoFromNCBI(genomes$ncbi[i])

    find_length <- function(x, names, lengths) {
        lengths[match(x, names)]
    }
    length_bw <- find_length(seqnames, names(bw_lengths), bw_lengths)
    length_ucsc <- find_length(seqnames, ucsc$chrom, ucsc$size)
    length_ncbi <- find_length(seqnames, ncbi$GenBankAccn, ncbi$SequenceLength)
    ## Some annotations, like the rabbit one, drop the accession version
    length_ncbi_noversion <- find_length(
        seqnames,
        sub("\\.[0-9]+$", "", ncbi$GenBankAccn),
        ncbi$SequenceLength
    )
    length_ncbi_ucsc <-
        find_length(seqnames, ncbi$UCSCStyleName, ncbi$SequenceLength)

    lengths <- cbind(
        length_bw, length_ucsc, length_ncbi, length_ncbi_noversion,
        length_ncbi_ucsc
    )
    ## Check that the sources agree on the length
    n_lengths <- apply(lengths, 1, function(x) {
        length(unique(x[!is.na(x)]))
    })
    stopifnot(all(n_lengths <= 1))
    seqlength <- apply(lengths, 1, function(x) {
        x <- x[!is.na(x)]
        if (length(x) == 0) NA_integer_ else as.integer(x[1])
    })
    if (any(is.na(seqlength))) {
        stop(
            "No length was found for these ", organism, " sequences: ",
            paste(seqnames[is.na(seqlength)], collapse = ", ")
        )
    }

    spike_in <- grepl("^ERCC-|^SIRV", seqnames)
    circular <- ifelse(
        spike_in,
        FALSE,
        seqnames %in% c(
            ucsc$chrom[ucsc$circular %in% TRUE],
            ncbi$GenBankAccn[ncbi$circular %in% TRUE],
            ncbi$UCSCStyleName[ncbi$circular %in% TRUE]
        ) | seqnames %in% c("chrM", "MT")
    )

    data.frame(
        organism = organism,
        seqname = seqnames,
        seqlength = seqlength,
        is_circular = circular,
        genome = ifelse(spike_in, NA_character_, genomes$ucsc[i])
    )
}))
rownames(seqinfo_table) <- NULL

## Summarize the sequences
table(seqinfo_table$organism)
#  human  mouse    pig rabbit    rat
#    720    165    712   3341    275
with(seqinfo_table, table(organism, is_circular))
with(seqinfo_table, table(organism, is.na(genome)))

usethis::use_data(seqinfo_table, internal = TRUE, overwrite = TRUE)

## Reproducibility information
options(width = 120)
sessioninfo::session_info()
