#' @title pmid2doi
#' @concept references_pubmed
#' @family PubMed helpers
#' @param pmid PubMed identifier
#'
#' @return Character DOI for the PMID, when available.
#' @export
#' @import dplyr stringr rvest
#' @importFrom glue glue
#' @examples
#' \dontrun{
#' pmid2doi(33317393)
#' }
pmid2doi <- function(pmid) {
  glue("https://pubmed.ncbi.nlm.nih.gov/{pmid}") %>%
    read_html(.) %>%
    html_node(".identifiers") %>%
    html_node(".identifier.doi") %>%
    html_node(".id-link") %>%
    html_text() %>%
    str_remove_all(., "\n") %>%
    str_squish()
}

#' @title pmid2pmcid
#' @concept references_pubmed
#' @family PubMed helpers
#' @param pmid PubMed identifier
#'
#' @return Character PMCID for the PMID, when available.
#' @export
#'
#' @examples
#' \dontrun{
#' pmid2pmcid(33317393)
#' }
#' @import dplyr stringr rvest
#' @importFrom glue glue
pmid2pmcid <- function(pmid) {
  html_pmcid <- glue("https://pubmed.ncbi.nlm.nih.gov/{pmid}") %>%
    read_html(.) %>%
    html_node(".identifiers") %>%
    html_node(".identifier.pmc")
  if (is.na(html_pmcid)) {
    pmcid <- NULL
    warning("No PMCID Found")
  } else {
    pmcid <- html_pmcid %>%
      html_node(".id-link") %>%
      html_text() %>%
      str_remove_all(., "\n") %>%
      str_squish()
  }
  return(pmcid)

}

#' @title pmid2bibtex
#' @concept references_pubmed
#' @family PubMed helpers
#' @param pmid PubMed identifier
#' @param key_as_first_author_year logical, whether to use first-author-year as the BibTeX key
#'
#' @return Character string containing BibTeX citation text.
#' @export
#'
#' @examples
#' \dontrun{
#' pmid2bibtex(33317393)
#' }
#' @import dplyr stringr rvest
#' @importFrom glue glue
pmid2bibtex <- function(pmid, key_as_first_author_year = TRUE) {
  bibtex <- glue("http://www.bioinformatics.org/texmed/cgi-bin/list.cgi?PMID={pmid}") %>%
    read_html(.) %>%
    html_node("body") %>%
    html_children() %>%
    html_text() %>%
    str_subset(., "@")

  # clean
  bibtex <- str_sub(bibtex, str_locate(bibtex, "@")[1], str_count(bibtex)) %>%
    str_replace_all(., "\n\n", "\n")

  # replace key
  if (isTRUE(key_as_first_author_year)) {
    first_author_match <- str_match(bibtex, 'Author\\s*=\\s*"([^",]+)')[, 2]
    first_author <- first_author_match |>
      str_squish() |>
      tolower()
    year_match <- str_match(bibtex, 'Year\\s*=\\s*"?([0-9]{4})"?')[, 2]
    if (!is.na(first_author) && nzchar(first_author) && !is.na(year_match) && nzchar(year_match)) {
      bibtex <- str_replace(bibtex, paste0('\\{pmid', pmid, ","), paste0('{', first_author, year_match, ","))
    }
  }

  # add doi
  doi <- pmid2doi(pmid)
  if (!is.na(doi) && nzchar(doi)) {
    bibtex <- str_replace(bibtex, "\n\\}\n?$", paste0(',\n   doi="', doi, '",\n   url="https://doi.org/', doi, '"\n}\n'))
  }
  return(bibtex)
}

#' @title pmcid2pdf
#' @concept references_pubmed
#' @family PubMed helpers
#' @param pmcid PubMed Central identifier
#'
#' @return Character URL to the PDF on PubMed Central, or \code{NA_character_} if unavailable.
#' @export
#'
#' @examples
#' \dontrun{
#' pmcid2pdf("PMC7778853")
#' }
#' @import dplyr stringr rvest
#' @importFrom glue glue
pmcid2pdf <- function(pmcid) {
  hrefs <- glue("https://www.ncbi.nlm.nih.gov/pmc/articles/{pmcid}") %>%
    read_html(.) %>%
    html_node(".format-menu") %>%
    html_node("ul") %>%
    html_children() %>%
    html_children() %>%
    html_attr("href") %>%
    str_subset(., "\\.pdf$")
  if (length(hrefs) == 0L) {
    return(NA_character_)
  }
  ifelse(grepl("^https?://", hrefs), hrefs, paste0("https://www.ncbi.nlm.nih.gov", hrefs))
}

#' @title pmid2abstract
#' @concept references_pubmed
#' @family PubMed helpers
#' @param pmid PubMed identifier
#'
#' @return Character abstract text for the PMID, when available.
#' @export
#'
#' @examples
#' \dontrun{
#' pmid2abstract(33317393)
#' }
#' @import dplyr stringr rvest
#' @importFrom glue glue
pmid2abstract <- function(pmid) {
  glue("https://pubmed.ncbi.nlm.nih.gov/{pmid}") %>%
    read_html(.) %>%
    html_node(".abstract-content.selected") %>%
    html_text() %>%
    str_squish()
}
