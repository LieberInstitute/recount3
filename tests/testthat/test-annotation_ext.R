test_that("Default annotation extentions by organism", {
    expect_equal(annotation_ext("human"), "G026")
    expect_equal(annotation_ext("mouse"), "M023")
    expect_equal(annotation_ext("rat"), "M105")
    expect_equal(annotation_ext("pig"), "MP11")
    expect_equal(annotation_ext("rabbit"), "MR20")
})

test_that("Spike-in annotation extentions", {
    for (organism in c("human", "mouse", "rat", "pig", "rabbit")) {
        expect_equal(annotation_ext(organism, "ercc"), "ERCC")
        expect_equal(annotation_ext(organism, "sirv"), "SIRV")
    }
})

test_that("Annotations added after the original release", {
    expect_equal(annotation_ext("human", "gencode_v50"), "G050")
    expect_equal(annotation_ext("human", "refseq_r202611"), "R202611")
    expect_equal(annotation_ext("mouse", "gencode_v25"), "M025")
    ## The exact match is used
    expect_equal(annotation_ext("human", "refseq"), "R109")
})
