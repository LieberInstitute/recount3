test_that("Default annotation URLs by organism", {
    expect_equivalent(
        locate_url_ann(
            organism = "human",
            recount3_url = "https://recount-opendata.s3.amazonaws.com/recount3/release"
        ),
        "https://recount-opendata.s3.amazonaws.com/recount3/release/human/annotations/gene_sums/human.gene_sums.G026.gtf.gz"
    )
    expect_equivalent(
        locate_url_ann(
            organism = "mouse",
            recount3_url = "https://recount-opendata.s3.amazonaws.com/recount3/release"
        ),
        "https://recount-opendata.s3.amazonaws.com/recount3/release/mouse/annotations/gene_sums/mouse.gene_sums.M023.gtf.gz"
    )
    expect_equivalent(
        locate_url_ann(
            organism = "rat",
            recount3_url = "https://recount-opendata.s3.amazonaws.com/recount3/release"
        ),
        "https://recount-opendata.s3.amazonaws.com/recount3/release/rat/annotations/gene_sums/rat.gene_sums.M105.gtf.gz"
    )
    expect_equivalent(
        locate_url_ann(
            type = "exon",
            organism = "pig",
            recount3_url = "https://recount-opendata.s3.amazonaws.com/recount3/release"
        ),
        "https://recount-opendata.s3.amazonaws.com/recount3/release/pig/annotations/exon_sums/pig.exon_sums.MP11.gtf.gz"
    )
    expect_equivalent(
        locate_url_ann(
            organism = "rabbit",
            annotation = "sirv",
            recount3_url = "https://recount-opendata.s3.amazonaws.com/recount3/release"
        ),
        "https://recount-opendata.s3.amazonaws.com/recount3/release/rabbit/annotations/gene_sums/rabbit.gene_sums.SIRV.gtf.gz"
    )
})
