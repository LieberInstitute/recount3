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
