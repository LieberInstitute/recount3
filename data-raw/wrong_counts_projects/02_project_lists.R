## List every human and mouse project (with their project_home) to check.
library("recount3")

for (organism in c("human", "mouse")) {
    p <- available_projects(organism = organism)
    p <- unique(p[, c("project", "project_home")])
    write.table(p, paste0("projects_", organism, ".tsv"),
        sep = "\t", quote = FALSE, row.names = FALSE, col.names = FALSE
    )
}
## In December 2026: 8,882 human projects and 10,116 mouse projects
